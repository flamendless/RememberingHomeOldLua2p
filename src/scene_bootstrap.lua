local SceneBootstrap = {}

function SceneBootstrap.build_post_process(list)
	assert:type(list, T_TAB)
	local shaders = {}
	for _, entry in ipairs(list) do
		assert:type(entry, T_STR)
		local pp = Data.Ref.instantiate(entry)
		tablex.push(shaders, pp)
	end
	return shaders
end

function SceneBootstrap.set_player_caps(world, e_player, caps)
	assert:world(world)
	assert:entity(e_player)
	assert:type_or_nil(caps, T_TAB)
	if not caps then
		return
	end
	if caps.move ~= nil then
		world:emit("toggle_component", e_player, Enums.player_cap.can_move, caps.move)
	end
	if caps.interact ~= nil then
		world:emit("toggle_component", e_player, Enums.player_cap.can_interact, caps.interact)
	end
	if caps.run ~= nil then
		world:emit("toggle_component", e_player, Enums.player_cap.can_run, caps.run)
	end
	if caps.lighter ~= nil then
		world:emit("toggle_component", e_player, Enums.player_cap.can_lighter, caps.lighter)
	end
end

function SceneBootstrap.apply_player_caps(world, caps)
	assert:world(world)
	world:emit("spawn_player", function(e_player)
		SceneBootstrap.set_player_caps(world, e_player, caps)
	end)
end

function SceneBootstrap.interior_state_init(state_sys, state_id, on_player)
	assert:system(state_sys)
	assert:world(state_sys.world)
	assert:type(state_id, T_STR)
	assert:type_or_nil(on_player, T_FUN)

	local doc = Data.RoomRegistry.get_by_state(state_id)
	local caps = doc and doc.scene_config and doc.scene_config.player_caps

	state_sys.world:emit("spawn_player", function(e_player)
		state_sys.world:emit("camera_follow", e_player, 0.25)
		SceneBootstrap.set_player_caps(state_sys.world, e_player, caps)
		if on_player then
			on_player(e_player)
		end
	end)

	SceneBootstrap.default_state_init(state_sys, state_sys.camera)
end

function SceneBootstrap.interior_state_update(state_sys, dt)
	assert:system(state_sys)
	assert:type(dt, T_NUM)
	state_sys.world:emit("preupdate", dt)
	state_sys.world:emit("update", dt)
end

function SceneBootstrap.interior_state_draw(state_sys, billboard_glow)
	assert:system(state_sys)
	if billboard_glow == nil and state_sys._state_id then
		billboard_glow = ECS.system_active_in_state(state_sys._state_id, "billboard_glow")
	end
	state_sys.world:emit("begin_deferred_lighting", state_sys.camera, state_sys.canvas)
	if billboard_glow then
		state_sys.world:emit("draw_billboard_glow", state_sys.camera)
	end
	state_sys.world:emit("end_deferred_lighting")
	GameLayout.apply_camera(state_sys.camera)
	love.graphics.setCanvas(state_sys.canvas.canvas)
	state_sys.world:emit("draw_interior_overlays", state_sys.camera)
	love.graphics.setCanvas()
	state_sys.world:emit("apply_post_process", state_sys.canvas)
	GameLayout.begin_screen_ui()
	state_sys.world:emit("draw_ui")
	Fade.draw()
	GameLayout.end_screen_ui()
end

function SceneBootstrap.interior_draw_ex(state_sys)
	assert:system(state_sys)
	state_sys.world:emit("draw_bg")
	state_sys.world:emit("draw")
end

function SceneBootstrap.default_state_init(state_sys, camera)
	assert:system(state_sys)
	assert(Gamera.isCamera(camera), camera)
	state_sys.timeline = TLE.Do(function()
		Fade.fade_in(nil, 1)
		camera:setScale(4)
		state_sys.timeline:Pause()
	end)
end

function SceneBootstrap.bg_dimensions(doc)
	assert:type(doc, T_TAB)
	assert:type(doc.bg, T_TAB)
	assert:type(doc.bg.key, T_STR)
	local key = doc.bg.key
	local img = Resources.data.images[key]
	assert(img, "bg image missing: " .. key)
	local w, h = img:getDimensions()
	local mult = doc.scene_config and doc.scene_config.scale_bounds and doc.scene_config.scale_bounds.sx or 1
	return w * mult, h, mult
end

function SceneBootstrap.apply_scene_bgm(world, doc)
	assert:world(world)
	assert:type(doc, T_TAB)
	Sfx.stop_bgm(world)
	local bgm = doc.scene_config and doc.scene_config.bgm
	if bgm then
		Sfx.start_bgm(world, bgm)
	end
end

