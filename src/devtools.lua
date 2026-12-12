local DevTools = {
	show = false,
	show_fps = true,
	pause = false,
	flags = {
		animation = false,
		atmospheric_specs = false,
		deferred_lighting = false,
		billboard_glow = false,
		bounding_box = false,
		bump_collision = false,
		camera = false,
		culling = false,
		dialogues = false,
		dust = false,
		fireflies = false,
		flashlight = true,
		fog = true,
		gamestates = false,
		id = false,
		light = false,
		lighter = false,
		wind = false,
		flame = false,
		candle = false,
		log = false,
		movement = false,
		path = false,
		render_sprite = false,
		transform = false,
		randomize_uv = false,
		behavior_tree = false,
		survival = true,
		visibility = false,
		timeline = false,
		trigger = false,
		positional_audio = false,
	},
	metrics = {
		give = {},
		remove = {},
	},
	debug_pos = {},
	cli = {
		show = false,
		font = nil,
		buffer = "",
	},
	debug_anim = {
		tag = nil,
	},
	debug_bump_drag = false,
	slab_warmup = 0,
	slab_minimize_backup = nil,
	slab_main_list_hidden = false,
}

local _
local slab_components

local stats = {
	show = true,
	exclude_slab = true,
	stats = {},
	title = "Stats",
}
local mouse = {
	show = false,
	title = "Mouse Info",
}
local input = {
	show = false,
	title = "Input Info",
	keys = {},
	keys_maps = {},
}
local entity_list = {
	show = false,
	show_list = false,
	t_es = {},
	n_es_id = 0,
	n_active = 0,
	title = "Entity List",
}
local system_list = {
	show = false,
	title = "System List",
}
local component_list = {
	show = false,
	title = "Component List",
}
local debug_list = {
	show = true,
	title = "Debug List",
}
local fade = {
	show = false,
	title = "Fade",
}

local image_viewer = {
	show = false,
	title = "Image Viewer",
	e = nil,
	mode = nil, -- quad or full
}

local designer = {
	show = false,
	title = "Designer Tools",
	selected = nil,
	selected_e = nil,
	dragging = false,
	drag_offset_x = 0,
	drag_offset_y = 0,
	show_outline = true,
}

local rect_selector = {
	show = false,
	title = "Rect Selector",
	boxes = {},
	awaiting_press = false,
	press_pending = false,
	dragging = false,
	drag_start_x = 0,
	drag_start_y = 0,
	drag_end_x = 0,
	drag_end_y = 0,
	next_id = 1,
}

local room_map = {
	show = false,
	title = "Room Map",
	pan_x = 0,
	pan_y = 0,
	zoom = 0.75,
	dragging = false,
	graph = nil,
	font = nil,
	save_message = nil,
	save_message_until = 0,
}

local bg_asset_processor = {
	show = false,
	title = "BG Asset Processor",
	panel_width = 400,
}

local list = {
	stats,
	mouse,
	input,
	entity_list,
	system_list,
	component_list,
	debug_list,
	fade,
	image_viewer,
	designer,
	rect_selector,
	room_map,
	bg_asset_processor,
}

local function rect_selector_world(mx, my)
	local camera = DevTools.camera
	if camera then
		return GameLayout.camera_to_world(camera, mx, my)
	end
	return mx, my
end

local function normalize_rect(x1, y1, x2, y2)
	local x = math.min(x1, x2)
	local y = math.min(y1, y2)
	return x, y, math.abs(x2 - x1), math.abs(y2 - y1)
end

local function rect_selector_finalize_press()
	if not rect_selector.awaiting_press then
		return
	end
	rect_selector.awaiting_press = false

	if not rect_selector.show or not DevTools.show or not love.mouse.isDown(1)
		or Slab.IsAnyInputFocused() or not Slab.IsVoidHovered() then
		return
	end

	local mx, my = love.mouse.getPosition()
	local world_x, world_y = rect_selector_world(mx, my)
	rect_selector.press_pending = true
	rect_selector.drag_start_x = world_x
	rect_selector.drag_start_y = world_y
	rect_selector.drag_end_x = world_x
	rect_selector.drag_end_y = world_y
end

local function dev_hang_enter(label)
	assert:type(label, T_STR)
	if HANG_WATCH then
		hang_watch("devtools:" .. label)
	end
end

local function dev_hang_leave(label)
	assert:type(label, T_STR)
	if HANG_WATCH then
		hang_watch("devtools:" .. label .. " ok")
	end
end

function DevTools.slab_scope(id, fn)
	assert:type(id, T_STR)
	assert:type(fn, T_FUN)
	Slab.PushID(id)
	fn()
	Slab.PopID()
end

if DEV then
	DevTools.cli.font = love.graphics.newFont(32)
	room_map.font = love.graphics.newFont(14)
end

local getFPS = love.timer.getFPS
local font = love.graphics.getFont()
local cols = 2

function DevTools.init()
	Slab.Initialize({ "NoDocks" })
	if GameLayout.active() then
		DevTools.show = true
		DevTools.slab_warmup = 2
	end
	Slab.EnableStats(DevTools.show)
	DevTools.init_input()
end

function DevTools.blocks_input()
	return room_map.show or bg_asset_processor.show
end

local function slab_window(id, opts)
	opts = opts or {}
	opts.X, opts.Y = GameLayout.ui_pos(opts.X or 50, opts.Y or 50)
	opts.ConstrainPosition = GameLayout.active()
	return Slab.BeginWindow(id, opts)
end

function DevTools.pre_update(dt)
	assert:type(dt, T_NUM)
	DevTools._slab_updated = false
	if not DevTools.show or room_map.show then
		return
	end
	Slab.Update(dt)
	DevTools._slab_updated = true
end

