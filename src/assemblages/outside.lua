local Outside = {
	colliders = {},
	lights = {},
	glows = {},
}

local Z_INDEX = {
	bg_house = 0,
	firefly = 2,
	--player = 3,
	splashes = 4,
}

local GROUND_H = 48
local bounds_w, bounds_h = 52, 72
local BOUNDS_L_W = 28

local TUTORIAL_TRIGGER_BAND_H = 72
local TUTORIAL_TRIGGER_W = 24
local TUTORIAL_TRIGGER_HOUSE_X = 286
local TUTORIAL_TRIGGER_CAR_X = 808

local function tutorial_trigger_y(room_h)
	return room_h - GROUND_H - TUTORIAL_TRIGGER_BAND_H
end

local function spawn_tutorial_trigger(world, key, x, y, w, h, signal, dir)
	if world:getEntityByKey(key) then
		return
	end
	Concord.entity(world)
		:give("key", key)
		:give("id", key)
		:give("pos", x, y)
		:give("size", w, h)
		:give("trigger", dir)
		:give("on_trigger", signal)
end

local TUTORIAL_SIGN_CAR_X = 781
local TUTORIAL_SIGN_Z = 4
local TUTORIAL_SIGN_TEXT_SCALE = 0.22

function Outside.tutorial_triggers(world)
	assert:world(world)
	local room = world:getResource("room_size")
	assert(room, "room_size")
	local ty = tutorial_trigger_y(room.height)
	local th = TUTORIAL_TRIGGER_BAND_H
	local tw = TUTORIAL_TRIGGER_W

	spawn_tutorial_trigger(
		world,
		"trigger_house_window",
		TUTORIAL_TRIGGER_HOUSE_X,
		ty,
		tw,
		th,
		"ev_tutorial_house_window",
		-1
	)
	spawn_tutorial_trigger(
		world,
		"trigger_reach_shed",
		0,
		ty,
		tw,
		th,
		"ev_tutorial_reach_shed",
		-1
	)
	spawn_tutorial_trigger(
		world,
		"trigger_car_return",
		TUTORIAL_TRIGGER_CAR_X,
		ty,
		tw,
		th,
		"ev_tutorial_car_return",
		1
	)
end

function Outside.tutorial_walk_sign(world)
	assert:world(world)
	local bx = TUTORIAL_SIGN_CAR_X - 104
	local by = 256
	local sign = Resources.data.images.sign
	local sw, sh = sign:getDimensions()

	local sign_e = world:getEntityByKey("tutorial_walk_sign")
	if not sign_e then
		sign_e = Concord.entity(world)
			:give("key", "tutorial_walk_sign")
			:give("id", "tutorial_walk_sign")
			:give("sprite", "sign", "images")
			:give("pos", bx, by)
			:give("bounding_box", bx, by, sw, sh)
			:give("z_index", TUTORIAL_SIGN_Z, false)
	end

	if not world:getEntityByKey("tutorial_walk_sign_text") then
		Concord.entity(world)
			:give("key", "tutorial_walk_sign_text")
			:give("id", "tutorial_walk_sign_text")
			:give("static_text", " ")
			:give("font", "dialogue")
			:give("anchor", sign_e, Enums.anchor.left, Enums.anchor.top)
			:give("pos", bx, by)
			:give("transform", 0, TUTORIAL_SIGN_TEXT_SCALE, TUTORIAL_SIGN_TEXT_SCALE, 0, 0)
			:give("color", { 0.95, 0.94, 0.98, 1 })
			:give("z_index", TUTORIAL_SIGN_Z + 1, false)
			:give("hidden")
	end
end

function Outside.bg_house(e, x, y, quad)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	local use_gen = Data.BgAssets.get_use_gen(e.world)
	local resource_id = Data.BgAssets.get_resource_id("bg_house", use_gen)
	e:give("id", "bg_house")
		:give("room_bg", "bg_house")
		:give("sprite", resource_id, "images")
		:give("pos", x, y)
		:give("quad", quad)
		:give("z_index", Z_INDEX.bg_house, false)
end

function Outside.splashes(e)
	assert:entity(e)
	local splashes = Resources.data.images.splashes
	local resource_id = "splashes"
	local is_compatible = Info.is_texturesize_compatible(splashes:getWidth())
	if not is_compatible then
		resource_id = "splashes_low"
		Log.warn("Texture size for splashes use 'low' version")
	end
	e:give("id", "splashes")
		:give("splashes")
		:give("pos", 52, 4)
		:give("z_index", Z_INDEX.splashes)
		:give("color", { 1, 1, 1, 1 })
		:give("animation", Animation.new_single(Animation.get("outside_" .. resource_id), false))

	if not is_compatible then
		e:give("transform", 0, 4, 4)
	end
end

function Outside.firefly(e, x, y, size)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	e:give("id", "firefly")
		:give("firefly")
		:give("pos", x, y, 2)
		:give("point_light", size)
		:give("diffuse", { 0, 0, 0 })
