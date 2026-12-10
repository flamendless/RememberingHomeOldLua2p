local RoomEntityFormat = {}

local function entity_from_legacy(item)
	assert:type(item, T_TAB)
	if item.grouped then
		return item
	end

	local e = {
		frame = item.id,
		name = item.name,
		at = { item.x, item.y },
		z = item.z,
		scale = item.scale,
		flip_h = item.flip_h,
		tint = item.tint,
		key = item.key,
		no_col = item.no_col,
		door = item.is_door,
		req_col_dir = item.req_col_dir,
		dialogue = item.dialogue,
		dialogue_key = item.dialogue_key,
		dialogue_force_pause = item.dialogue_force_pause,
		usable_with_item = item.usable_with_item,
		not_interactive = item.not_interactive,
		interact_box = item.interact_box,
		is_door_ev = item.is_door_ev,
	}
	for k in pairs(e) do
		if e[k] == nil then
			e[k] = nil
		end
	end
	return e
end

function RoomEntityFormat.from_legacy_list(list)
	assert:type(list, T_TAB)
	local out = {}
	for _, item in ipairs(list) do
		out[#out + 1] = entity_from_legacy(item)
	end
	return out
end

function RoomEntityFormat.to_spawn_list(entities)
	assert:type(entities, T_TAB)
	local list = {}
	for _, ent in ipairs(entities) do
		if ent.grouped then
			list[#list + 1] = ent
		else
			list[#list + 1] = RoomEntityFormat.to_spawn_table(ent)
		end
	end
	return list
end

function RoomEntityFormat.to_spawn_table(entity)
	assert:type(entity, T_TAB)
	local t = {
		id = entity.frame,
		name = entity.name,
		x = entity.at[1],
		y = entity.at[2],
		z = entity.z,
		scale = entity.scale,
		flip_h = entity.flip_h,
		tint = entity.tint,
		key = entity.key,
		no_col = entity.no_col,
		is_door = entity.door,
		req_col_dir = entity.req_col_dir,
		dialogue = entity.dialogue,
		dialogue_key = entity.dialogue_key,
		dialogue_force_pause = entity.dialogue_force_pause,
		usable_with_item = entity.usable_with_item,
		not_interactive = entity.not_interactive,
		interact_box = entity.interact_box,
		is_door_ev = entity.is_door_ev,
	}
	return t
end

return RoomEntityFormat