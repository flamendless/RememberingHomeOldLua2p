local ECS = {}

local components = {}
Concord.utils.loadNamespace("components", components)

local systems = {}
Concord.utils.loadNamespace("systems", systems)

local states = {}
Concord.utils.loadNamespace("states", states)

local state_systems = {}
state_systems[Enums.game_state.Splash] = {
	"animation",
	"color",
	"show_keys",
	"renderer",
	"transform",
	"typewriter_splash",
	"gamestates",
	"entity",
	"post_processing",
	"atlas",
}

state_systems[Enums.game_state.Menu] = {
	"animation",
	"bounding_box",
	"click",
	"color",
	"hover_effect",
	"show_keys",
	"menu_settings",
	"mouse_hover",
	"move",
	"renderer",
	"transform",
	"positional_audio",
	"entity",
	"gamestates",
	"list",
}

state_systems[Enums.game_state.Intro] = {
	"animation",
	"atlas",
	"camera",
	"color",
	"deferred_lighting",
	"depth",
	"entity",
	"fog",
	"gamestates",
	"parallax",
	"particle_system",
	"post_processing",
	"renderer",
	"show_keys",
	"text_paint_intro",
	"transform",
	"tree",
	"tween",
	"timeline",
	"room",
}

state_systems[Enums.game_state.Outside] = {
	"animation",
	"animation_sync",
	"atlas",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	-- "inventory",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	-- "behavior_tree",
	"enemy_controller",
	"path",
	"fireflies",
	"text_paint",
	"trigger",
	"tutorial",
	"billboard_glow",
	"candle",
	"lighter",
	"wind",
	"flame",
	"atmospheric_specs",
}

state_systems[Enums.game_state.Shed] = {
	"animation",
	"animation_sync",
	"atlas",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"dust",
	"atmospheric_specs",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	"behavior_tree",
	"enemy_controller",
	"path",
	"ants",
	"flies",
	"candle",
	"lighter",
	"wind",
	"flame",
	"tutorial",
	"billboard_glow",
	"visibility",
}

state_systems[Enums.game_state.StorageRoom] = {
	"animation",
	"animation_sync",
	"atlas",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	-- "inventory",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"dust",
	"atmospheric_specs",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	"behavior_tree",
	"enemy_controller",
	"ants",
	"path",
	"flies",
	"candle",
	"lighter",
	"wind",
	"flame",
	"event_scheduler",
	"lightning",
	"movement_dust",
	"light_wind_pass",
}

state_systems[Enums.game_state.UtilityRoom] = {
	"animation",
	"animation_sync",
	"atlas",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	-- "inventory",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"dust",
	"atmospheric_specs",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	"behavior_tree",
	"enemy_controller",
	"candle",
	"lighter",
	"wind",
	"flame",
	"event_scheduler",
	"lightning",
	"movement_dust",
	"light_wind_pass",
}

state_systems[Enums.game_state.Kitchen] = {
	"animation",
	"animation_sync",
	"atlas",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	-- "inventory",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"dust",
	"atmospheric_specs",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	"behavior_tree",
	"enemy_controller",
	"candle",
	"lighter",
	"wind",
	"flame",
	"event_scheduler",
	"lightning",
	"movement_dust",
	"light_wind_pass",
}

state_systems[Enums.game_state.LivingRoom] = {
	"animation",
	"animation_sync",
	"atlas",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	-- "inventory",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"dust",
	"atmospheric_specs",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	"behavior_tree",
	"enemy_controller",
	"candle",
	"lighter",
	"wind",
	"flame",
	"event_scheduler",
	"lightning",
	"movement_dust",
	"light_wind_pass",
	"visibility",
}
state_systems[Enums.game_state.TotallyDarkRoom] = state_systems[Enums.game_state.LivingRoom]

state_systems[Enums.game_state.Office1] = {
	"tween",
	"animation",
	"animation_sync",
	"atlas",
	"billboard_glow",
	"bump_collision",
	"camera",
	"color",
	"show_keys",
	"deferred_lighting",
	-- "dialogues_old",
	"dialogues",
	"item_examine",
	"entity",
	"gamestates",
	"interactive",
	"inventory",
	"items",
	"movement",
	"outline",
	"pause",
	"menu_settings",
	"player_controller",
	"renderer",
	"room",
	"systems",
	"transform",
	"dust",
	"atmospheric_specs",
	"positional_audio",
	"typewriter",
	"door",
	"light_switch",
	"notes",
	"list",
	"post_processing",
	"randomize_uv",
	"timeline",
	"behavior_tree",
	"enemy_controller",
	"path",
	"flashlight",
	"survival",
	"event_scheduler",
	"lightning",
	"movement_dust",
	"light_wind_pass",
}

