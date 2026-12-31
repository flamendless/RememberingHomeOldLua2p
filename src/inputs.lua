local maps = {
	--map_wasd
	{
		a = "left",
		d = "right",
		w = "up",
		s = "down",
		e = "interact",
		q = "cancel",
		escape = "cancel",
		t = "inventory",
		f = "flashlight",
		g = "lighter",
		lshift = "run_mod",
		rshift = "run_mod",
		p = "pause",
	},
	--map_arrows
	{
		left = "left",
		right = "right",
		up = "up",
		down = "down",
		z = "interact",
		x = "cancel",
		escape = "cancel",
		c = "inventory",
		f = "flashlight",
		g = "lighter",
		lshift = "run_mod",
		rshift = "run_mod",
		p = "pause",
	},
}

local scancodes = {}
for i, t in ipairs(maps) do
	scancodes[i] = {}
	for k, v in pairs(t) do
		local sc = love.keyboard.getScancodeFromKey(k)
		scancodes[i][sc] = v
	end
end
maps = scancodes

local Inputs = {
	map = maps[1],
	rev_map = {},
	rev_maps = {},
	previous = {},
	current = {},
	hold_timers = {},
	default_hold_threshold = 0.15,
}
local MAP_NAMES = { "WASD", "Arrows" }

local key_display = {
	escape = "Esc",
	left = "Left",
	right = "Right",
	up = "Up",
	down = "Down",
	lshift = "LShift",
	rshift = "RShift",
}

local function format_key(scancode)
	assert:type(scancode, T_STR)
	if key_display[scancode] then
		return key_display[scancode]
	end
	if #scancode == 1 then
		return string.upper(scancode)
	end
	return scancode
end

local function sort_binding_labels(a, b)
	if a == "Esc" then
		return true
	end
	if b == "Esc" then
		return false
	end
	return a < b
end

function Inputs.get_binding_labels(map_index)
	assert(maps[map_index], map_index)
	local groups = {}
	for scancode, action in pairs(maps[map_index]) do
		if not groups[action] then
			groups[action] = {}
		end
		table.insert(groups[action], format_key(scancode))
	end
	local labels = {}
	for action, keys in pairs(groups) do
		table.sort(keys, sort_binding_labels)
		labels[action] = table.concat(keys, "/")
	end
	return labels
end

function Inputs.ui_hint_label(action)
	assert(Enums.input[action], action)
	if action == Enums.input.cancel then
		return "ESC"
	end
	local scancode = Inputs.rev_map[action]
	assert:type(scancode, T_STR)
	return string.upper(format_key(scancode))
end

if DEV then
	Inputs.dev_map = {
		m = "play",
		down = "camera_down",
		up = "camera_up",
		left = "camera_left",
		right = "camera_right",
	}
end

function Inputs.init(key_map)
	assert:type_or_nil(key_map, T_NUM)
	local n = key_map or Settings.current.key_map
	assert(maps[n], n)
	Inputs.map = maps[n]
	Inputs.base_map = maps[n]

	if DEV then
		tablex.overlay(Inputs.map, Inputs.dev_map)
	end

	tablex.clear(Inputs.previous)
	tablex.clear(Inputs.current)
	tablex.clear(Inputs.rev_map)
	for k, v in pairs(Inputs.map) do
		Inputs.previous[v] = false
		Inputs.current[v] = false
		Inputs.rev_map[v] = k
	end

	for i, map in ipairs(maps) do
		Inputs.rev_maps[i] = {}
		for k, v in pairs(map) do
			Inputs.rev_maps[i][v] = k
		end
	end
end

function Inputs.pressed(key)
	assert(Enums.input[key], key)
	return Inputs.current[key] and not Inputs.previous[key]
end

function Inputs.released(key)
	assert(Enums.input[key], key)
	return not Inputs.current[key] and Inputs.previous[key]
end

function Inputs.down(key)
	assert(Enums.input[key], key)
	return Inputs.current[key]
