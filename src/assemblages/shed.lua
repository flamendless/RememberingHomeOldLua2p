local Shed = {
	lights = {},
}

function Shed.run_poster(world)
	assert:world(world)
	if world:getEntityByKey("tutorial_run_poster") then
		return
	end
	Concord.entity(world)
		:give("key", "tutorial_run_poster")
		:give("id", "tutorial_run_poster")
		:give("sprite", "run_poster", "images")
		:give("pos", 156, 42)
		:give("z_index", 5, false)
end

local pl = Data.Rooms.get_lights(Enums.game_state.Shed).pl
for i, pos in ipairs(pl.pos) do
	Shed.lights["pl" .. i] = function(e)
		local y = Data.Rooms.get_light_y(Enums.game_state.Shed, "pl", i)
		e:assemble(Assemblages.Light.point, pos.x, y, pl.lz, pl.ls, Palette.get_diffuse("shed_bulb_light"))
			:give("id", "pl" .. i)
			:give("light_group", Enums.light_group.side_pl)
			:give("light_switch_id", "room")
			:give("light_ramp")
			:give("light_fading", pl.fade, -1)
			:give("light_disabled")
			:give("light_rings")
	end
end

return Shed