state_systems[Enums.game_state.Office2] = tablex.copy(state_systems[Enums.game_state.Office1])

local unpausable_list = {
	"pause",
	"menu_settings",
	"renderer",
	"light",
	"color",
	"gamestates",
	"deferred_lighting",
	"post_processing",
	"list",
}

local hang_watch_methods = {
	"preupdate",
	"update",
	"state_update",
	"debug_update",
	"debug_draw",
	"debug_draw_ui",
	"draw",
	"draw_ui",
	"draw_bg",
	"state_draw",
	"state_draw_ex",
}

local function wrap_hang_watch(sys, name, method)
	assert:type(name, T_STR)
	assert:type(method, T_STR)
	if sys.__hang_watch_wrapped and sys.__hang_watch_wrapped[method] then
		return
	end
	if not sys.__hang_watch_wrapped then
		sys.__hang_watch_wrapped = {}
	end
	sys.__hang_watch_wrapped[method] = true
	local orig = sys[method]
	sys[method] = function(self, ...)
		local label = name .. ":" .. method
		if HANG_WATCH then
			local debug_method = method == "debug_update"
				or method == "debug_draw"
				or method == "debug_draw_ui"
			if not debug_method or self.debug_show then
				hang_watch(label)
			end
		end
		orig(self, ...)
		if HANG_WATCH then
			local debug_method = method == "debug_update"
				or method == "debug_draw"
				or method == "debug_draw_ui"
			if not debug_method or self.debug_show then
				hang_watch(label .. " ok")
			end
		end
	end
end

function ECS.load_systems(id, world, prev_id)
	assert:type(id, T_STR)
	assert(state_systems[id], id)
	assert:world(world)
	if prev_id then
		assert:type(prev_id, T_STR)
		assert(state_systems[prev_id], prev_id)
	end
	local l_id = string.lower(id)
	assert(states[l_id], l_id .. " state system does not exist")

	systems.id.debug_show = DevTools.flags.id
	systems.id.debug_enabled = DevTools.flags.id
	systems.id.debug_title = "ID"
	systems.log.debug_show = false
	systems.log.debug_enabled = true
	systems.log.debug_title = "Log"
	world:addSystem(systems.id)
	world:addSystem(systems.log)

	for _, v in ipairs(state_systems[id]) do
		assert(systems[v], string.format("id = %s, i = %d", v, _))
		local sys_class = systems[v]
		for _, method in ipairs(hang_watch_methods) do
			if sys_class[method] then
				wrap_hang_watch(sys_class, v, method)
			end
		end
		world:addSystem(sys_class)
		local sys = world:getSystem(sys_class)
		for _, u in ipairs(unpausable_list) do
			if u == v then
				sys.__unpausable = true
			end
		end

		sys.debug_show = DevTools.flags[v] or false
		sys.debug_enabled = true
		sys.debug_title = v
	end

	local main_sys = states[l_id]
	main_sys.__unpausable = true
	main_sys.prev_id = prev_id
	main_sys.debug_title = l_id
	for _, method in ipairs(hang_watch_methods) do
		if main_sys[method] then
			wrap_hang_watch(main_sys, l_id, method)
		end
	end
	world:addSystem(main_sys)
end

function ECS.system_active_in_state(state_id, system_name)
	assert:type(state_id, T_STR)
	assert:type(system_name, T_STR)
	if system_name == "id" or system_name == "log" then
		return true
	end
	if string.lower(state_id) == system_name then
		return true
	end
	local list = state_systems[state_id]
	if not list then
		return false
	end
	for _, v in ipairs(list) do
		if v == system_name then
			return true
		end
	end
	return false
end

function ECS.get_system_class(id)
	assert:type(id, T_STR)
	local l_id = string.lower(id)
	assert(systems[l_id], "system " .. id .. " not found")
	return systems[l_id]
end

function ECS.get_state_class(id)
	assert:type(id, T_STR)
	local l_id = string.lower(id)
	assert(states[l_id], "state " .. id .. " not found")
	return states[l_id]
end

if DEV then
	for state_id, list in pairs(state_systems) do
		local has_pause = false
		local has_menu_settings = false
		for _, name in ipairs(list) do
			if name == "pause" then
				has_pause = true
			elseif name == "menu_settings" then
				has_menu_settings = true
			end
		end
		assert(
			not has_pause or has_menu_settings,
			"state " .. tostring(state_id) .. " has pause but not menu_settings"
		)
	end

	function ECS.debug_system_names()
		local names = {}
		for name, class in pairs(systems) do
			if class.debug_update or class.debug_draw then
				names[#names + 1] = name
			end
		end
		table.sort(names)
		return names
	end
end

return ECS
