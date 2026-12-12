local Outside = Concord.system({
	pool_splashes = { "splashes" },
	pool_bump = { "bump" },
	pool_car_lights = { "car_lights" },
})

function Outside:init(world)
	assert:world(world)
	self.id = "outside"
	self.world = world
	self.is_raining = false
	self.rain_state = { current = 128 }
	self.overlay = { 0, 0, 0, 1 }
	self.main_car_light = nil
end

function Outside:state_setup()
	local bg_house = Data.BgAssets.get_image("bg_house", Data.BgAssets.get_use_gen(self.world))
	local w, h = bg_house:getDimensions()
	local gw, gh = GameLayout.get_game_size()

	self.canvas = Canvas.create_game_framebuffer()
	self.scale = GameLayout.fit_scale(w, h)

	self.camera = GameLayout.make_camera(0, 0, w, h)
	Concord.entity(self.world):assemble(Assemblages.Common.camera, self.camera, self.scale, w, h)

	self.world:setResource("room_size", { width = w, height = h })
	self.world:emit("setup_for_scene", w, h, { scene_id = self.id })
	Concord.entity(self.world):assemble(Assemblages.Common.bg, "bg_sky", gw, gh)

	local _, _, cw, _ = self.camera:getVisible()
	self.ps1 = ParticleSystems.RainOutside(Resources.data.images.rain_drop, 128, cw)
	self.ps2 = ParticleSystems.RainOutside(Resources.data.images.rain_drop2, 128, cw)

	local bg_house_w, bg_house_h = bg_house:getDimensions()
	local div = 4
	local qw = bg_house_w / div
	local qh = bg_house_h

	for i = 1, div do
		local x = bg_house_w * ((i - 1) % div) / div
		local y = bg_house_h * math.floor((i - 1) / div) / div
		local quad = love.graphics.newQuad(x, y, qw, qh, bg_house_w, bg_house_h)
		Concord.entity(self.world):assemble(Assemblages.Outside.bg_house, x, y, quad)
	end

	self.world:emit("load_exterior_from_doc", Enums.game_state.Outside)
	self.world:emit("parse_room_entities", Enums.game_state.Outside)

	Assemblages.Outside.tutorial_walk_sign(self.world)

	Concord.entity(self.world):assemble(Assemblages.Outside.splashes)
	-- self.world:emit("generate_fireflies")

	local outside_doc = Data.RoomRegistry.get_by_state(Enums.game_state.Outside)
	self.world:emit("setup_post_process", SceneBootstrap.build_post_process(outside_doc.scene_config.post_process))

	self.main_car_light = self.world:getResource("main_car_light")

	--setup end of headlights
	local bx, by = 585, 323
	local color = Palette.get_diffuse("car_headlight_sl")
	local ix, iy = 10, 1
	for i = 1, 4 do
		local r, s
		if i == 2 or i == 3 then
			r, s = 4, 48
		else
			r, s = 2, 64
		end
		local d = i - 1

		Concord.entity(self.world)
			:assemble(
				Assemblages.Light.point,
				bx + ix * d,
				by - iy * d,
				r, s,
				color
			)
			:give("id", "pl_headlight_end" .. i)
			:give("car_lights")
	end
	self.world:emit("set_ambiance", Palette.get_diffuse("ambiance_outside"))
	self.world:emit("set_draw", "ev_draw_ex")
end