end

function Inputs.held(key, threshold)
	assert(Enums.input[key], key)
	if not threshold then
		threshold = Inputs.default_hold_threshold
	end
	return Inputs.current[key] and (Inputs.hold_timers[key] or 0) >= threshold
end

local function get_input_map()
	if DEV and GameStates and GameStates.is_ready and GameStates.current_id == Enums.game_state.Menu then
		return Inputs.base_map
	end
	return Inputs.map
end

function Inputs.keypressed(_, scancode)
	assert:type(scancode, T_STR)
	local map = get_input_map()
	if not map[scancode] then
		return
	end

	if Slab.IsAnyInputFocused() then
		return
	end

	Inputs.current[map[scancode]] = true
end

function Inputs.keyreleased(_, scancode)
	assert:type(scancode, T_STR)
	local map = get_input_map()
	if not map[scancode] then
		return
	end

	if Slab.IsAnyInputFocused() then
		return
	end

	Inputs.current[map[scancode]] = false
end

local function inputs_update_core(dt)
	assert:type(dt, T_NUM)
	for k, v in pairs(Inputs.current) do
		Inputs.previous[k] = v
		if v then
			Inputs.hold_timers[k] = (Inputs.hold_timers[k] or 0) + dt
		else
			Inputs.hold_timers[k] = 0
		end
	end
end

function Inputs.update(dt)
	assert:type(dt, T_NUM)
	inputs_update_core(dt)
end

function Inputs.flush()
	for k in pairs(Inputs.current) do
		Inputs.previous[k] = false
		Inputs.current[k] = false
		Inputs.hold_timers[k] = 0
	end
end

function Inputs.get_map_keys()
	return tablex.copy(maps)
end

function Inputs.get_map_names()
	return tablex.copy(MAP_NAMES)
end

function Inputs.get_current_map_name()
	return MAP_NAMES[Settings.current.key_map]
end

