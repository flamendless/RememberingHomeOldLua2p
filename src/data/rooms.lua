local Rooms = class({
	name = "Rooms",
})

local function registry()
	Data.RoomRegistry.ensure_ready()
	return Data.RoomRegistry
end

function Rooms.get_nodes()
	return registry().nodes
end

function Rooms.get_node(room_id)
	assert:type(room_id, T_STR)
	return registry().get_node(room_id)
end

function Rooms.get_bounds(room_id)
	local bounds = Rooms.get_node(room_id).bounds
	assert(bounds, room_id)
	return bounds
end

function Rooms.get_ceiling_bottom_y(room_id, zone_key)
	assert:type(room_id, T_STR)
	assert:type_or_nil(zone_key, T_STR)
	local bounds = Rooms.get_bounds(room_id)
	local ceiling = bounds.ceiling
	if zone_key and ceiling.zones and ceiling.zones[zone_key] then
		return ceiling.zones[zone_key].bottom_y
	end
	return ceiling.bottom_y
end

function Rooms.ground_top_y(room_id, room_h)
	assert:type(room_id, T_STR)
	local ground = Rooms.get_bounds(room_id).ground
	if ground.y then
		return ground.y
	end
	return room_h - ground.height
end

function Rooms.player_foot_y(room_id, room_h)
	assert:type(room_id, T_STR)
	return Rooms.ground_top_y(room_id, room_h) - Data.Colliders.player.h
end

function Rooms.wall_band_rect(room_id, room_w, room_h, side)
	assert:type(room_id, T_STR)
	assert:type(room_w, T_NUM)
	assert:type(room_h, T_NUM)
	assert:type(side, T_STR)
	assert(side == "left" or side == "right", side)
	local b = Rooms.get_bounds(room_id)
	local seg = b[side]
	assert(seg and seg.width, side)
	local sw = seg.width
	local sh = seg.height or room_h
	local sy = seg.height and (Rooms.ground_top_y(room_id, room_h) - sh) or 0
	local sx = (side == "left") and (seg.x or 0) or (room_w - sw)
	return sx, sy, sw, sh
end

function Rooms.left_width(room_id, opt)
	assert:type(room_id, T_STR)
	assert:type(opt, T_TAB)
	return Rooms.get_bounds(room_id).left.width * (opt and opt.sx or 1)
end

function Rooms.right_width(room_id, opt)
	assert:type(room_id, T_STR)
	assert:type(opt, T_TAB)
	return Rooms.get_bounds(room_id).right.width * (opt and opt.sx or 1)
end

function Rooms.ground_x(room_id, opt)
	assert:type(room_id, T_STR)
	assert:type(opt, T_TAB)
	local ground = Rooms.get_bounds(room_id).ground
	if ground.x ~= nil then
		return ground.x
	end
	return Rooms.left_width(room_id, opt)
end

function Rooms.ground_width(room_id, room_w, opt)
	assert:type(room_id, T_STR)
	assert:type(opt, T_TAB)
	local ground = Rooms.get_bounds(room_id).ground
	if ground.width then
		return ground.width * (opt and opt.sx or 1)
	end
	return room_w - Rooms.left_width(room_id, opt) - Rooms.right_width(room_id, opt)
end

function Rooms.emitter_rect(room_id, room_w, opts)
	assert:type(room_id, T_STR)
	assert:type(opts, T_TAB)
	local bounds = Rooms.get_bounds(room_id)
	local c = bounds.ceiling
	local h = opts and opts.h or c.emitter_h
	local margin = c.emitter_margin_x
	local w = opts and opts.w or (room_w and room_w - margin * 2)
	local x = opts and opts.x or margin
	return { x = x, y = c.bottom_y - h, w = w, h = h }
end

function Rooms.get_next(current_id, door_id)
	assert((type(current_id) == T_STR and type(door_id) == T_STR), current_id)
	local node = Rooms.get_node(current_id)
	assert(node, "No defined current_id " .. current_id .. " in Rooms data")
	assert(node.doors and node.doors[door_id], "No defined door_id " .. door_id .. " for current_id " .. current_id)
	return node.doors[door_id].to
end

function Rooms.get_spawn(current_id, prev_id)
	local spawn_index = registry().get_spawn_index()
	local t = assert(spawn_index[current_id], "No spawn data for current_id " .. tostring(current_id))
	local d = t[prev_id] or t.default
	assert(d, "No spawn data given current_id " .. tostring(current_id) .. " and prev_id " .. tostring(prev_id))
	local face = d[3] or Enums.face_dir.left
	assert(
		type(face) == T_STR and (face == Enums.face_dir.left or face == Enums.face_dir.right),
		face
	)
	return d[1], d[2], face
end

function Rooms.get_default_spawn(room_id)
	assert:type(room_id, T_STR)
	local t = assert(registry().get_spawn_index()[room_id], "No spawn data for room_id " .. tostring(room_id))
	return t.default
end

function Rooms.get_lights(state_id)
	assert:type(state_id, T_STR)
	return registry().get_lights(state_id)
end

function Rooms.get_light_y(room_id, group_key, index)
	assert:type(room_id, T_STR)
	assert:type(group_key, T_STR)
	assert:type(index, T_NUM)
	local room = Rooms.get_lights(room_id)
	assert(room, room_id)
	local group = room[group_key]
	local pos = group.pos[index]
	if pos.y then
		return pos.y
	end
	local drop = pos.fixture_drop or group.fixture_drop or 0
	return Rooms.get_ceiling_bottom_y(room_id, group.zone) + drop
end

return Rooms