end

function Outside.colliders.ground(e, w, h)
	assert:entity(e)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	e:give("id", "col_ground"):give("pos", 0, h - GROUND_H):give("collider", w, GROUND_H):give("bump"):give("ground")
end

function Outside.colliders.left_bound(e, w, h)
	assert:entity(e)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	e:give("id", "col_left_bound")
		:give("pos", 0, h - GROUND_H - bounds_h)
		:give("collider", BOUNDS_L_W, bounds_h)
		:give("bump")
		:give("wall")
end

function Outside.colliders.right_bound(e, w, h)
	assert:entity(e)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	e:give("id", "col_right_bound")
		:give("pos", w - bounds_w, h - GROUND_H - bounds_h)
		:give("collider", bounds_w, bounds_h)
		:give("bump")
		:give("wall")
end

function Outside.lights.pl_car_headlight(e, id)
	assert:entity(e)
	assert:type(id, T_STR)
	e:assemble(Assemblages.Light.point, 785, 296, 4, 24, Palette.get_diffuse("car_headlight_pl"))
		:give("id", id)
		:give("car_lights")
		:give("light_rings")
end

function Outside.lights.sl_car_headlight(e, id)
	assert:entity(e)
	assert:type(id, T_STR)
	e:assemble(Assemblages.Light.spot, 803, 290, 6, { -1, 0.25, 0, 0.95 }, 256, Palette.get_diffuse("car_headlight_sl"))
		:give("id", id)
		:give("car_lights")
		:give("light_rings")
end

local function maybe_disable_door_light(e)
	if not Save.data.shed_generator.on then
		e:give("light_disabled")
	end
end

function Outside.lights.pl_backdoor(e, id)
	assert:entity(e)
	assert:type(id, T_STR)
	e:assemble(Assemblages.Light.point, 498, 292, 62, 72, Palette.get_diffuse("door_pl"))
		:give("id", id)
		:give("key", id)
		-- :give("light_rings")
	maybe_disable_door_light(e)
end

function Outside.lights.sl_backdoor(e, id)
	assert:entity(e)
	assert:type(id, T_STR)
	e:assemble(
		Assemblages.Light.spot,
		498,
		241,
		4,
		{ 0, 1, -0.8, 0.77 },
		64,
		Palette.get_diffuse("door_sl")
	)
		:give("id", id)
		:give("key", id)
		-- :give("light_rings")
	maybe_disable_door_light(e)
end

function Outside.lights.pl_frontdoor(e, id)
	assert:entity(e)
	assert:type(id, T_STR)
	e:assemble(
		Assemblages.Light.point,
		368,
		259,
		62,
		72,
		Palette.get_diffuse("door_pl_front")
	)
		:give("id", id)
		:give("key", id)
		-- :give("light_rings")
	maybe_disable_door_light(e)
end

function Outside.lights.sl_frontdoor(e, id)
	assert:entity(e)
	assert:type(id, T_STR)
	e:assemble(
		Assemblages.Light.spot,
		368,
		218,
		4,
		{ 0, 1, -0.8, 0.77 },
		64,
		Palette.get_diffuse("door_sl_front")
	)
		:give("id", id)
		:give("key", id)
		-- :give("light_rings")
	maybe_disable_door_light(e)
end

Outside.glows.car = function(world)
	local z = 9
	local p = Data.Rooms.get_default_spawn(Enums.game_state.Outside)
	local grid_center_x = p[1]
	local grid_center_y = p[2] + 24

	local rows, cols = 1, 3
	local cellsize = 24
	local es = {}
	for _ = 1, rows * cols do
		table.insert(es, Concord.entity(world))
	end

	Assemblages.BillboardGlow.create_grid(
		es,
		grid_center_x,
		grid_center_y,
		z,
		rows,
		cols,
		cellsize,
		cellsize,
		1,
		Palette.get_diffuse("car_glow"),
		1
	)

	for i, e in ipairs(es) do
		e:give("id", "car_glow" .. i):give("glow_group", Enums.glow_group.car_glow)
	end

	-- local bw, bh = 2, 13
	-- local _ = Concord.entity(world)
	-- 	:give("id", "car_glow_blocker1")
	-- 	:give("pos", 774, 284, z)
	-- 	:give("rect", bw, bh)
	-- 	:give("glow_blocker")
	--
	-- local _ = Concord.entity(world)
	-- 	:give("id", "car_glow_blocker2")
	-- 	:give("pos", 794, 284, z)
	-- 	:give("rect", bw, bh)
	-- 	:give("glow_blocker")
	--
	-- local _ = Concord.entity(world)
	-- 	:give("id", "car_glow_blocker3")
	-- 	:give("pos", 813, 284, z)
	-- 	:give("rect", bw, bh)
	-- 	:give("glow_blocker")
end

return Outside