function Outside:state_init()
	-- if DEV then
	-- 	Fade.set_alpha(0)
	-- end

	if self.prev_id == Enums.game_state.StorageRoom then
		self.world:emit("spawn_player", function(e_player)
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_move, true)
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_interact, true)
			self.world:emit("camera_follow", e_player, 0.25)
			self.camera:setScale(3)
			local player_pos = e_player:get("pos")
			self.camera:setPosition(player_pos.x, player_pos.y)
			self.camera:setScale(3)
			self.e_player = e_player
		end)
		Fade.set_alpha(0)
		self:open_backdoor()
		return
	end

	if self.prev_id == Enums.game_state.Shed then
		local resume_bag = Session.peek("tutorial")
		if resume_bag and resume_bag.phase == "outside_resume" then
			self.world:emit("spawn_player", function(e_player)
				self.world:emit("toggle_component", e_player, Enums.player_cap.can_move, true)
				self.world:emit("toggle_component", e_player, Enums.player_cap.can_interact, true)
				self.world:emit("camera_follow", e_player, 0.25)
				self.camera:setScale(3)
				local player_pos = e_player:get("pos")
				self.camera:setPosition(player_pos.x, player_pos.y)
				self.e_player = e_player

				local bag = Session.take("tutorial")
				local tutorial = self.world:getSystem(ECS.get_system_class("tutorial"))
				tutorial:import_session(bag)
				tutorial:resume_outside_after_shed(e_player)
			end)
			Fade.set_alpha(0)
			return
		end

		self.world:emit("spawn_player", function(e_player)
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_move, true)
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_interact, true)
			self.world:emit("camera_follow", e_player, 0.25)
			self.camera:setScale(3)
			local player_pos = e_player:get("pos")
			self.camera:setPosition(player_pos.x, player_pos.y)
			self.e_player = e_player
		end)
		Fade.set_alpha(0)
		return
	end

	if Save.data.outside_intro_done or not Settings.current.tutorial then
		self:open_backdoor()
		self:open_shed_door()
	end

	--TEST
	-- if DEV then
	-- 	self.world:emit("spawn_player", function(e_player)
	-- 		e_player:give("color_fade_in", 0.25)
	-- 		self.world:emit("toggle_component", e_player, "can_move", true)
	-- 		self.world:emit("toggle_component", e_player, "can_interact", true)
	-- 		self.world:emit("toggle_component", e_player, "can_run", true)
	-- 		self.world:emit("camera_follow", e_player, 0.25)
	-- 		self.camera:setScale(3)
	-- 		self.camera:setPosition(e_player.pos.x, e_player.pos.y)
	-- 		self.e_player = e_player
	-- 	end)
	-- end

	self.timeline = TLE.Do(function()
		-- INFO: Only do if in tutorial
		if not Settings.current.tutorial then
			self.world:emit("tle_log", "not in tutorial. skipping intro animations")
			return
		end

		-- if DEV then
		-- 	self.timeline:Pause()
		-- end

		Fade.set_alpha(0)
		self.is_raining = true
		self.overlay_flag = true
		self.ps1.system:setEmissionRate(self.rain_state.current)
		self.ps2.system:setEmissionRate(self.rain_state.current)

		self.world:emit("tle_log", "begin timeline")
		self.world:emit("set_camera_transform", self.camera, { x = 0, y = 0, scale = 6 })

		self.world:emit("tle_log", "start fade in")
		Flux.to(self.overlay, 4, { [4] = 0 }):oncomplete(function()
			self.overlay_flag = false
			self.world:emit("tle_log", "end fade in")
		end)

		self.world:emit("tle_log", "start camera pan and zoom")
		local dt_cam = {}
		dt_cam.x, dt_cam.y = self.camera:getPosition()
		dt_cam.scale = self.camera:getScale()
		Flux.to(dt_cam, 6, { x = 532, y = 235, scale = 5 })
			:delay(2)
			:onupdate(function()
				self.world:emit("set_camera_transform", self.camera, {
					x = dt_cam.x,
					y = dt_cam.y,
					scale = dt_cam.scale,
				})
			end)
			:oncomplete(function()
				self.timeline:Unpause()
			end)
		self.timeline:Pause()

		Flux.to(dt_cam, 10, { x = 720, y = 263, scale = 3 })
			:onupdate(function()
				self.camera:setPosition(dt_cam.x, dt_cam.y)
				self.camera:setScale(dt_cam.scale)
			end)
			:oncomplete(function()
				self.timeline:Unpause()
			end)
		self.timeline:Pause()

		self.world:emit("tle_log", "begin rain fade")
		self:start_rain_fade()
		self.timeline:Pause()

		self.world:emit("tle_log", "car light flicker")
		self:start_car_headlight_flicker(nil, { end_on = true })
		self.timeline:Pause()

		-- self.world:emit("tle_log", "show player")
		-- local dur_camera_follow = 1.5
		local e_player
		self.world:emit("spawn_player", function(e)
			e_player = e
			e_player:give("color_fade_in", 0.25)
			e_player:give("hidden")
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_move, false)
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_interact, false)
		end)
		dt_cam.x, dt_cam.y = self.camera:getPosition()
		dt_cam.scale = self.camera:getScale()
		local player_pos = e_player:get("pos")
		Flux.to(dt_cam, 3, { x = player_pos.x, y = player_pos.y + 72, scale = 4 })
			:onupdate(function()
				self.world:emit("set_camera_transform", self.camera, {
					x = dt_cam.x,
					y = dt_cam.y,
					scale = dt_cam.scale,
				})
			end)
			:oncomplete(function()
				--INFO: this block is the start of "after all the animations and cutscenes"
				-- self.world:emit("camera_follow", e_player, dur_camera_follow)
				self.world:emit("start_tutorial_timeline")
				self.world:emit("tle_log", "outside intro complete")
			end)
		self.timeline:Pause()
	end)