if TEST.mode then
	local DEBUG_INPUT_PRUNE = 1
	local DEBUG_INPUT_LINE_H = 16
	local DEBUG_INPUT_MARGIN = 8
	local DEBUG_INPUT_ICON = 8

	local pending_releases = {}
	local held_actions = {}
	local dialogue_pump_phase = 0
	local debug_entries = {}

	local function track_debug_input(action)
	assert:type(action, T_STR)
		debug_entries[#debug_entries + 1] = {
			action = action,
			stopped = false,
			stopped_age = 0,
		}
	end

	local function mark_debug_input_released(action)
	assert:type(action, T_STR)
		for i = #debug_entries, 1, -1 do
			local entry = debug_entries[i]
			if entry.action == action and not entry.stopped then
				entry.stopped = true
				entry.stopped_age = 0
				return
			end
		end
	end

	local function update_debug_entries(dt)
	assert:type(dt, T_NUM)
		for i = #debug_entries, 1, -1 do
			local entry = debug_entries[i]
			if Inputs.current[entry.action] and not entry.stopped then
				entry.stopped_age = 0
			elseif not entry.stopped then
				entry.stopped = true
				entry.stopped_age = 0
			else
				entry.stopped_age = entry.stopped_age + dt
				if entry.stopped_age >= DEBUG_INPUT_PRUNE then
					table.remove(debug_entries, i)
				end
			end
		end
	end

	function Inputs.draw_test_input_overlay()
		if #debug_entries == 0 then
			return
		end

		local font = love.graphics.getFont()
		local line_h = math.max(DEBUG_INPUT_LINE_H, font:getHeight())
		local ww, wh = love.graphics.getDimensions()
		local y = wh - DEBUG_INPUT_MARGIN - line_h
		local icon_gap = 4
		local r, g, b, a = love.graphics.getColor()

		love.graphics.push()
		love.graphics.origin()
		love.graphics.setColor(1, 0, 0, 1)

		for i = #debug_entries, 1, -1 do
			local entry = debug_entries[i]
			local label = entry.action
			local text_w = font:getWidth(label)
			local row_w = DEBUG_INPUT_ICON + icon_gap + text_w
			local row_right = ww - DEBUG_INPUT_MARGIN
			local icon_x = row_right - row_w
			local text_x = icon_x + DEBUG_INPUT_ICON + icon_gap
			local icon_y = y + (line_h - DEBUG_INPUT_ICON) * 0.5

			if entry.stopped then
				love.graphics.rectangle(Enums.mode.fill, icon_x, icon_y, DEBUG_INPUT_ICON, DEBUG_INPUT_ICON)
			else
				local half = DEBUG_INPUT_ICON * 0.5
				love.graphics.polygon(Enums.mode.fill,
					icon_x + DEBUG_INPUT_ICON, icon_y + half,
					icon_x, icon_y,
					icon_x, icon_y + DEBUG_INPUT_ICON
				)
			end

			love.graphics.print(label, text_x, y)
			y = y - line_h
		end

		love.graphics.setColor(r, g, b, a)
		love.graphics.pop()
	end

	function Inputs.apply_pending_releases()
		for action in pairs(pending_releases) do
			Inputs.current[action] = false
			mark_debug_input_released(action)
			pending_releases[action] = nil
		end
	end

	function Inputs.tap(action)
		assert:type(action, T_STR)
		assert(Inputs.current[action] ~= nil, action)
		local was_down = Inputs.current[action]
		Inputs.current[action] = true
		if not was_down then
			track_debug_input(action)
		end
	end

	function Inputs.release(action)
		assert:type(action, T_STR)
		assert(Inputs.current[action] ~= nil, action)
		pending_releases[action] = true
	end

	function Inputs.hold(action)
		assert:type(action, T_STR)
		assert(Inputs.current[action] ~= nil, action)
		local was_down = Inputs.current[action]
		Inputs.current[action] = true
		held_actions[action] = true
		pending_releases[action] = nil
		if not was_down then
			track_debug_input(action)
		end
	end

	function Inputs.unhold(action)
		assert:type(action, T_STR)
		assert(Inputs.current[action] ~= nil, action)
		held_actions[action] = nil
		pending_releases[action] = true
	end

	function Inputs.unhold_all()
		for action in pairs(held_actions) do
			pending_releases[action] = true
			held_actions[action] = nil
		end
	end

	function Inputs.pump_dialogue()
		if not TestHooks.dialogue_should_pump() then
			dialogue_pump_phase = 0
			return
		end

		-- Dialogue advances on Inputs.released(), which needs previous=true and
		-- current=false when DialoguesSystem:state_update runs. TestRunner runs
		-- before GameStates.update, so tap+release in one frame never produces
		-- a visible release edge — synthesize it instead.
		if TestHooks.dialogue_is_choice() then
			if dialogue_pump_phase == 0 then
				Inputs.previous["left"] = true
				Inputs.current["left"] = false
				mark_debug_input_released("left")
				dialogue_pump_phase = 1
			else
				Inputs.previous["interact"] = true
				Inputs.current["interact"] = false
				mark_debug_input_released("interact")
				dialogue_pump_phase = 0
			end
		else
			if dialogue_pump_phase == 0 then
				Inputs.previous["interact"] = false
				if not Inputs.current["interact"] then
					track_debug_input("interact")
				end
				Inputs.current["interact"] = true
				dialogue_pump_phase = 1
			else
				Inputs.previous["interact"] = true
				Inputs.current["interact"] = false
				mark_debug_input_released("interact")
				dialogue_pump_phase = 0
			end
		end
	end

	function Inputs.tap_scancode(scancode)
		assert:type(scancode, T_STR)
		Inputs.keypressed(nil, scancode)
		local action = Inputs.map[scancode]
		if action then
			Inputs.release(action)
		end
	end

	function Inputs.update(dt)
	assert:type(dt, T_NUM)
		inputs_update_core(dt)
		update_debug_entries(dt)
	end
end

return Inputs
