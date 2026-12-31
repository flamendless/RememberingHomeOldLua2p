local Shed = Concord.system()

local SHED_ANT_TRAIL_COUNT = 2
local SHED_ANT_TRAIL_LANE_INSET = 0.2

local function floor_to_ceiling_ant_path(room_w, room_h, floor_x)
	local room_id = Enums.game_state.Shed
	local floor_y = Data.Rooms.ground_top_y(room_id, room_h) - love.math.random(2, 6)
	local ceiling_y = Data.Rooms.get_ceiling_bottom_y(room_id)
		+ love.math.random(4, 12)
	local floor_min_x = 32
	local floor_max_x = room_w - 32
	local end_x = mathx.clamp(floor_x + love.math.random(-8, 8), floor_min_x, floor_max_x)
	return vec2(floor_x, floor_y), vec2(end_x, ceiling_y)
end

local function shed_ant_trail_floor_xs(room_w)
	local floor_min_x = 32
	local floor_max_x = room_w - 32
	local span = floor_max_x - floor_min_x
	local lane_w = span / SHED_ANT_TRAIL_COUNT
	local xs = {}
	for i = 1, SHED_ANT_TRAIL_COUNT do
		local lane_lo = floor_min_x + (i - 1) * lane_w + lane_w * SHED_ANT_TRAIL_LANE_INSET
		local lane_hi = floor_min_x + i * lane_w - lane_w * SHED_ANT_TRAIL_LANE_INSET
		xs[i] = love.math.random(math.floor(lane_lo), math.ceil(lane_hi))
	end
	return xs
end

local function spawn_shed_bugs(world)
	local room_size = world:getResource("room_size")
	assert(room_size and room_size.width and room_size.height, "room_size missing for shed bugs")

	local rw, rh = room_size.width, room_size.height
	local trail_xs = shed_ant_trail_floor_xs(rw)

	for i = 1, SHED_ANT_TRAIL_COUNT do
		local start_p, end_p = floor_to_ceiling_ant_path(rw, rh, trail_xs[i])
		world:emit("generate_ants", 72, start_p, end_p, true, 10, {
			ant_id_prefix = "shed_trail" .. i .. "_",
			path_segment_count = 20,
			path_sway = 3,
			uniform_path_speed = true,
		})
	end
	world:emit("generate_flies_for_room_lights", Enums.game_state.Shed, {
		max_speed = 80,
		max_speed_var = 15,
		sharp_impulse = 120,
		initial_vel = 3.5,
		pull_radius_min = 1,
		pull_radius_max = 2,
	})
	world:__flush()
	world:emit("move_ants")
end

function Shed:sound_preset(key)
	assert:type(key, T_STR)
	local sounds = self.room_sounds
	if sounds and sounds[key] then
		return sounds[key]
	end
	return key
end

function Shed:start_generator_running_sound()
	assert:entity(self.e_generator)
	assert(Save.data.shed_generator.on, "generator must be on")
	Sfx.emit_play(self.world, self:sound_preset("generator_running"), {
		entity = self.e_generator,
	})
end

SceneBootstrap.define_interior_state(Shed, Enums.game_state.Shed, {
	on_setup = function(self)
		local doc = Data.RoomRegistry.get_by_state(Enums.game_state.Shed)
		self.room_sounds = doc.sounds

		Assemblages.Shed.run_poster(self.world)

		for _, v in pairs(Assemblages.Shed.lights) do
			local e_light = Concord.entity(self.world):assemble(v)
			if Save.data.shed_generator.on and e_light:has("light_disabled") then
				e_light:remove("light_disabled")
			end
		end
		self.e_generator = self.world:getEntityByKey("generator")
	end,
	on_player = function(self, e_player)
		self.e_player = e_player
		if Save.data.shed_generator.on then
			self:start_generator_running_sound()
		end

		local bag = Session.take("tutorial")
		local tutorial = self.world:getSystem(ECS.get_system_class("tutorial"))
		if bag then
			tutorial:import_session(bag)
			if bag.phase == "shed"
				and not Save.data.shed_generator.inspected
				and not Save.data.shed_generator.on then
				tutorial:begin_shed_open_lighter(e_player)
			end
		elseif DEV and Settings.current.tutorial
			and not Save.data.shed_generator.inspected
			and not Save.data.shed_generator.on then
			tutorial:begin_shed_open_lighter(e_player)
		end

		if Items.has(Enums.item_id.lighter1) then
			self.world:emit("toggle_component", e_player, Enums.player_cap.can_lighter, true)
		end

		spawn_shed_bugs(self.world)
	end,
})

function Shed:power_on_shed_lights()
	self.world:emit("set_visibility", false)
	self.world:emit("set_ambiance", Palette.get_diffuse("ambiance_shed"))
	local ls = self.world:getSystem(ECS.get_system_class("light_switch"))
	if ls and ls.pool_lights then
		for _, e in ipairs(ls.pool_lights) do
			self.world:emit("set_light_enabled", e, true)
		end
	end
end

function Shed:play_generator_start_sound()
	assert:entity(self.e_generator)
	Sfx.emit_play(self.world, self:sound_preset("generator_start"), {
		entity = self.e_generator,
	})
end

function Shed:ev_generator_start_fail(e_player, _e_gen)
	assert:entity(e_player)
	self:play_generator_start_sound()
end

function Shed:ev_generator_start_success(e_player, _e_gen)
	assert:entity(e_player)
	if Save.data.shed_generator.on then
		return
	end
	if not Items.has(Enums.item_id.diesel_jug) or not Items.has(Enums.item_id.hand_crank) then
		return
	end

	Items.remove(Enums.item_id.diesel_jug)
	Items.remove(Enums.item_id.hand_crank)
	Save.set_shed_generator("inspected", true, false)
	Save.set_shed_generator("on", true, true)
	self:play_generator_start_sound()
	self.world:emit("prepare_screen_shake")
	self.world:emit("screen_shake", 0.45, 3)
	self:power_on_shed_lights()
	self.world:emit("on_shed_generator_started")
	self:start_generator_running_sound()
end

function Shed:ev_interact_shed_generator(e_player, e_gen)
	assert:entity(e_player)
	assert:entity(e_gen)
	assert(e_gen == self.e_generator, "expected shed generator entity")

	if Save.data.shed_generator.on then
		self.world:emit("start_dialogue", e_player, self.e_generator, "generator_running")
		return
	end

	local has_diesel = Items.has(Enums.item_id.diesel_jug)
	local has_crank = Items.has(Enums.item_id.hand_crank)

	if not Save.data.shed_generator.inspected then
		Save.set_shed_generator("inspected", true, true)
		self.world:emit("on_shed_generator_inspected")
		self.world:emit("start_dialogue", e_player, self.e_generator, "generator_inspect")
		return
	end

	if has_diesel and has_crank then
		self.world:emit("start_dialogue", e_player, self.e_generator, "generator_has_both")
	elseif has_diesel then
		self.world:emit("start_dialogue", e_player, self.e_generator, "generator_has_diesel")
	elseif has_crank then
		self.world:emit("start_dialogue", e_player, self.e_generator, "generator_has_crank")
	else
		self.world:emit("start_dialogue", e_player, self.e_generator, "generator_missing_parts")
	end
end

return Shed