end

function Outside:state_update(dt)
	assert:type(dt, T_NUM)
	self.world:emit("preupdate", dt)

	if DEV and Inputs.pressed(Enums.input.play) then
		self.timeline:Unpause()
	elseif Inputs.pressed(Enums.input.inventory) then
		if not Items.has(Enums.item_id.flashlight) then
			Items.add(Enums.item_id.flashlight)
		end
	end

	self.world:emit("update", dt)

	if self.is_raining then
		self.ps1:update(dt)
		self.ps2:update(dt)
	end
end

function Outside:state_draw()
	self.world:emit("begin_deferred_lighting", self.camera, self.canvas)
	self.world:emit("draw_billboard_glow", self.camera)
	if self.is_raining then
		local l, t, _, _ = self.camera:getVisible()
		local s = self.camera:getScale()
		love.graphics.push()
		love.graphics.translate(l, t)
		love.graphics.scale(s)
		self.ps1:draw(0, -16)
		self.ps2:draw(0, -16)
		love.graphics.pop()
	end
	self.world:emit("end_deferred_lighting")
	GameLayout.apply_camera(self.camera)
	love.graphics.setCanvas(self.canvas.canvas)
	self.world:emit("draw_outside_tutorial_overlays", self.camera)
	love.graphics.setCanvas()
	self.world:emit("apply_post_process", self.canvas)

	GameLayout.begin_screen_ui()
	self.world:emit("draw_ui")
	GameLayout.end_screen_ui()

	if self.overlay_flag then
		GameLayout.apply_camera_screen(self.camera)
		self.camera:attach()
		local l, t, w, h = self.camera:getVisible()
		love.graphics.setColor(self.overlay)
		love.graphics.rectangle(Enums.mode.fill, l, t, w, h)
		self.camera:detach()
	end
	GameLayout.begin_screen_ui()
	Fade.draw()
	GameLayout.end_screen_ui()
end

function Outside:ev_draw_ex()
	self.world:emit("draw_bg")
	self.world:emit("draw")
end

function Outside:editor_viewport_changed()
	local bg_house = Data.BgAssets.get_image("bg_house", Data.BgAssets.get_use_gen(self.world))
	local w, h = bg_house:getDimensions()
	SceneBootstrap.on_editor_viewport_changed(self, w, h)
end

function Outside:start_rain_fade()
	local dur_fade_rain = 4
	for _, e in ipairs(self.pool_splashes) do
		e:give("color_fade_out", dur_fade_rain)
	end

	Flux.to(self.rain_state, dur_fade_rain, { current = 0 })
		:onupdate(function()
			self.ps1.system:setEmissionRate(self.rain_state.current)
			self.ps2.system:setEmissionRate(self.rain_state.current)
		end)
		:oncomplete(function()
			for _, e in ipairs(self.pool_splashes) do
				e:destroy()
			end
			self.is_raining = false
			self.ps1.system:stop()
			self.ps2.system:stop()
			self.world:emit("tle_log", "splashes stopped")

			-- TODO: fix this
			Log.debug("TODO: fix this")
			-- self.world:emit("tle_log", "fireflies start")
			-- self.world:emit("show_fireflies", 5)
			-- self.world:emit("move_fireflies")
			self.timeline:Unpause()

			self.world:emit("cleanup_rain")
			self.world:emit("tle_log", "end rain fade")
		end)
end

local function restore_car_light_diffuses(world, pool)
	for _, e in ipairs(pool) do
		local diff = e:get("diffuse")
		diff.value[1] = diff.orig_value[1]
		diff.value[2] = diff.orig_value[2]
		diff.value[3] = diff.orig_value[3]
		world:emit("update_light_diffuse", e)
	end
end

function Outside:start_car_headlight_flicker(on_after, opts)
	assert:type_or_nil(on_after, T_FUN)
	opts = opts or {}
	self.car_flicker_on_after = on_after
	self.car_flicker_end_on = opts.end_on == true
	assert(self.main_car_light, "main_car_light missing")
	self.main_car_light
		:give("d_light_flicker", 2.5, 0.75, 0.25)
		:give("on_d_light_flicker_during", "flicker_sync", 0, self.main_car_light, self.pool_car_lights)
		:give("on_d_light_flicker_after", "on_car_light_flicker_after")
		:give("d_light_flicker_remove_after")
