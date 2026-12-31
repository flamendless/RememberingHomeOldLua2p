local GameStates = {
	type_id = "GameStates",
	is_ready = false,
	current_id = nil,
	world = nil,
	prev_id = nil,
	prev_world = nil,
	scene_token = 0,
}

function GameStates.after(delay, fn)
	assert:type(delay, T_NUM)
	assert:type(fn, T_FUN)
	local token = GameStates.scene_token
	return Timer.after(delay, function()
		if token ~= GameStates.scene_token then
			return
		end
		fn()
	end)
end

function GameStates.preload()
	local resources = {
		atlas = {},
		[Enums.resource_bucket.images] = {},
		[Enums.resource_bucket.image_data] = {},
		[Enums.resource_bucket.array_images] = {},
		[Enums.resource_bucket.fonts] = {},
		[Enums.resource_bucket.sources] = {},
	}
	local list = Resources.get_meta(GameStates.current_id)

	Cache.manage_resources(resources, list, Resources.data)

	Resources.clean()

	Log.info("Preloading:", GameStates.current_id)
	Preloader.start(list, resources, function()
		GameStates.start(resources)
	end)
end

function GameStates.start(resources)
	assert:type(resources, T_TAB)
	Resources.set_resources(resources)
	GameStates.is_ready = true
	GameStates.world = Concord.world()
	GameStates.world.current_id = GameStates.current_id
	ECS.load_systems(GameStates.current_id, GameStates.world, GameStates.prev_id)

	if DEV then
		local blacklisted = {
			apply_ambiance = true,
			apply_post_process = true,
			begin_deferred_lighting = true,
			check_mouse_hover = true,
			draw = true,
			end_deferred_lighting = true,
			ev_draw_ex = true,
			ev_pp_invoke = true,
			hover_effects = true,
			on_add_entity = true,
			on_remove_entity = true,
			parallax_move_x = true,
			preupdate = true,
			remove_outlines = true,
			set_ambiance = true,
			update = true,
			update_collider = true,
			update_particle_system = true,
			update_speed_data = true,
			update_light_pos = true,
			update_light_dir = true,
			update_light_diffuse = true,
			flicker_sync = true,
			set_camera_transform = true,
			lighter_update_pos = true,
			anim_loop_over_to = true,
			blow_wind = true,
			on_flame_blown_out = true,
			on_flame_health_empty = true,
			spawn_candle = true,
			draw_dust = true,
			draw_atmospheric_specs = true,
			set_light_enabled = true,
		}

		local function is_draw_emit(event)
			return stringx.starts_with(event, "draw")
				or stringx.starts_with(event, "debug_draw")
				or event == "begin_deferred_lighting"
				or event == "end_deferred_lighting"
				or event == "apply_post_process"
				or event == "apply_ambiance"
				or event == "state_draw"
				or event == "state_draw_ex"
		end

		GameStates.world.beforeEmit = function(world, event, ...)
			if HANG_WATCH and is_draw_emit(event) then
				hang_watch("emit " .. event)
			end
			if
				blacklisted[event]
				or stringx.starts_with(event, "debug_")
				or stringx.starts_with(event, "state_")
				or stringx.starts_with(event, "draw_")
			then
				return
			end
			Log.trace("Emitted", event, ...)
		end

		GameStates.world.afterEmit = function(world, event, ...)
			if HANG_WATCH and is_draw_emit(event) then
				hang_watch("emit " .. event .. " ok")
			end
		end
	end

	GameStates.world:emit("state_setup")
	GameStates.world:emit("state_init")

	local sc = ECS.get_state_class(GameStates.current_id)

	DevTools.camera = GameStates.world:getSystem(sc).camera
end

function GameStates.switch(next_id)
	assert:type(next_id, T_STR)

	GameStates.is_ready = false
	if GameStates.world then
		GameStates.scene_token = GameStates.scene_token + 1
		Timer:clear()
		GameStates.prev_world = GameStates.world
		GameStates.prev_id = GameStates.current_id
		GameStates.exit()

		if DEV then
			DevTools.clear()
		end
	end

	Log.info("Switching to:", next_id)
	GameStates.current_id = next_id

	GameStates.preload()
end

function GameStates.switch_to_previous()
	GameStates.switch(GameStates.prev_id)
end

function GameStates.update(dt)
	assert:type(dt, T_NUM)
	if not GameStates.is_ready then return end
	JPROF.push("gs state update")
	if DEV and DevTools.cli.show then return end
	if HANG_WATCH then hang_watch("emit state_update") end
	GameStates.world:emit("state_update", dt)
	if HANG_WATCH then hang_watch("emit state_update ok") end
	JPROF.pop("gs state update")
end

function GameStates.draw()
	if not GameStates.is_ready then return end
	JPROF.push("gs state draw")
	if HANG_WATCH then hang_watch("emit state_draw") end
	GameStates.world:emit("state_draw")
	if HANG_WATCH then hang_watch("emit state_draw ok") end
	if DEV then
		if HANG_WATCH then hang_watch("emit state_draw_ex") end
		GameStates.world:emit("state_draw_ex")
		if HANG_WATCH then hang_watch("emit state_draw_ex ok") end
	end
	JPROF.pop("gs state draw")
end

function GameStates.keypressed(key)
	assert:type(key, T_STR)
	if not GameStates.is_ready then return end
	GameStates.world:emit("state_keypressed", key)
end

function GameStates.keyreleased(key)
	assert:type(key, T_STR)
	if not GameStates.is_ready then return end
	GameStates.world:emit("state_keyreleased", key)
end

function GameStates.mousepressed(mx, my, mb)
	if not GameStates.is_ready then return end
	if GameStates.current_id ~= Enums.game_state.Menu then return end
	GameStates.world:emit("state_mousepressed", mx, my, mb)
end

function GameStates.exit()
	GameStates.world:emit("cleanup")
	for _, e in ipairs(GameStates.world:getEntities()) do
		e:destroy()
	end
	GameStates.world:clear()
	GameStates.prev_world = nil
	if DEV then
		Fade.dev_reset()
	end
end

return GameStates
