local Renderer = Concord.system({
	pool_circle = { "circle", "draw_mode", "pos" },
	pool_point = { "point", "pos" },
	pool_rect = { "rect", "pos", "draw_mode" },
	pool_text = { "text", "pos", "font" },
	pool_static_text = { "static_text", "pos", "font" },
	pool_bg = { "bg", "sprite", "pos" },
	pool_sprite = { "sprite", "pos", "!bg" },
	pool_decals = { "decals", "pos", "!bg" },

	pool_layer = { "sprite", "pos", "layer" },
})

local renderer_per_pool = {
	pool_circle = Renderers.Circle,
	pool_point = Renderers.Point,
	pool_rect = Renderers.Rect,
	pool_text = Renderers.Text,
	pool_static_text = Renderers.Text,
	pool_bg = Renderers.Sprite,
	pool_sprite = Renderers.Sprite,
	pool_decals = Renderers.Decals,

	pool_layer = Renderers.Sprite,
}

for k in pairs(renderer_per_pool) do
	assert(Renderer.__definition[k], k .. " must exists")
end

Renderer.draw_bg = Renderers.Sprite.render_bg

local function get_list(self, e_or_bool)
	if e_or_bool ~= nil and type(e_or_bool) ~= T_BOO then
		assert:entity(e_or_bool)
	end
	local is_ui = false
	if e_or_bool then
		if type(e_or_bool) == T_BOO then
			is_ui = e_or_bool
		else
			is_ui = e_or_bool:has("ui_element")
		end
	end
	return is_ui and self.list_ui or self.list
end

local function fn_sort_z(a, b)
	local a_z = a:get("z_index")
	local b_z = b:get("z_index")
	if a_z == nil or b_z == nil then
		return
	end
	if a_z.sortable and b_z.sortable then
		local a_pos = a:get("pos")
		local b_pos = b:get("pos")
		return a_pos.y < b_pos.y
	elseif a_z.current and b_z.current then
		return a_z.current < b_z.current
	end
	return a_z.value < b_z.value
end

function Renderer:init(world)
	assert:world(world)
	self.world = world
	self.list, self.list_ui = Ctor.CustomList(), Ctor.CustomList()

	self.list.__id = "list"
	self.list_ui.__id = "list_ui"

	for _, renderer in pairs(Renderers) do
		if renderer.init then
			renderer.init(self, world)
		end
	end

	Renderers.Sprite.debug_list = self.list
	Renderers.BB.list = self.list
	Renderers.BB.list_ui = self.list_ui

	for pool_id in pairs(self.__definition) do
		local pool = self[pool_id]
		pool.id = pool_id
		pool.onAdded = function(p, e)
			self:pool_on_added(p, e)
		end
		pool.onRemoved = function(p, e)
			self:pool_on_removed(p, e)
		end
	end
end

function Renderer:sort_by_z(list)
	if list.size == 0 then
		return
	end
	list:sort(fn_sort_z)
	for i, e in ipairs(list) do
		local z_index = e:get("z_index")
		if z_index then
			z_index.current = i
		end
	end
end

function Renderer:pool_on_added(pool, e)
	assert:entity(e)
	local should_sort = false
	if pool == self.pool_layer or pool == self.pool_sprite then
		Renderers.Sprite.setup(e)
		should_sort = e:has("z_index")
	elseif pool == self.pool_decals then
		Renderers.Decals.setup(e)
		should_sort = false
	elseif pool == self.pool_bg then
		Renderers.Sprite.set_bg(e)
	elseif pool == self.pool_static_text then
		local static_text = e:get("static_text")
		static_text.obj = love.graphics.newText(e:get("font").value, static_text.value)
	end

	local list = get_list(self, e)
	if list:has(e) then
		Log.warn(e:get("id").value, "is already in list")
	else
		list:add(e)
		e.renderer = renderer_per_pool[pool.id]
		if should_sort then
			self:sort_by_z(list)
		end
	end
end

function Renderer:pool_on_removed(pool, e)
	assert:entity(e)
	local list = get_list(self, e)
	if list:remove(e) then
		self:sort_by_z(list)
	end
	if pool == self.pool_layer or pool == self.pool_sprite then
		Renderers.Sprite.remove(e)
	elseif pool == self.pool_decals then
		Renderers.Decals.remove(e)
	end