end

function Outside:on_car_light_flicker_after()
	if self.car_flicker_end_on then
		restore_car_light_diffuses(self.world, self.pool_car_lights)
		self.car_flicker_end_on = false
	else
		for _, e in ipairs(self.pool_car_lights) do
			local diff = e:get("diffuse")
			diff.value[1] = 0
			diff.value[2] = 0
			diff.value[3] = 0
			self.world:emit("update_light_diffuse", e)
		end
	end

	local on_after = self.car_flicker_on_after
	self.car_flicker_on_after = nil
	if on_after then
		on_after()
	elseif self.timeline then
		self.timeline:Unpause()
	end
end

function Outside:ev_car_lights_off()
	for _, e in ipairs(self.pool_car_lights) do
		e:give("light_disabled")
	end
end

function Outside:get_flashlight(e, dialogues_t)
	assert((e.__isEntity and e:has("dialogue_meta")), e)
	assert:type(dialogues_t, T_TAB)
	local has_flashlight = Items.has(Enums.item_id.flashlight)
	if not has_flashlight then
		Items.add(Enums.item_id.flashlight)
		self.world:emit("wait_dialogue", true)
		GameStates.after(2, function()
			self.world:emit("wait_dialogue", false)
			local t = tablex.copy(dialogues_t.get_flashlight)
			self.world:emit("spawn_dialogue_ex", t)
		end)
	else
		local t = tablex.copy(dialogues_t.has_flashlight_already)
		self.world:emit("spawn_dialogue_ex", t)
	end
end

function Outside:toggle_car_power(ent)
	self.world:emit("play_sound_on_entity", ent, Enums.sfx.car_power)
	self.world:emit("wait_dialogue", true)
	self.world:emit("remove_choices")
	local mcl = self.main_car_light:has("light_disabled")
	for _, e in ipairs(self.pool_car_lights) do
		e:remove("light_disabled")
	end
	self.main_car_light
		:give("d_light_flicker", 2, 0.75, 0.25)
		:give("on_d_light_flicker_during", "flicker_sync", 0, self.main_car_light, self.pool_car_lights)
		:give("on_d_light_flicker_after", "toggle_car_power_after", 0, ent, mcl)
		:give("d_light_flicker_remove_after")
end

function Outside:toggle_car_power_after(ent, flag)
	assert:type(flag, T_STR)
	for _, e in ipairs(self.pool_car_lights) do
		if flag then
			e:remove("light_disabled")
		else
			e:give("light_disabled")
		end
	end
	self.world:emit("wait_dialogue", false)
	self.world:emit("on_dialogue_reached_end")
end

function Outside:open_backdoor()
	local e = self.world:getEntityByKey("backdoor")
	if e and e:has("is_door_ev") then
		e:remove("is_door_ev"):give("is_door")
	end
end

function Outside:open_shed_door()
	local e = self.world:getEntityByKey("shed")
	if not e then
		return
	end
	if e:has("is_door_ev") then
		e:remove("is_door_ev")
	end
	if not e:has("is_door") then
		e:give("is_door")
	end
end

function Outside:make_car_interactive()
	for _, e in ipairs(self.pool_bump) do
		if e:get("id").value == "car" then
			e:give("interactive")
			break
		end
	end
end

function Outside:ev_interact_frontdoor(e_player, e_door)
	assert:entity(e_player)
	assert(e_player:has("player"), e_player)
	assert:entity(e_door)
	local door_id = e_door.id.value
	assert(door_id == "frontdoor", door_id)

	self.world:emit("anim_open_locked_door", e_player)
	self.world:emit("start_dialogue_simple", Enums.dialogue_knot.locked_door)
end

function Outside:ev_interact_backdoor(e_player, e_door)
	assert:entity(e_player)
	assert(e_player:has("player"), e_player)
	assert:entity(e_door)
	local door_id = e_door.id.value
	assert(door_id == "backdoor", door_id)

	self.world:emit("anim_open_locked_door", e_player)
	self.world:emit("start_dialogue_simple", Enums.dialogue_knot.locked_door)
end

function Outside:cleanup()
	if self.timeline then
		self.timeline:Die()
	end
end

return Outside
