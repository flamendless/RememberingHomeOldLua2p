local PostProcessing = Concord.system()

function PostProcessing:init(world)
	assert:world(world)
	self.world = world
	self.buffer1 = Canvas.create_game_framebuffer()
	self.buffer2 = Canvas.create_game_framebuffer()
	self.effects = {}
end

function PostProcessing:setup_post_process(t)
	assert((type(t) == T_TAB and #t > 0), t)
	local t_names = functional.map(t, function(v)
		return v:type()
	end)
	Log.info("Setup post processing effects:", table.concat(t_names, ","))
	self.effects = t

	DevTools.pp_effects = self.effects
	functional.foreach(DevTools.pp_effects, function(effect)
		effect.debug_show = effect.is_active
	end)
end

function PostProcessing:set_post_process_effect(id, bool)
	assert:type(id, T_STR)
	assert:type(bool, T_BOO)
	for _, effect in ipairs(self.effects) do
		local t = effect.get_type and effect:get_type() or effect:type()
		if t == id then
			effect.is_active = bool
			return
		end
	end
	assert(false, id .. " not found in registered pp effects")
end

function PostProcessing:ev_pp_invoke(id, str_fn, ...)
	assert:type(id, T_STR)
	assert:type(str_fn, T_STR)
	for _, effect in ipairs(self.effects) do
		local t = effect.get_type and effect:get_type() or effect:type()
		if t == id then
			effect[str_fn](effect, ...)
			return
		end
	end
	assert(false, id .. " was not registered")
end

function PostProcessing:update(dt)
	assert:type(dt, T_NUM)
	for _, effect in ipairs(self.effects) do
		if DEV then
			effect.debug_show = effect.is_active
		end

		if effect.update then
			effect:update(dt)
		end
	end
end

function PostProcessing:apply_post_process(canvas)
	assert(canvas:type() == "CustomCanvas")

	love.graphics.setCanvas(self.buffer1.canvas)
	love.graphics.clear()
	canvas:render_n()
	love.graphics.setCanvas()

	for _, effect in ipairs(self.effects) do
		if effect.is_active then
			love.graphics.setCanvas(self.buffer2.canvas)
			love.graphics.clear()
			love.graphics.setShader(effect.shader)
			self.buffer1:render_n()
			love.graphics.setShader()
			love.graphics.setCanvas()
			self.buffer1, self.buffer2 = self.buffer2, self.buffer1
		end
	end

	GameLayout.present_canvas(self.buffer1)
end

function PostProcessing:debug_update(dt)
	assert:type(dt, T_NUM)
	if not self.debug_show then
		return
	end

	self.debug_show = Slab.BeginWindow("pp", {
		Title = "PostProcessing",
		IsOpen = self.debug_show,
		ConstrainPosition = GameLayout.active(),
	})

	for i, effect in ipairs(self.effects) do
		local b
		local str = effect.get_type and effect:get_type() or effect:type()

		if Slab.CheckBox(effect.debug_show, str, { Id = "pp.effect." .. str }) then
			effect.is_active = not effect.is_active
		end
		Slab.SameLine()

		if Slab.Button("up", { Id = "pp.up." .. i }) then
			b = mathx.wrap_index(i - 1, self.effects)
		end

		Slab.SameLine()
		if Slab.Button("down", { Id = "pp.down." .. i }) then
			b = mathx.wrap_index(i + 1, self.effects)
		end

		if b then
			self.effects[i], self.effects[b] = self.effects[b], self.effects[i]
		end
	end
	Slab.EndWindow()
end

return PostProcessing