end

function Renderer:update(dt)
	assert:type(dt, T_NUM)
	for _, list in ipairs({ self.list, self.list_ui }) do
		for _, e in ipairs(list) do
			if e.renderer and e.renderer.update then
				e.renderer.update(dt, e)
			end
		end
	end
end

function Renderer:draw_ui()
	self:draw(true)
end

function Renderer:draw(is_ui)
	assert:type_or_nil(is_ui, T_BOO)

	if DEV then
		if not is_ui then
			Renderers.Sprite.debug_batching()
		end
	end

	local list = get_list(self, is_ui)
	for _, e in ipairs(list) do
		love.graphics.setColor(1, 1, 1, 1)
		local culled = false
		local cullable = e:get("cullable")
		if cullable then
			culled = cullable.value
		end
		local is_not_drawn = e:has("nf_renderer") or e:has("hidden") or culled

		if not is_not_drawn then
			-- local temp_shader
			-- if e.no_shader then
			-- 	temp_shader = love.graphics.getShader()
			-- 	love.graphics.setShader()
			-- end

			if e:has("color") then
				local color = e:get("color")
				love.graphics.setColor(color.value)
			end

			local custom_renderer = e:get("custom_renderer")
			if custom_renderer then
				self.world:emit(custom_renderer.value, e)
			else
				e.renderer.render(e)
			end

			if DEV and not is_ui and e.renderer == Renderers.Sprite then
				Renderers.Sprite.debug_batching_update(e)
			end

			-- if e.no_shader then
			-- 	love.graphics.setShader(temp_shader)
			-- end
		end

		love.graphics.setColor(1, 1, 1, 1)
	end
end

function Renderer:cleanup()
	tablex.clear(self.list)
	tablex.clear(self.list_ui)
	for _, renderer in pairs(Renderers) do
		if renderer.cleanup then
			renderer.cleanup()
		end
	end
end

if DEV then
	local search = ""

	local function show_list(id, list)
	assert:type(id, T_STR)
		if Slab.BeginTree(id .. " size: " .. #list) then
			Slab.Indent()
			for _, e in ipairs(list) do
				local culled = false
				local cullable = e:get("cullable")
				if cullable then
					culled = cullable.value
				end
				local is_not_drawn = e:has("nf_renderer") or e:has("hidden") or culled
				local e_id = e:get("id").value
				if #search == 0 or stringx.contains(e_id, search) then
					if Slab.CheckBox(not is_not_drawn, e_id, { Id = id .. ".vis." .. e_id }) then
						is_not_drawn = not is_not_drawn
						if is_not_drawn then
							e:give("hidden")
						else
							e:remove("hidden")
						end
					end
					Slab.SameLine()
					Slab.Text(e_id)
					Slab.SameLine()
					Slab.Text(e.renderer.id)
				end
			end
			Slab.Unindent()
			Slab.EndTree()
		end
	end

	function Renderer:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then return end
		self.debug_show = Slab.BeginWindow("renderer", {
			Title = "Renderer",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		if Slab.Input("renderer.search", { Text = search }) then
			search = Slab.GetInputText()
		end

		show_list("list", self.list)
		show_list("ui", self.list_ui)

		for _, v in pairs(Renderers) do
			if v.debug_update then
				if Slab.CheckBox(v.debug_show, v.id, { Id = "renderer.sub." .. v.id }) then
					v.debug_show = not v.debug_show
				end
				if v.debug_show then
					v.debug_update(dt)
				end
			end
		end
		Slab.EndWindow()
	end

	function Renderer:debug_draw()
		if not self.debug_show then
			return
		end
		for _, v in pairs(Renderers) do
			if v.debug_show and v.debug_draw then
				v.debug_draw()
			end
		end
	end

	function Renderer:debug_draw_ui()
		if not self.debug_show then
			return
		end
		local camera = self.world:getResource("camera")
		for _, v in pairs(Renderers) do
			if v.debug_show and v.debug_draw_ui then
				v.debug_draw_ui(camera)
			end
		end
	end
end

return Renderer
