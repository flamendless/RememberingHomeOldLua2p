local Pause = Concord.system({
	pool_choice = {
		constructor = Ctor.ListByID,
		id = "pause_choices",
	},
})

local OPTIONS = { "Resume", "Settings", "Quit" }

local function get_glitch_timer()
	return love.math.random(4, 6)
end

function Pause:init(world)
	assert:world(world)
	self.world = world
	self.is_paused = false
	self.settings_open = false
	self.prev = {}
	self.reset_after = 0.25

	local ww, wh = love.graphics.getDimensions()
	self.canvas = love.graphics.newCanvas(ww, wh)
	self.timer = timer(get_glitch_timer(), nil, function()
		self.world:emit("ev_pp_invoke", Enums.shaders.glitch, "do_random_glitch", self.reset_after)
		self.timer:reset(get_glitch_timer())
	end)
end

function Pause:set_pause_list_hidden(hidden)
	assert:type(hidden, T_BOO)
	for _, e in ipairs(self.pool_choice) do
		if hidden then
			e:give("hidden")
		else
			e:remove("hidden")
		end
	end
	if self.e_bg then
		if hidden then
			self.e_bg:give("hidden")
			self.e_title:give("hidden")
		else
			self.e_bg:remove("hidden")
			self.e_title:remove("hidden")
		end
	end
end

function Pause:create_pause_entities()
	local ww, wh = love.graphics.getDimensions()
	local ww2, wh2 = ww / 2, wh / 2
	self.e_bg = Concord.entity(self.world):assemble(Assemblages.Pause.bg, ww2, wh2)
	self.e_title = Concord.entity(self.world):assemble(Assemblages.Pause.text, ww2, wh2 - 64)
	self.world:emit("ev_pp_invoke", Enums.shaders.glitch, "reset_glitch")

	if #self.pool_choice ~= 0 then
		return
	end

	local by = wh2 + 16
	local scale = 0.75
	local fnt = Resources.data.fonts.ui
	local fh = fnt:getHeight() * scale + 8

	self.world:emit("create_list_group", Enums.list_group.pause_choices, true, #OPTIONS)
	for i, str in ipairs(OPTIONS) do
		local x = ww2
		local y = by + (i - 1) * fh
		Concord.entity(self.world):assemble(Assemblages.Pause.choice, str, x, y, scale)
	end
end

function Pause:pause_settings_close()
	self.settings_open = false
	self:set_pause_list_hidden(false)
end

function Pause:update(dt)
	assert:type(dt, T_NUM)
	if self.is_paused and self.settings_open then
		self.world:emit("update_settings", dt)
		return
	end
	if self.is_paused then
		self.timer:update(dt)
	end
	if self.settings_open then
		return
	end
	if Inputs.pressed(Enums.input.pause) then
		self:on_pause()
	end
end

function Pause:draw_ui()
	if self.is_paused and self.settings_open then
		self.world:emit("draw_settings")
	end
end

function Pause:on_pause()
	if self.settings_open then
		return
	end
	if not self.is_paused then
		for i, v in ipairs(self.world:getSystems()) do
			self.prev[i] = v:isEnabled()
			if not v.__unpausable then
				v:setEnabled(false)
			end
		end
		self:create_pause_entities()
		self.world:__flush()
		self.world:emit("ev_pp_invoke", Enums.shaders.glitch, "do_random_glitch", self.reset_after)
	else
		self.settings_open = false
		for i, v in ipairs(self.world:getSystems()) do
			v:setEnabled(self.prev[i])
		end
		tablex.clear(self.prev)
		self.e_bg:destroy()
		self.e_title:destroy()
		self.world:emit("destroy_list", Enums.list_group.pause_choices)
	end

	self.is_paused = not self.is_paused
	self.world:emit("set_post_process_effect", Enums.shaders.blur, self.is_paused)
	self.world:emit("set_post_process_effect", Enums.shaders.glitch, self.is_paused)
	Log.info("Paused:", self.is_paused)
end

Pause["on_list_cursor_update_" .. Enums.list_group.pause_choices] = function(self, e_hovered)
	if self.settings_open then
		return
	end
	self.world:emit("ev_pp_invoke", Enums.shaders.glitch, "do_random_glitch", self.reset_after)
	for _, e in ipairs(self.pool_choice) do
		if e ~= e_hovered then
			local color = e:get("color").value
			color[1] = 1
			color[2] = 1
			color[3] = 1
		end
	end
	local hovered_color = e_hovered:get("color").value
	hovered_color[1] = 1
	hovered_color[2] = 0
	hovered_color[3] = 0
end

Pause["on_list_item_interact_" .. Enums.list_group.pause_choices] = function(self, e_hovered)
	local text = e_hovered:get("static_text").value
	if text == "Resume" then
		self:on_pause()
	elseif text == "Settings" then
		self.settings_open = true
		self:set_pause_list_hidden(true)
		self.world:emit("init_settings", Enums.settings_context.pause)
	elseif text == "Quit" then
		local btn = love.window.showMessageBox(
			"Alert",
			"Are you sure you want to exit the game?",
			{ "Return to Main Menu", "Exit Game", "Cancel", escapebutton = 3 }
		)
		if btn == 1 then
			self.world:emit("switch_state", Enums.game_state.Menu)
		elseif btn == 2 then
			love.event.quit()
		end
	end
end

return Pause