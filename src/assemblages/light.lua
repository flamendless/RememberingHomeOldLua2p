local Light = {}

function Light.point(e, x, y, z, size, diffuse, dir)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(z, T_NUM)
	assert:type(size, T_NUM)
	assert:type(diffuse, T_TAB)
	assert:type_or_nil(dir, T_NUM)

	e:give("id", "point_light")
		:give("pos", x, y, z)
		:give("point_light", size)
		:give("diffuse", diffuse)

	if dir then
		e:give("light_dir", dir)
	else
		e:give("light_dir", { 0, 0, -1, -1 })
	end
end

function Light.spot(e, x, y, z, dir, size, diffuse)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(z, T_NUM)
	assert:type(dir, T_TAB)
	assert:type(size, T_NUM)
	assert:type(diffuse, T_TAB)

	e:give("id", "spot_light")
		:give("pos", x, y, z)
		:give("point_light", size)
		:give("diffuse", diffuse)
		:give("light_dir", dir)
end

function Light.fl_spot(e, e_player, sync_data)
	assert:entity(e)
	assert:entity(e_player)
	assert:type(sync_data, T_TAB)

	local p = 16
	e:assemble(Light.spot, 0, 0, 1, { 1, 0, 0, 0.85 }, 164, { p, p, p })
		:give("id", "flashlight_fl")
		:give("flashlight")
		:give("light_ramp")
		:give("anim_sync_with", e_player)
		:give("anim_sync_data", "fl_spawn_offset", { "x", "y", "dy" }, sync_data)
end

function Light.fl_start(e) --near the player
	local p = 1
	e:assemble(Light.point, 0, 0, 7, 32, { p, p, p })
		:give("id", "flashlight_start_pl")
		:give("flashlight_light")
end

function Light.fl_end(e) --away from the player
	local p = 1.3
	e:assemble(Light.point, 0, 0, 7, 64, { p, p, p })
		:give("id", "flashlight_end_pl")
		:give("flashlight_light")
		:give("light_ramp")
end

function Light.flame_stack(e, x, y, z, power, diffuse_key, max_health, consumption_rate, id)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(z, T_NUM)
	assert:type(power, T_NUM)
	assert:type(diffuse_key, T_STR)
	assert:type(max_health, T_NUM)
	assert:type(consumption_rate, T_NUM)
	assert:type(id, T_STR)

	e:assemble(Light.point, x, y, z, power, Palette.get_diffuse(diffuse_key))
		:give("id", id)
		:give("flame")
		:give("flame_health", max_health, consumption_rate)
		:give("flame_fuel_drain")
		:give("flame_flicker")
		:give("flame_windable")
		:give("flame_anchor", x, y, 1)
		:give("light_disabled")
		:give("light_ramp")

	return e
end

function Light.lighter_flame(e, power)
	assert:entity(e)
	assert:type(power, T_NUM)

	Light.flame_stack(e, 0, 0, 9, power, "lighter_flame", 100, 0.15, "lighter_flame_pl")
		:give("lighter_flame", power)
		:give("flame_fuel_tiers", {
			{
				id = Enums.lighter_fuel_tier.full,
				min_ratio = 0.75,
				color = Palette.colors.lighter_flame_full,
				strength_cap = 1.0,
			},
			{
				id = Enums.lighter_fuel_tier.medium,
				min_ratio = 0.50,
				color = Palette.colors.lighter_flame_medium,
				strength_cap = 0.90,
			},
			{
				id = Enums.lighter_fuel_tier.low,
				min_ratio = 0.25,
				color = Palette.colors.lighter_flame_low,
				strength_cap = 0.72,
			},
			{
				id = Enums.lighter_fuel_tier.critical,
				min_ratio = 0.00,
				color = Palette.colors.lighter_flame_critical,
				strength_cap = 0.28,
			},
		})
		:give("light_ramp")
end

function Light.lighter_floor_spill(e, power)
	assert:entity(e)
	assert:type(power, T_NUM)

	Light.point(e, 0, 0, 6, power, Palette.get_diffuse("lighter_flame"))
	e:give("id", "lighter_floor_spill_pl")
		:give("light_disabled")
end

function Light.player_ambient(e, power, diffuse_key)
	assert:entity(e)
	assert:type(power, T_NUM)
	assert:type(diffuse_key, T_STR)

	Light.point(e, 0, 0, 9, power, Palette.get_diffuse(diffuse_key))
	e:give("id", "player_ambient_pl")
		:give("player_ambient_light")
end

function Light.candle_flame(e, x, y, power)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	power = power or 14

	Light.flame_stack(e, x, y, 9, power, "candle_flame", 100, 0.08, "candle_flame_pl")
end

return Light