function DevTools.update(dt)
	assert:type(dt, T_NUM)
	if room_map.show then
		dev_hang_enter("skip room_map")
		dev_hang_leave("skip room_map")
		return
	end
	if bg_asset_processor.show then
		BgAssetProcessor.init()
		if BgAssetProcessor.dirty then
			BgAssetProcessor.render()
		end
		if not DevTools._slab_updated then
			Slab.Update(dt)
		end
		DevTools.draw_bg_asset_processor_panel()
		return
	end
	if not DevTools.show then
		dev_hang_enter("skip hidden")
		dev_hang_leave("skip hidden")
		return
	end
	if not GameStates.world then
		dev_hang_enter("skip no world")
		dev_hang_leave("skip no world")
		return
	end

	if not DevTools._slab_updated then
		dev_hang_enter("slab")
		Slab.Update(dt)
		dev_hang_leave("slab")
	end

	if not DevTools.slab_main_list_hidden then
		dev_hang_enter("list win")
		dev_hang_enter("list win:begin")
		slab_window("list", { Title = "DevTools" })
		dev_hang_leave("list win:begin")

		if DevTools.pp_effects then
			dev_hang_enter("list win:pp")
			for _, effect in ipairs(DevTools.pp_effects) do
				local pp_id = effect.get_type and effect:get_type() or effect:type()
				if Slab.CheckBox(effect.is_active, pp_id, { Id = "devtools.pp." .. pp_id }) then
					effect.debug_show = not effect.debug_show
					effect.is_active = not effect.is_active
				end
			end
			dev_hang_leave("list win:pp")
		end

		dev_hang_enter("list win:fog")
		if Slab.CheckBox(DevTools.flags.fog, "Fog", { Id = "devtools.panel.fog" }) then
			DevTools.flags.fog = not DevTools.flags.fog
		end
		dev_hang_leave("list win:fog")

		dev_hang_enter("list win:editor_layout")
		if Slab.CheckBox(EDITOR, "Game layout (Tab)", { Id = "devtools.panel.editor_layout" }) then
			DevTools.toggle_editor_layout()
		end
		dev_hang_leave("list win:editor_layout")

		dev_hang_enter("list win:panels")
		for _, v in ipairs(list) do
			if Slab.CheckBox(v.show, v.title, { Id = "devtools.panel." .. v.title }) then
				v.show = not v.show
				if v == room_map and v.show then
					DevTools.build_room_map_layout()
				elseif v == bg_asset_processor and v.show then
					BgAssetProcessor.init()
					BgAssetProcessor.apply_asset_light_defaults()
					BgAssetProcessor.mark_dirty()
				end
			end
		end
		dev_hang_leave("list win:panels")

		Slab.EndWindow()
		dev_hang_leave("list win")
	end

	if DevTools.pp_effects then
		dev_hang_enter("pp debug")
		for _, effect in ipairs(DevTools.pp_effects) do
			if effect.debug_update and effect.debug_show then
				local pp_id = effect.get_type and effect:get_type() or effect:type()
				dev_hang_enter("pp:" .. pp_id)
				effect:debug_update(dt)
				dev_hang_leave("pp:" .. pp_id)
			end
		end
		dev_hang_leave("pp debug")
	end

	dev_hang_enter("stats")
	DevTools.draw_stats()
	dev_hang_leave("stats")

	dev_hang_enter("mouse")
	DevTools.draw_mouse()
	dev_hang_leave("mouse")

	dev_hang_enter("inputs")
	DevTools.draw_inputs()
	dev_hang_leave("inputs")

	dev_hang_enter("entities")
	DevTools.draw_entities_list()
	dev_hang_leave("entities")

	dev_hang_enter("systems")
	DevTools.draw_system_list()
	dev_hang_leave("systems")

	dev_hang_enter("components")
	DevTools.draw_component_list()
	dev_hang_leave("components")

	dev_hang_enter("debug list")
	DevTools.draw_debug_list()
	dev_hang_leave("debug list")

	dev_hang_enter("fade")
	DevTools.draw_fade()
	dev_hang_leave("fade")

	dev_hang_enter("image viewer")
	DevTools.draw_image_viewer()
	dev_hang_leave("image viewer")

	dev_hang_enter("designer")
	DevTools.draw_designer()
	dev_hang_leave("designer")

	dev_hang_enter("rect selector")
	DevTools.draw_rect_selector()
	dev_hang_leave("rect selector")

	dev_hang_enter("emit debug_update")
	for _, sys in ipairs(GameStates.world:getSystems()) do
		if sys.debug_update and sys.debug_show then
			local name = sys.debug_title or "?"
			dev_hang_enter("debug:" .. name)
			sys:debug_update(dt)
			dev_hang_leave("debug:" .. name)
		end
	end
	dev_hang_leave("emit debug_update")

	rect_selector_finalize_press()

	if DevTools.slab_warmup > 0 then
		DevTools.slab_warmup = DevTools.slab_warmup - 1
	end
end

function DevTools.draw()
	dev_hang_enter("draw")
	if DevTools.cli.show then
		local ww, wh = love.graphics.getDimensions()
		love.graphics.setColor(0.2, 0.2, 0.2, 0.6)
		love.graphics.rectangle(Enums.mode.fill, 0, 0, ww, wh * 0.1)

		local temp_fnt = love.graphics.getFont()
		love.graphics.setColor(1, 0, 0, 1)
		love.graphics.setFont(DevTools.cli.font)
		local cmd = "> "
		local bx = ww * 0.3
		love.graphics.print(cmd, bx, 8)
		love.graphics.print(
			DevTools.cli.buffer,
			bx + DevTools.cli.font:getWidth(cmd),
			8
		)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setFont(temp_fnt)
	end

	if not DevTools.show then
		if room_map.show and GameStates.world then
			dev_hang_enter("room map")
			DevTools.draw_room_map()
			dev_hang_leave("room map")
		end
		if bg_asset_processor.show and GameStates.world then
			dev_hang_enter("bg asset")
			DevTools.draw_bg_asset_processor()
			dev_hang_enter("slab draw")
			Slab.Draw()
			dev_hang_leave("slab draw")
			dev_hang_leave("bg asset")
		end
		dev_hang_leave("draw")
		return
	end
	if not GameStates.world then
		dev_hang_leave("draw")
		return
	end

	love.graphics.setFont(font)
	local cam_window
	if DevTools.camera then
		cam_window = { DevTools.camera:getWindow() }
		GameLayout.apply_camera_screen(DevTools.camera)
		DevTools.camera:attach()
	end

	dev_hang_enter("debug_draw")
	GameStates.world:emit("debug_draw")
	dev_hang_leave("debug_draw")
	dev_hang_enter("debug_draw_ui")
	GameStates.world:emit("debug_draw_ui")
	dev_hang_leave("debug_draw_ui")

	if designer.show_outline and #DevTools.debug_pos > 0 then
		for _, e in ipairs(DevTools.debug_pos) do
			local x, y, w, h = Helper.get_ltwh(e)
			love.graphics.setColor(1, 0, 0, 0.5)
			love.graphics.rectangle(Enums.mode.line, x, y, w, h)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if rect_selector.show then
		for _, box in ipairs(rect_selector.boxes) do
			love.graphics.setColor(0, 1, 0, 0.15)
			love.graphics.rectangle(Enums.mode.fill, box.x, box.y, box.w, box.h)
			love.graphics.setColor(0, 1, 0, 1)
			love.graphics.rectangle(Enums.mode.line, box.x, box.y, box.w, box.h)
		end
		if rect_selector.dragging then
			local x, y, w, h = normalize_rect(
				rect_selector.drag_start_x,
				rect_selector.drag_start_y,
				rect_selector.drag_end_x,
				rect_selector.drag_end_y
			)
			love.graphics.setColor(0, 1, 1, 0.15)
			love.graphics.rectangle(Enums.mode.fill, x, y, w, h)
			love.graphics.setColor(0, 1, 1, 1)
			love.graphics.rectangle(Enums.mode.line, x, y, w, h)
		end
		love.graphics.setColor(1, 1, 1, 1)
	end

	if DevTools.camera then
		DevTools.camera:detach()
		if cam_window then
			DevTools.camera:setWindow(unpack(cam_window))
		end
	end

	if bg_asset_processor.show then
		dev_hang_enter("bg asset")
		DevTools.draw_bg_asset_processor()
		dev_hang_leave("bg asset")
	end

	dev_hang_enter("slab draw")
	Slab.Draw()
	dev_hang_leave("slab draw")

	if room_map.show then
		dev_hang_enter("room map")
		DevTools.draw_room_map()
		dev_hang_leave("room map")
	end
	dev_hang_leave("draw")
end