function SceneBootstrap.setup_interior_camera(state_sys, state_id)
	assert:system(state_sys)
	assert:world(state_sys.world)
	assert:type(state_id, T_STR)
	local doc = Data.RoomRegistry.get_by_state(state_id)
	assert(doc and doc.kind == Enums.room_kind.interior, state_id)
	Sfx.stop_bgm(state_sys.world)
	local rw, h, mult = SceneBootstrap.bg_dimensions(doc)

	state_sys.canvas = Canvas.create_game_framebuffer()
	state_sys.scale = GameLayout.fit_scale(rw / mult, h)
	state_sys.camera = GameLayout.make_camera(0, 0, rw, h)
	state_sys.id = doc.scene

	local world = state_sys.world
	Concord.entity(world):assemble(Assemblages.Common.camera, state_sys.camera, state_sys.scale, rw, h)
	local bg_key = doc.bg.key or doc.scene
	if mult ~= 1 then
		Concord.entity(world):assemble(Assemblages.Common.bg, bg_key, rw)
	else
		Concord.entity(world):assemble(Assemblages.Common.bg, bg_key)
	end

	local bounds_opt = { room_id = state_id }
	if mult ~= 1 then
		bounds_opt.sx = mult
	end
	world:emit("create_room_bounds", rw, h, bounds_opt)
	world:emit("load_scene", state_id)

	local cfg = doc.scene_config or {}
	if cfg.post_process then
		world:emit("setup_post_process", SceneBootstrap.build_post_process(cfg.post_process))
	end
	if cfg.ambiance_key then
		world:emit("set_ambiance", Palette.get_diffuse(cfg.ambiance_key))
	end
	if not Save.data.shed_generator.on then
		world:emit("set_visibility", true, cfg.visibility or Data.Visibility.dark_room)
	elseif cfg.visibility and state_id == Enums.game_state.TotallyDarkRoom then
		world:emit("set_visibility", true, cfg.visibility)
	end
	world:emit("set_draw", "ev_draw_ex")
	SceneBootstrap.apply_scene_bgm(world, doc)
	return doc
end

function SceneBootstrap.on_editor_viewport_changed(state_sys, world_w, world_h)
	assert:system(state_sys)
	assert:type(world_w, T_NUM)
	assert:type(world_h, T_NUM)
	if state_sys.canvas then
		GameLayout.resize_game_framebuffer(state_sys.canvas)
	end
	if state_sys.camera and state_sys.world then
		state_sys.scale = GameLayout.fit_scale(world_w, world_h)
		state_sys.world:emit("set_camera_transform", state_sys.camera, { scale = state_sys.scale })
		GameLayout.apply_camera(state_sys.camera)
	end
end

function SceneBootstrap.spawn_world_pickup(world, opts)
	assert:world(world)
	assert:type(opts, T_TAB)
	assert(Enums.item_id[opts.item_id], opts.item_id)
	if Items.has(opts.item_id) or Save.data.shed_generator.on then
		return nil
	end
	local img = Resources.data.images[opts.image_id]
	assert(img, "pickup image missing: " .. tostring(opts.image_id))
	local w, h = img:getDimensions()
	local e = Concord.entity(world)
		:give("id", opts.id or opts.item_id)
		:give("key", opts.key or opts.item_id)
		:give("sprite", opts.image_id)
		:give("pos", opts.x, opts.y)
		:give("z_index", opts.z or 6, false)
		:give("color", Palette.colors.white)
		:give("collider", w, h, Enums.bump_filter.cross)
		:give("bump")
		:give("interactive")
		:give("is_door_ev", opts.event)
	return e
end

function SceneBootstrap.define_interior_state(sys_class, state_id, hooks)
	assert:type(sys_class, T_TAB)
	assert:type(state_id, T_STR)
	assert:type_or_nil(hooks, T_TAB)
	hooks = hooks or {}

	function sys_class:init(world)
		assert:world(world)
		self.world = world
		self._state_id = state_id
	end

	if not sys_class.state_setup then
		function sys_class:state_setup()
			SceneBootstrap.setup_interior_camera(self, state_id)
			if hooks.on_setup then
				hooks.on_setup(self)
			end
		end
	end

	if not sys_class.state_init then
		function sys_class:state_init()
			local on_player
			if hooks.on_player then
				on_player = function(e_player)
					hooks.on_player(self, e_player)
				end
			end
			SceneBootstrap.interior_state_init(self, state_id, on_player)
			if hooks.after_init then
				hooks.after_init(self)
			end
		end
	end

	if not sys_class.state_update then
		function sys_class:state_update(dt)
			SceneBootstrap.interior_state_update(self, dt)
		end
	end

	if not sys_class.state_draw then
		function sys_class:state_draw()
			SceneBootstrap.interior_state_draw(self)
		end
	end

	if not sys_class.ev_draw_ex then
		function sys_class:ev_draw_ex()
			SceneBootstrap.interior_draw_ex(self)
		end
	end

	if not sys_class.editor_viewport_changed then
		function sys_class:editor_viewport_changed()
			local doc = Data.RoomRegistry.get_by_state(state_id)
			if not doc then
				return
			end
			local rw, h, mult = SceneBootstrap.bg_dimensions(doc)
			SceneBootstrap.on_editor_viewport_changed(self, rw / mult, h)
		end
	end
end

return SceneBootstrap