local gfx_stat_keys = {
	"drawcalls",
	"canvases",
	"textures",
	"fonts",
	"shaderactivations",
	"canvasswitches",
	"texturememory",
	"drawnimages",
	"drawcallsbatched",
	"graphicsmemory",
}

function DevTools.draw_stats()
	if not stats.show then
		return
	end

	local slab_disabled = DevTools.slab_warmup > 0

	dev_hang_enter("stats:begin")
	stats.show = slab_window("devtools.stats", {
		Title = stats.title,
		IsOpen = stats.show,
	})
	dev_hang_leave("stats:begin")

	dev_hang_enter("stats:exclude")
	if Slab.CheckBox(stats.exclude_slab, "Exclude Slab", {
		Id = "devtools.stats.exclude_slab",
		Disabled = slab_disabled,
	}) then
		stats.exclude_slab = not stats.exclude_slab
	end
	dev_hang_leave("stats:exclude")

	dev_hang_enter("stats:fps")
	Slab.Text("FPS: " .. getFPS())
	dev_hang_leave("stats:fps")

	dev_hang_enter("stats:mem")
	local mem = collectgarbage("count")
	Slab.Text("Mem (KB): " .. math.floor(mem * 10) / 10)
	dev_hang_leave("stats:mem")

	dev_hang_enter("stats:speed")
	GAME_SPEED_MULT, _, _ = UIWrapper.edit_range(
		"Global Speed",
		GAME_SPEED_MULT,
		1,
		20,
		true,
		slab_disabled
	)
	dev_hang_leave("stats:speed")

	dev_hang_enter("stats:screenshot")
	if Slab.Button("Screenshot (Shift+S)", { Disabled = slab_disabled }) then
		Screenshot.request_capture()
	end
	if Screenshot.last_result then
		if Screenshot.last_result.error then
			Slab.Text("Last: " .. tostring(Screenshot.last_result.error))
		elseif Screenshot.last_result.relative_path then
			Slab.Text("Last: " .. Screenshot.last_result.relative_path)
		end
	end
	dev_hang_leave("stats:screenshot")

	dev_hang_enter("stats:gfx")
	for _, k in ipairs(gfx_stat_keys) do
		local v = stats.stats[k]
		if v ~= nil then
			Slab.Text(k .. ": " .. v)
		end
	end
	dev_hang_leave("stats:gfx")

	Slab.Separator()

	dev_hang_enter("stats:give")
	if Slab.BeginTree("devtools.stats.give", { Label = "Give" }) then
		Slab.BeginLayout("devtools.stats.layout_give", { Columns = 2 })
		for k, v in pairs(DevTools.metrics.give) do
			Slab.SetLayoutColumn(1)
			Slab.Text(k)
			Slab.SetLayoutColumn(2)
			Slab.Text(v)
		end
		Slab.EndLayout()
		Slab.EndTree()
	end
	dev_hang_leave("stats:give")

	dev_hang_enter("stats:remove")
	if Slab.BeginTree("devtools.stats.remove", { Label = "Remove" }) then
		Slab.BeginLayout("devtools.stats.layout_remove", { Columns = 2 })
		for k, v in pairs(DevTools.metrics.remove) do
			Slab.SetLayoutColumn(1)
			Slab.Text(k)
			Slab.SetLayoutColumn(2)
			Slab.Text(v)
		end
		Slab.EndLayout()
		Slab.EndTree()
	end
	dev_hang_leave("stats:remove")

	dev_hang_enter("stats:end")
	Slab.EndWindow()
	dev_hang_leave("stats:end")
end

function DevTools.draw_mouse()
	if not mouse.show then
		return
	end
	mouse.show = slab_window("mouse", {
		Title = mouse.title,
		IsOpen = mouse.show,
	})
	local mx, my = love.mouse.getPosition()
	local cx, cy = 0, 0
	local camera = DevTools.camera
	if camera then
		cx, cy = GameLayout.camera_to_world(camera, mx, my)
	end
	local str_m = string.format("Mouse: (%d, %d)", mx, my)
	local str_c = string.format("Camera: (%d, %d)", cx, cy)
	Slab.Text(str_m)
	Slab.Text(str_c)
	Slab.EndWindow()
end

function DevTools.init_input()
	for key_name in pairs(Inputs.current) do
		table.insert(input.keys, key_name)
	end

	local maps = Inputs.get_map_keys()
	local map_names = Inputs.get_map_names()
	for i, map_name in ipairs(map_names) do
		local current_map = maps[i]
		if not input.keys_maps[map_name] then
			input.keys_maps[map_name] = {}
		end
		for physical_key in pairs(current_map) do
			table.insert(input.keys_maps[map_name], physical_key)
		end
	end
end

function DevTools.draw_inputs()
	if not input.show then
		return
	end
	input.show = slab_window("input", {
		Title = input.title,
		IsOpen = input.show,
	})

	local current_map_name = Inputs.get_current_map_name()
	Slab.Text("Current Map: " .. current_map_name)
	Slab.Text("Hold Threshold: " .. string.format("%.2fs", Inputs.default_hold_threshold))
	Slab.Separator()

	Slab.BeginLayout("layout_inputs", { Columns = 5 })
	Slab.SetLayoutColumn(1)
	Slab.Text("Key")
	Slab.SetLayoutColumn(2)
	Slab.Text("Down")
	Slab.SetLayoutColumn(3)
	Slab.Text("Pressed")
	Slab.SetLayoutColumn(4)
	Slab.Text("Released")
	Slab.SetLayoutColumn(5)
	Slab.Text("Hold Time")

	for _, key_name in ipairs(input.keys) do
		Slab.SetLayoutColumn(1)
		Slab.Text(key_name)

		Slab.SetLayoutColumn(2)
		local is_down = Inputs.down(key_name)
		if is_down then Slab.Text("X") end

		Slab.SetLayoutColumn(3)
		local is_pressed = Inputs.pressed(key_name)
		if is_pressed then Slab.Text("X") end

		Slab.SetLayoutColumn(4)
		local is_released = Inputs.released(key_name)
		if is_released then Slab.Text("X") end

		Slab.SetLayoutColumn(5)
		local hold_time = Inputs.hold_timers[key_name] or 0
		if is_down then Slab.Text(string.format("%.3f", hold_time)) end
	end

	Slab.EndLayout()
	Slab.Separator()

	if Slab.BeginTree("Key Mappings") then
		local maps = Inputs.get_map_keys()
		local map_names = Inputs.get_map_names()

		for i, map_name in ipairs(map_names) do
			if Slab.BeginTree(map_name) then
				Slab.BeginLayout("layout_map_" .. i, { Columns = 2 })
				Slab.SetLayoutColumn(1)
				Slab.Text("Physical Key")
				Slab.SetLayoutColumn(2)
				Slab.Text("Mapped Action")

				local current_map = maps[i]
				for _, physical_key in ipairs(input.keys_maps[map_name]) do
					Slab.SetLayoutColumn(1)
					Slab.Text(physical_key)
					Slab.SetLayoutColumn(2)
					Slab.Text(current_map[physical_key])
				end

				Slab.EndLayout()
				Slab.EndTree()
			end
		end

		Slab.EndTree()
	end

	Slab.EndWindow()
end

function DevTools.draw_entities_list()
	if not entity_list.show then
		return
	end
	entity_list.show = slab_window("ent_list", {
		Title = entity_list.title,
		IsOpen = entity_list.show,
	})
	entity_list.t_es = GameStates.world:getEntities()
	entity_list.n_es_id = 0
	entity_list.n_active = 0
	for _, e in ipairs(entity_list.t_es) do
		if e:has("id") then
			entity_list.n_es_id = entity_list.n_es_id + 1
		end
		if not e:has("hidden") then
			entity_list.n_active = entity_list.n_active + 1
		end
	end
	Slab.Text("# of entities: " .. #entity_list.t_es)
	Slab.Text("# of entities with id: " .. entity_list.n_es_id)
	Slab.Text("# of active entities: " .. entity_list.n_active)

	if Slab.Button("Toggle List (with ID)") then
		entity_list.show_list = not entity_list.show_list
	end

	if entity_list.show_list then
		Slab.BeginLayout("layout_e_id", {
			Columns = cols,
		})
		local i = 1
		for _, e in ipairs(entity_list.t_es) do
			local id
			if e:has("id") then
				id = e:get("id").value
			end
			if id then
				Slab.SetLayoutColumn(i)
				local hidden = e:has("hidden")
				if Slab.CheckBox(not hidden, id, { Id = "devtools.ent_hide." .. id }) then
					hidden = not hidden
					if hidden then
						e:give("hidden")
					else
						e:remove("hidden")
					end
				end
				i = i + 1
				if i > cols then
					i = 1
				end
			end
		end
		Slab.EndLayout()
	end
	Slab.EndWindow()
end

function DevTools.draw_system_list()
	if not system_list.show then
		return
	end
	system_list.show = slab_window("systems", {
		Title = system_list.title,
		IsOpen = system_list.show,
	})
	Slab.BeginLayout("layout_systems", { Columns = 3 })
	local col = 1
	for _, v in ipairs(GameStates.world:getSystems()) do
		Slab.SetLayoutColumn(col)
		local title = v.debug_title or "?"
		if Slab.CheckBox(v.debug_enabled == true, title, {
			Id = "devtools.sys_en." .. title,
		}) then
			v.debug_enabled = not v.debug_enabled
			v:setEnabled(v.debug_enabled)
		end
		col = col + 1
		if col > 3 then
			col = 1
		end
	end
	Slab.EndLayout()
	Slab.EndWindow()
end

function DevTools.draw_component_list()
	if not component_list.show then
		return
	end
	component_list.show = slab_window("components", {
		Title = component_list.title,
		IsOpen = component_list.show,
	})

	local entities = GameStates.world:getEntities()
	for _, e in ipairs(entities) do
		if e:has("id") then
			local id = e:get("id").value
			if id then
				if Slab.BeginTree(id) then
					DevTools.slab_scope(id, function()
						local components = e:getComponents()
						if Slab.Button("Debug Pos", { Id = "debug_pos" }) then
							table.insert(DevTools.debug_pos, e)
						end
						Slab.SameLine()
						if Slab.Button("Clear Debug Pos", { Id = "clear_debug_pos" }) then
							tablex.clear(DevTools.debug_pos)
						end
						for k in pairs(components) do
							if Slab.BeginTree(k) then
								DevTools.slab_scope(k, function()
									local fn = slab_components[k]
									if fn then
										fn(e)
									end
								end)
								Slab.EndTree()
							end
						end
					end)
					Slab.EndTree()
				end
			end
		end
	end
	Slab.EndWindow()
end

function DevTools.draw_debug_list()
	if not debug_list.show then
		return
	end
	debug_list.show = slab_window("debug", {
		Title = debug_list.title,
		IsOpen = debug_list.show,
	})
	local slab_disabled = DevTools.slab_warmup > 0
	local state_id = GameStates.current_id
	local world = GameStates.world
	local active_names = {}
	local inactive_names = {}
	for _, name in ipairs(ECS.debug_system_names()) do
		if ECS.system_active_in_state(state_id, name) then
			active_names[#active_names + 1] = name
		else
			inactive_names[#inactive_names + 1] = name
		end
	end

	local col = 1
	local function draw_debug_sys(name, togglable)
		local sys_class = ECS.get_system_class(name)
		local v = world:hasSystem(sys_class) and world:getSystem(sys_class)
		local title = (v and v.debug_title) or name
		dev_hang_enter("debug list:" .. title)
		Slab.SetLayoutColumn(col)
		local shown
		if v then
			shown = v.debug_show == true
		elseif DevTools.flags[name] ~= nil then
			shown = DevTools.flags[name] == true
		else
			shown = false
		end
		local id_suffix = togglable and title or ("inactive." .. name)
		if Slab.CheckBox(shown, title, {
			Id = "devtools.debug_sys." .. id_suffix,
			Disabled = slab_disabled or not togglable,
		}) then
			if togglable and v then
				if v.debug_on_toggle then
					v:debug_on_toggle(title)
				else
					v.debug_show = not shown
				end
				if DevTools.flags[title] ~= nil then
					DevTools.flags[title] = v.debug_show == true
				end
			end
		end
		dev_hang_leave("debug list:" .. title)
		col = col + 1
		if col > 2 then
			col = 1
		end
	end

	Slab.BeginLayout("layout_debug", { Columns = 2 })
	for _, name in ipairs(active_names) do
		draw_debug_sys(name, true)
	end
	Slab.EndLayout()

	if #inactive_names > 0 then
		local label = string.format("Not in state (%d)", #inactive_names)
		if Slab.BeginTree("devtools.debug_inactive", { Label = label }) then
			col = 1
			Slab.BeginLayout("layout_debug_inactive", { Columns = 2 })
			for _, name in ipairs(inactive_names) do
				draw_debug_sys(name, false)
			end
			Slab.EndLayout()
			Slab.EndTree()
		end
	end
	Slab.EndWindow()
end

function DevTools.slab_hidden(e)
	assert:entity(e)
	if not e:has("hidden") and not e:has("dev_hidden") then return end
	if Slab.CheckBox(e:has("hidden"), "hidden", { Id = "hidden" }) then
		if e:has("hidden") then
			e:remove("hidden"):give("dev_hidden")
		else
			e:give("hidden"):remove("dev_hidden")
		end
	end
end

function DevTools.slab_id(e)
	assert:entity(e)
	if not e:has("id") then return end
	local id = e:get("id")
	Slab.Text("id: " .. id.value)
	if id.sub_id then
		Slab.Text("sub id: " .. id.sub_id)
	end
end

function DevTools.slab_color(e)
	assert:entity(e)
	if not e:has("color") then return end
	UIWrapper.color(e:get("color").value)
end

function DevTools.slab_z_index(e)
	assert:entity(e)
	if not e:has("z_index") then return end
	local id = e:get("id").value
	local z_index = e:get("z_index")
	if Slab.CheckBox(z_index.sortable, id .. ".sortable") then
		z_index.sortable = not z_index.sortable
	end
	z_index.value, _, _ = UIWrapper.edit_number(id .. ".z_index", z_index.value, true)
end

function DevTools.slab_sprite(e)
	assert:entity(e)
	if not e:has("sprite") then return end
	if Slab.Button("Show Sprite") then
		image_viewer.show = true
		image_viewer.e = e
		image_viewer.mode = Enums.dev_image_view.quad
	end
	Slab.SameLine()
	if Slab.Button("Show Full") then
		image_viewer.show = true
		image_viewer.e = e
		image_viewer.mode = Enums.dev_image_view.full
	end
end

function DevTools.slab_attach_to(e)
	assert:entity(e)
	if not e:has("attach_to") then return end
	local attach_to = e:get("attach_to")
	local e_other = GameStates.world:getEntityByKey(attach_to.key)
	Slab.Text("Attached to ID: " .. e_other:get("id").value)
	if e:has("attach_to_offset") and Slab.BeginTree("attach_to_offset", { Title = "Attach to offset" }) then
		local ato = e:get("attach_to_offset")
		ato.ox, _, _ = UIWrapper.edit_number("ox", ato.ox, true)
		ato.oy, _, _ = UIWrapper.edit_number("oy", ato.oy, true)
		Slab.EndTree()
	end
end

function DevTools.slab_pos(e)
	assert:entity(e)
	if not e:has("pos") then return end
	local pos = e:get("pos")
	pos.x, _, _ = UIWrapper.edit_number("x", pos.x, true)
	pos.y, _, _ = UIWrapper.edit_number("y", pos.y, true)
end

function DevTools.slab_transform(e)
	assert:entity(e)
	if e:has("transform") then
		local transform = e:get("transform")
		if Slab.BeginTree("Transform") then
			transform.rotation, _, _ = UIWrapper.edit_range("r", transform.rotation, 0, 1, false)
			transform.sx, _, _ = UIWrapper.edit_number("sx", transform.sx, false)
			transform.sy, _, _ = UIWrapper.edit_number("sy", transform.sy, false)
			transform.ox, _, _ = UIWrapper.edit_number("ox", transform.ox, false)
			transform.oy, _, _ = UIWrapper.edit_number("oy", transform.oy, false)
			transform.kx, _, _ = UIWrapper.edit_number("kx", transform.kx, false)
			transform.ky, _, _ = UIWrapper.edit_number("ky", transform.ky, false)
			Slab.EndTree()
		end
	end

	if e:has("quad") and e:has("quad_transform") then
		local quad_transform = e:get("quad_transform")
		if Slab.BeginTree("Quad Transform") then
			quad_transform.rotation, _, _ = UIWrapper.edit_range("r", quad_transform.rotation, 0, 1, false)
			quad_transform.sx, _, _ = UIWrapper.edit_number("sx", quad_transform.sx, false)
			quad_transform.sy, _, _ = UIWrapper.edit_number("sy", quad_transform.sy, false)
			quad_transform.ox, _, _ = UIWrapper.edit_number("ox", quad_transform.ox, false)
			quad_transform.oy, _, _ = UIWrapper.edit_number("oy", quad_transform.oy, false)
		Slab.EndTree()
		end
	end
end

slab_components = {
	attach_to = DevTools.slab_attach_to,
	attach_to_offset = DevTools.slab_attach_to,
	color = DevTools.slab_color,
	dev_hidden = DevTools.slab_hidden,
	hidden = DevTools.slab_hidden,
	id = DevTools.slab_id,
	pos = DevTools.slab_pos,
	sprite = DevTools.slab_sprite,
	transform = DevTools.slab_transform,
	z_index = DevTools.slab_z_index,
}

function DevTools.register_slab_component(name, fn)
	assert:type(name, T_STR)
	assert:type(fn, T_FUN)
	slab_components[name] = fn
end

function DevTools.draw_fade()
	if not fade.show then return end
	fade.show = slab_window("Fade", {
		Title = fade.title,
		IsOpen = fade.show,
	})
	local f = Fade.getColor()
	UIWrapper.color(f)

	Slab.Text("State: " .. Fade.state)
	Slab.Text("Duration: " .. Fade.duration)
	Slab.Text("Delay: " .. Fade.delay)
	Slab.EndWindow()
end

function DevTools.draw_image_viewer()
	if not image_viewer.show then return end
	image_viewer.show = slab_window("Image Viewer", {
		Title = image_viewer.title,
		IsOpen = image_viewer.show,
	})
	if Slab.Button("Close") then
		image_viewer.show = false
		image_viewer.e = nil
	end

	local e = image_viewer.e
	if e then
		Slab.SameLine()
		Slab.Text("Mode: " .. image_viewer.mode)
		if e:has("sprite") then
			local sprite = e:get("sprite")
			if image_viewer.mode == Enums.dev_image_view.quad and e:has("quad") then
				local quad = e:get("quad")
				local subx, suby, subw, subh = quad.quad:getViewport()
				Slab.Image(e:get("id").value,
					{
						Image = sprite.image,
						SubX = subx, SubY = suby,
						SubW = subw, SubH = subh,
						W = subw * 2, H = subh * 2,
					}
				)
			elseif image_viewer.mode == Enums.dev_image_view.full then
				Slab.Image(e:get("id").value, {
					Image = sprite.image,
					W = sprite.iw, H = sprite.ih,
				})
			end
		end
	end
	Slab.EndWindow()
end

function DevTools.draw_designer()
	if not designer.show then
		return
	end

	designer.show = slab_window("designer", {
		Title = designer.title,
		IsOpen = designer.show,
	})

	Slab.Text("Select Entity:")
	Slab.SameLine()
	if Slab.CheckBox(designer.show_outline, "outline", { Id = "designer.outline" }) then
		designer.show_outline = not designer.show_outline
	end
	Slab.SameLine()
	if Slab.BeginComboBox("cb_designer_e", { Selected = designer.selected }) then
		local entities = GameStates.world:getEntities()
		for _, e in ipairs(entities) do
			if e:has("room_item") and e:has("id") and e:has("pos") and e:has("sprite") then
				if Slab.TextSelectable(e:get("id").value) then
					designer.selected = e:get("id").value
					designer.selected_e = e
					tablex.clear(DevTools.debug_pos)
					table.insert(DevTools.debug_pos, e)
					break
				end
			end
		end
		Slab.EndComboBox()
	end

	if designer.selected_e then
		Slab.Separator()
		Slab.Text("Selected Entity: " .. designer.selected_e:get("id").value)
		Slab.Text("Position:")
		local pos = designer.selected_e:get("pos")
		local z_index = designer.selected_e:get("z_index")
		pos.x, _, _ = UIWrapper.edit_number("x", pos.x, true)
		pos.y, _, _ = UIWrapper.edit_number("y", pos.y, true)
		z_index.value, _, _ = UIWrapper.edit_number("z", z_index.value, true)
		if Slab.CheckBox(z_index.sortable, "sortable", { Id = "designer.sortable" }) then
			z_index.sortable = not z_index.sortable
		end

		if Slab.Button("Print", { Id = "designer.print" }) then
			print("id", designer.selected_e:get("id").value)
			print("x", pos.x)
			print("y", pos.y)
		end
	else
		Slab.Text("No entity selected")
	end

	Slab.EndWindow()
end

function DevTools.draw_rect_selector()
	if not rect_selector.show then
		return
	end

	rect_selector.show = slab_window("rect_selector", {
		Title = rect_selector.title,
		IsOpen = rect_selector.show,
	})

	Slab.Text("LMB drag in world to add rect")
	if Slab.Button("Clear All") then
		tablex.clear(rect_selector.boxes)
	end

	for i = #rect_selector.boxes, 1, -1 do
		local box = rect_selector.boxes[i]
		Slab.Separator()
		Slab.Text(string.format(
			"x: %d  y: %d  w: %d  h: %d",
			math.floor(box.x),
			math.floor(box.y),
			math.floor(box.w),
			math.floor(box.h)
		))
		Slab.Text("id:")
		Slab.SameLine()
		if Slab.Input("rect_sel_id_" .. i, {
			Text = box.id,
			ReturnOnText = false,
		}) then
			box.id = Slab.GetInputText()
		end
		Slab.SameLine()
		if Slab.Button("Print##rect_" .. i) then
			print("id", box.id)
			print("x", box.x)
			print("y", box.y)
			print("w", box.w)
			print("h", box.h)
		end
		Slab.SameLine()
		if Slab.Button("Clear##rect_" .. i) then
			table.remove(rect_selector.boxes, i)
		end
	end

	Slab.EndWindow()
end

function DevTools.build_room_map_layout()
	room_map.graph = RoomMap.build_from_rooms(Data.Rooms)
end

function DevTools.room_map_wheel(mx, my, wy)
	local ww, wh = love.graphics.getDimensions()
	local old_zoom = room_map.zoom
	local new_zoom = math.max(0.25, math.min(4, old_zoom + wy * 0.1))
	local world_x = (mx - ww / 2 - room_map.pan_x) / old_zoom
	local world_y = (my - wh / 2 - room_map.pan_y) / old_zoom
	room_map.zoom = new_zoom
	room_map.pan_x = mx - ww / 2 - world_x * new_zoom
	room_map.pan_y = my - wh / 2 - world_y * new_zoom
end

function DevTools.save_room_map_png()
	if not room_map.graph then
		DevTools.build_room_map_layout()
	end

	local map_font = room_map.font or font
	local filepath, err = RoomMap.export_png(room_map.graph, nil, {
		font = map_font,
		current_id = GameStates.current_id,
	})
	if not filepath then
		Log.warn("Room map: failed to save", err)
		return
	end

	local rel = filepath:match("/dev/(.+)$") or filepath
	room_map.save_message = "dev/" .. rel
	room_map.save_message_until = love.timer.getTime() + 3
	Log.info("Room map saved:", filepath)
end

function DevTools.draw_room_map()
	if not room_map.graph then
		DevTools.build_room_map_layout()
	end

	local ww, wh = love.graphics.getDimensions()
	local prev_font = love.graphics.getFont()
	local prev_r, prev_g, prev_b, prev_a = love.graphics.getColor()
	local prev_line_width = love.graphics.getLineWidth()

	love.graphics.setColor(0, 0, 0, 0.75)
	love.graphics.rectangle(Enums.mode.fill, 0, 0, ww, wh)

	love.graphics.push()
	love.graphics.translate(ww / 2 + room_map.pan_x, wh / 2 + room_map.pan_y)
	love.graphics.scale(room_map.zoom)

	local map_font = room_map.font or font
	love.graphics.setFont(map_font)
	RoomMap.draw(room_map.graph, {
		current_id = GameStates.current_id,
		zoom = room_map.zoom,
		font = map_font,
	})

	love.graphics.pop()

	love.graphics.setFont(map_font)
	love.graphics.setColor(1, 1, 1, 0.85)
	love.graphics.print("scroll: zoom, drag: pan or wasd, P: save PNG, M: toggle, Esc: close", 12, wh - 28)
	local current_id = GameStates.current_id
	if current_id then
		love.graphics.print("Current: " .. tostring(current_id), 12, wh - 48)
	end
	if room_map.save_message and love.timer.getTime() < room_map.save_message_until then
		love.graphics.setColor(0.5, 1, 0.6, 1)
		love.graphics.print("Saved: " .. room_map.save_message, 12, wh - 68)
	end

	love.graphics.setFont(prev_font)
	love.graphics.setColor(prev_r, prev_g, prev_b, prev_a)
	love.graphics.setLineWidth(prev_line_width)
end

function DevTools.draw_bg_asset_processor_panel()
	local _, wh = love.graphics.getDimensions()
	local panel_w = bg_asset_processor.panel_width

	bg_asset_processor.show = slab_window("bg_asset_processor", {
		Title = bg_asset_processor.title,
		IsOpen = bg_asset_processor.show,
		X = 8,
		Y = 8,
		W = panel_w,
		H = wh - 16,
		AllowMove = true,
		AllowResize = false,
	})

	local asset = BgAssetProcessor.get_current_asset()
	local n = #BgAssetProcessor.assets
	Slab.Text(string.format("%s (%d/%d)", asset.label, BgAssetProcessor.index, n))
	Slab.Text(asset.rel_path)
	Slab.Text("Export: " .. asset.gen_path)
	Slab.Separator()

	if Slab.Button("Prev") then
		BgAssetProcessor.prev()
	end
	Slab.SameLine()
	if Slab.Button("Next") then
		BgAssetProcessor.next()
	end
	Slab.SameLine()
	if Slab.Button("Generate Asset") then
		BgAssetProcessor.export_current()
	end
	Slab.SameLine()
	if Slab.Button("Generate All") then
		BgAssetProcessor.export_all()
	end

	Slab.Separator()
	Slab.Text("Runtime PP applies in-game on top of _gen assets.")
	Slab.Text("Export is cell_grid only.")

	if Slab.CheckBox(Data.BgAssets.get_use_gen(GameStates.world), "Use _gen assets in game") then
		local use_gen = not Data.BgAssets.get_use_gen(GameStates.world)
		if GameStates.world then
			GameStates.world:emit("set_bg_gen", use_gen)
		end
	end

	if Slab.CheckBox(bg_asset_processor.show_original, "Show original") then
		bg_asset_processor.show_original = not bg_asset_processor.show_original
	end
	Slab.SameLine()
	if Slab.CheckBox(BgAssetProcessor.preview_runtime_pp, "Preview with runtime PP") then
		BgAssetProcessor.preview_runtime_pp = not BgAssetProcessor.preview_runtime_pp
		if BgAssetProcessor.preview_runtime_pp and not BgAssetProcessor.ensure_preview_effects() then
			BgAssetProcessor.preview_runtime_pp = false
			Slab.Text("LUT not loaded in current state")
		end
		BgAssetProcessor.mark_dirty()
	end

	local cell = BgAssetProcessor.cell_grid
	local params = cell:get_params()

	local _ = nil
	params.cell_size, _, _ = UIWrapper.edit_range("cell_size", params.cell_size, 2, 32, true)
	cell.cell_size = params.cell_size
	params.levels, _, _ = UIWrapper.edit_range("levels", params.levels, 2, 32, true)
	cell.levels = params.levels
	params.dither_amount, _, _ = UIWrapper.edit_range("dither_amount", params.dither_amount, 0, 2, false)
	cell.dither_amount = params.dither_amount
	params.hue_preserve, _, _ = UIWrapper.edit_range("hue_preserve", params.hue_preserve, 0, 1, false)
	cell.hue_preserve = params.hue_preserve
	params.contrast, _, _ = UIWrapper.edit_range("contrast", params.contrast, 0, 4, false)
	cell.contrast = params.contrast
	params.offset, _, _ = UIWrapper.edit_range("offset", params.offset, -1, 1, false)
	cell.offset = params.offset
	params.grain, _, _ = UIWrapper.edit_range("grain", params.grain, 0, 1, false)
	cell.grain = params.grain
	params.seed, _, _ = UIWrapper.edit_range("seed", params.seed, 0, 100, true)
	cell.seed = params.seed

	if Slab.CheckBox(params.light_enabled, "light_enabled") then
		params.light_enabled = not params.light_enabled
		cell.light_enabled = params.light_enabled
	end
	params.light_pos[1], _, _ = UIWrapper.edit_range("light_x", params.light_pos[1], 0, 1, false)
	cell.light_pos[1] = params.light_pos[1]
	params.light_pos[2], _, _ = UIWrapper.edit_range("light_y", params.light_pos[2], 0, 1, false)
	cell.light_pos[2] = params.light_pos[2]
	params.light_radius, _, _ = UIWrapper.edit_range("light_radius", params.light_radius, 0.05, 1.5, false)
	cell.light_radius = params.light_radius
	params.light_falloff, _, _ = UIWrapper.edit_range("light_falloff", params.light_falloff, 0, 1, false)
	cell.light_falloff = params.light_falloff

	cell:send_values()
	BgAssetProcessor.mark_dirty()

	if Slab.Button("Reload shader") then
		BgAssetProcessor.reload_shader()
	end

	if BgAssetProcessor.save_message and love.timer.getTime() < BgAssetProcessor.save_message_until then
		Slab.Text("Saved: " .. BgAssetProcessor.save_message)
	end

	Slab.EndWindow()
end

function DevTools.draw_bg_asset_processor()
	local ww, wh = love.graphics.getDimensions()
	local prev_r, prev_g, prev_b, prev_a = love.graphics.getColor()
	local panel_w = bg_asset_processor.panel_width
	local preview_x = panel_w + 8
	local preview_w = ww - preview_x - 8
	local pad = 16

	love.graphics.setColor(0.12, 0.12, 0.14, 0.35)
	love.graphics.rectangle(Enums.mode.fill, preview_x, 0, preview_w + 8, wh)
	love.graphics.setColor(0.35, 0.35, 0.4, 0.6)
	love.graphics.setLineWidth(1)
	love.graphics.line(panel_w + 4, 0, panel_w + 4, wh)

	local canvas = BgAssetProcessor.get_preview_canvas()
	local asset = BgAssetProcessor.get_current_asset()
	local cw, ch = canvas:getDimensions()
	local max_w = preview_w - pad * 2
	local max_h = wh - pad * 2 - 36

	if bg_asset_processor.show_original then
		local source = BgAssetProcessor.get_image_for_asset(asset)
		local half_max_w = (max_w - pad) / 2
		local scale = math.min(half_max_w / cw, max_h / ch)
		local dw, dh = cw * scale, ch * scale
		local y = (wh - dh) / 2
		local left_x = preview_x + pad

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(source, left_x + (half_max_w - dw) / 2, y, 0, scale, scale)
		love.graphics.draw(
			canvas,
			left_x + half_max_w + pad + (half_max_w - dw) / 2,
			y,
			0,
			scale,
			scale
		)

		love.graphics.setColor(1, 1, 1, 0.9)
		love.graphics.print("Original", left_x, y - 18)
		love.graphics.print("Processed", left_x + half_max_w + pad, y - 18)
	else
		local scale = math.min(max_w / cw, max_h / ch)
		local dw, dh = cw * scale, ch * scale
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(
			canvas,
			preview_x + pad + (max_w - dw) / 2,
			(wh - dh) / 2,
			0,
			scale,
			scale
		)
	end

	love.graphics.setColor(1, 1, 1, 0.85)
	love.graphics.print(
		"Preview (Left/Right: assets, G: generate, Shift+G: all, B/Esc: close)",
		preview_x + pad,
		wh - 24
	)
	if BgAssetProcessor.save_message and love.timer.getTime() < BgAssetProcessor.save_message_until then
		love.graphics.setColor(0.5, 1, 0.6, 1)
		love.graphics.print("Saved: " .. BgAssetProcessor.save_message, preview_x + pad, wh - 44)
	end

	love.graphics.setColor(prev_r, prev_g, prev_b, prev_a)
	love.graphics.setLineWidth(1)
end

function DevTools.toggle_editor_layout()
	if not DEV then
		return
	end
	GameLayout.toggle_editor()
	if GameStates.is_ready and GameStates.world then
		GameStates.world:emit("editor_viewport_changed")
	end
end

function DevTools.toggle_slab_minimize()
	if DevTools.slab_minimize_backup then
		local backup = DevTools.slab_minimize_backup
		for panel, was_open in pairs(backup.panels) do
			panel.show = was_open
		end
		for sys, was_open in pairs(backup.systems) do
			sys.debug_show = was_open
		end
		for effect, was_open in pairs(backup.pp_effects) do
			effect.debug_show = was_open
		end
		DevTools.slab_main_list_hidden = backup.main_list_hidden
		DevTools.slab_minimize_backup = nil
		return
	end

	local backup = {
		panels = {},
		systems = {},
		pp_effects = {},
		main_list_hidden = DevTools.slab_main_list_hidden,
	}
	for _, panel in ipairs(list) do
		backup.panels[panel] = panel.show
		panel.show = false
	end
	if GameStates.world then
		for _, sys in ipairs(GameStates.world:getSystems()) do
			if sys.debug_update or sys.debug_draw then
				backup.systems[sys] = sys.debug_show == true
				sys.debug_show = false
			end
		end
	end
	if DevTools.pp_effects then
		for _, effect in ipairs(DevTools.pp_effects) do
			if effect.debug_update then
				backup.pp_effects[effect] = effect.debug_show == true
				effect.debug_show = false
			end
		end
	end
	DevTools.slab_main_list_hidden = true
	DevTools.slab_minimize_backup = backup
end

function DevTools.end_draw()
	if stats.show then
		stats.stats = love.graphics.getStats(stats.stats)
		if stats.exclude_slab then
			stats.stats = Slab.CalculateStats(stats.stats)
		end
	end
end

function DevTools.keypressed(key)
	assert:type(key, T_STR)
	if not GameStates.world then return end

	if DevTools.cli.show then
		if key == "return" then
			GameStates.world:emit(DevTools.cli.buffer)
			DevTools.cli.buffer = ""
			DevTools.cli.show = false
		elseif key == "backspace" then
			DevTools.cli.buffer = string.sub(DevTools.cli.buffer, 0, #DevTools.cli.buffer-1)
		elseif key == "escape" then
			DevTools.cli.buffer = ""
			DevTools.cli.show = false
		elseif key == "lshift" or key == "rshift" then
			Log.warn("unhandled", key)
		else
			if key == "-" then key = "_" end --INFO: VERY HACKY!
			DevTools.cli.buffer = DevTools.cli.buffer .. key
		end
		return
	end

	if key == "m" then
		room_map.show = not room_map.show
	end

	if bg_asset_processor.show then
		if key == "left" then
			BgAssetProcessor.prev()
		elseif key == "right" then
			BgAssetProcessor.next()
		elseif key == "g" then
			if love.keyboard.isDown("lshift") or love.keyboard.isDown("rshift") then
				BgAssetProcessor.export_all()
			else
				BgAssetProcessor.export_current()
			end
		elseif key == "escape" or key == "b" then
			bg_asset_processor.show = false
		end
		return
	end

	if room_map.show then
		local speed = 32
		if key == "w" then
			room_map.pan_y = room_map.pan_y + speed
		elseif key == "s" then
			room_map.pan_y = room_map.pan_y - speed
		elseif key == "a" then
			room_map.pan_x = room_map.pan_x + speed
		elseif key == "d" then
			room_map.pan_x = room_map.pan_x - speed
		elseif key == "escape" then
			room_map.show = false
		elseif key == "p" then
			DevTools.save_room_map_png()
		end
		return
	end

	if Slab.IsAnyInputFocused() then
		return
	end

	if key == "`" then
		if love.keyboard.isDown("lshift") then
			DevTools.cli.show = not DevTools.cli.show
		else
			DevTools.show = not DevTools.show
			Slab.EnableStats(DevTools.show)
			if DevTools.show then
				DevTools.slab_warmup = 2
			end
		end
	-- elseif key == "m" then
	-- 	GameStates.world:emit("save_game")
	-- elseif key == "l" then
	-- 	GameStates.world:emit("load_game")
	elseif key == "space" then
		DevTools.pause = not DevTools.pause
	elseif key == "tab" then
		DevTools.toggle_editor_layout()
	elseif key == "t" then
		GameStates.world:emit("survival_toggle")
	elseif key == "s" then
		if love.keyboard.isDown("lshift") or love.keyboard.isDown("rshift") then
			Screenshot.request_capture()
		else
			DevTools.show_fps = not DevTools.show_fps
		end
	elseif key == "f" then
		fade.show = not fade.show
	elseif key == "u" and DevTools.show then
		DevTools.toggle_slab_minimize()
	elseif key == "m" and DevTools.show then
		room_map.show = not room_map.show
		if room_map.show then
			DevTools.build_room_map_layout()
		end
	elseif key == "b" and DevTools.show then
		bg_asset_processor.show = not bg_asset_processor.show
		if bg_asset_processor.show then
			BgAssetProcessor.init()
			BgAssetProcessor.apply_asset_light_defaults()
			BgAssetProcessor.mark_dirty()
		end
	elseif key == "h" then
		GameStates.world:emit("debug_hot_reload")
	elseif key == "r" then
		love.event.quit("restart")
	elseif key == "c" then
		GameStates.world:emit("debug_on_toggle", "camera")
	elseif key == "l" then
		GameStates.world:emit("dev_deffered_lighting_full_light")
	elseif key == "y" and GameStates.world then
		GameStates.world:emit("toggle_bg_gen")
	elseif key == "escape" and DevTools.show then
		love.event.quit()
	else
		GameStates.world:emit("debug_keypressed", key)
	end
end

function DevTools.wheelmoved(wx, wy)
	if not GameStates.world then
		return
	end

	if room_map.show then
		local mx, my = love.mouse.getPosition()
		DevTools.room_map_wheel(mx, my, wy)
		return
	end

	GameStates.world:emit("debug_wheelmoved", wx, wy)
end

function DevTools.mousepressed(mx, my, mb)
	if not GameStates.world then
		return
	end

	if room_map.show then
		if mb == 1 or mb == 2 then
			room_map.dragging = true
		end
		return
	end

	if rect_selector.show and mb == 1 and not Slab.IsAnyInputFocused() and not bg_asset_processor.show then
		rect_selector.awaiting_press = true
	end

	if designer.show and designer.selected_e and mb == 1 then
		local camera = DevTools.camera
		local world_x, world_y = mx, my
		if camera then
			world_x, world_y = GameLayout.camera_to_world(camera, mx, my)
		end

		local pos = designer.selected_e:get("pos")
		local dist = math.sqrt((world_x - pos.x)^2 + (world_y - pos.y)^2)
		if dist < 40 then
			designer.dragging = true
			designer.drag_offset_x = world_x - pos.x
			designer.drag_offset_y = world_y - pos.y
		end
	end

	GameStates.world:emit("debug_mousepressed", mx, my, mb)
end

function DevTools.mousereleased(mx, my, mb)
	if not GameStates.world then
		return
	end

	if room_map.show then
		if mb == 1 or mb == 2 then
			room_map.dragging = false
		end
		return
	end

	if mb == 1 then
		rect_selector.awaiting_press = false
	end

	if (rect_selector.dragging or rect_selector.press_pending) and mb == 1 then
		if rect_selector.dragging then
			local world_x, world_y = rect_selector_world(mx, my)
			rect_selector.drag_end_x = world_x
			rect_selector.drag_end_y = world_y
			local x, y, w, h = normalize_rect(
				rect_selector.drag_start_x,
				rect_selector.drag_start_y,
				rect_selector.drag_end_x,
				rect_selector.drag_end_y
			)
			if w >= 1 and h >= 1 then
				table.insert(rect_selector.boxes, {
					id = "rect_" .. rect_selector.next_id,
					x = x,
					y = y,
					w = w,
					h = h,
				})
				rect_selector.next_id = rect_selector.next_id + 1
			end
		end
		rect_selector.dragging = false
		rect_selector.press_pending = false
		return
	end

	if mb == 1 then
		designer.dragging = false
	end

	GameStates.world:emit("debug_mousereleased", mx, my, mb)
end

function DevTools.mousemoved(mx, my, dx, dy)
	if not GameStates.world then return end

	if room_map.show then
		if room_map.dragging then
			room_map.pan_x = room_map.pan_x + dx
			room_map.pan_y = room_map.pan_y + dy
		end
		return
	end

	if rect_selector.press_pending or rect_selector.dragging then
		if not love.mouse.isDown(1) then
			rect_selector.press_pending = false
			rect_selector.dragging = false
			return
		end

		local world_x, world_y = rect_selector_world(mx, my)
		if rect_selector.press_pending and not rect_selector.dragging then
			if not Slab.IsVoidHovered() then
				rect_selector.press_pending = false
				return
			end
			local drag_dx = world_x - rect_selector.drag_start_x
			local drag_dy = world_y - rect_selector.drag_start_y
			if math.abs(drag_dx) >= 1 or math.abs(drag_dy) >= 1 then
				rect_selector.dragging = true
			end
		end
		if rect_selector.dragging then
			rect_selector.drag_end_x = world_x
			rect_selector.drag_end_y = world_y
		end
		return
	end

	if designer.show and designer.dragging and designer.selected_e then
		local camera = DevTools.camera
		local world_x, world_y = mx, my
		if camera then
			world_x, world_y = GameLayout.camera_to_world(camera, mx, my)
		end

		local pos = designer.selected_e:get("pos")
		pos.x = world_x - designer.drag_offset_x
		pos.y = world_y - designer.drag_offset_y
	end

	if DevTools.debug_bump_drag or (designer.show and designer.dragging) then
		GameStates.world:emit("debug_mousemoved", mx, my, dx, dy)
	end
end

function DevTools.clear()
	tablex.clear(DevTools.metrics.give)
	tablex.clear(DevTools.metrics.remove)
end

return DevTools
