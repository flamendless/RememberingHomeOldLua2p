local Room = Concord.system({
	pool = { "id", "room_item" },
	pool_room_bg = { "room_bg" },
})

function Room:init(world)
	assert:world(world)
	self.world = world
	self.current_res = nil
	self.use_gen = true
end

function Room:apply_bg_gen()
	for _, e in ipairs(self.pool_room_bg) do
		local key = e:get("room_bg").key
		local sprite = e:get("sprite")
		local resource_id = Data.BgAssets.get_resource_id(key, self.use_gen)
		local image = Data.BgAssets.get_image(key, self.use_gen)

		sprite.resource_id = resource_id
		sprite.container = Enums.resource_bucket.images
		sprite.image = image
		sprite.iw, sprite.ih = image:getDimensions()
	end
end

function Room:set_bg_gen(use_gen)
	assert:type(use_gen, T_BOO)
	self.use_gen = use_gen
	self:apply_bg_gen()
	Log.info("BG assets use_gen:", self.use_gen)
end

function Room:toggle_bg_gen()
	self:set_bg_gen(not self.use_gen)
end

function Room:spawn_entity_list(res, list)
	assert:type(res, T_STR)
	assert:type(list, T_TAB)

	local data = require("atlases.atlas_" .. res)
	local frames = data.frames
	local has_group = false
	local group = {}
	local group_t = {}
	local spr_res = "atlas_" .. res .. "_items"

	for _, t in ipairs(list) do
		if t.grouped then
			local g_id = t.id
			if not group[g_id] then
				group[g_id] = {}
			end
			for _, t2 in ipairs(t) do
				local e = self:create_room_item(frames, spr_res, t2, g_id)
				table.insert(group[g_id], e)
			end
			group_t[g_id] = t
			has_group = true
		else
			self:create_room_item(frames, spr_res, t):give("room_item")
		end
	end

	if has_group then
		self:create_grouped_items(group, group_t, frames, list)
	end
end

function Room:parse_room_entities(state_id)
	assert:type(state_id, T_STR)
	local doc = Data.RoomRegistry.get_by_state(state_id)
	assert(doc, state_id)
	local res = doc.scene
	self.current_res = res
	self.world:setResource("scene_id", res)

	self:spawn_entity_list(res, Data.RoomEntityFormat.to_spawn_list(doc.entities))
	self.world:emit("setup_events", res)
end

local function trigger_anchor_y(room_id, room_h, anchor, y_offset)
	if anchor == "ground_top" then
		return Data.Rooms.ground_top_y(room_id, room_h) + (y_offset or 0)
	end
	if anchor == "ceiling_bottom" then
		return Data.Rooms.get_ceiling_bottom_y(room_id) + (y_offset or 0)
	end
	return y_offset or 0
end

function Room:spawn_exterior_triggers(state_id, triggers)
	assert:type(state_id, T_STR)
	assert:type(triggers, T_TAB)
	local room_size = self.world:getResource("room_size")
	assert(room_size and room_size.height, "room_size")
	local room_h = room_size.height

	local function spawn_one(t)
		if self.world:getEntityByKey(t.key) then
			return
		end
		local at = t.at
		local y = at.y
		if at.anchor_y then
			y = trigger_anchor_y(state_id, room_h, at.anchor_y, at.y_offset)
		end
		Concord.entity(self.world):assemble(
			Assemblages.Outside.zone_trigger,
			t.key,
			at.x,
			y,
			t.size[1],
			t.size[2],
			t.signal,
			t.dir,
			t.once,
			t.mode,
			t.passes,
			t.stay_duration
		)
	end
	for _, t in ipairs(triggers) do
		spawn_one(t)
	end
end

function Room:load_scene(state_id)
	assert:type(state_id, T_STR)
	self:parse_room_entities(state_id)
end

function Room:load_exterior_from_doc(state_id)
	assert:type(state_id, T_STR)
	local doc = Data.RoomRegistry.get_by_state(state_id)
	assert(doc and doc.exterior, state_id)
	local ext = doc.exterior

	if ext.colliders then
		local room_size = self.world:getResource("room_size")
		local w, h = room_size.width, room_size.height
		for _, name in ipairs(ext.colliders) do
			local recipe = Assemblages.Outside.colliders[name]
			assert(recipe, name)
			Concord.entity(self.world):assemble(recipe, state_id, w, h)
		end
	end

	if ext.triggers then
		self:spawn_exterior_triggers(state_id, ext.triggers)
	end

	if ext.light_assembles then
		for _, id in ipairs(ext.light_assembles) do
			local recipe = Assemblages.Outside.lights[id]
			assert(recipe, id)
			local e = Concord.entity(self.world):assemble(recipe, id)
			if id == "pl_car_headlight" then
				self.world:setResource("main_car_light", e)
			end
		end
	end
end

local function apply_interact_box(e, pos_x, pos_y, interact_box)
	assert:type(interact_box.x, T_NUM)
	assert:type(interact_box.y, T_NUM)
	assert:type(interact_box.w, T_NUM)
	assert:type(interact_box.h, T_NUM)
	e:give("collider", interact_box.w, interact_box.h, Enums.bump_filter.cross)
	e:give("collider_offset", interact_box.x - pos_x, interact_box.y - pos_y)
end

function Room:create_room_item(frames, spr_res, t, g_id)
	assert:type(frames, T_TAB)
	assert:type(spr_res, T_STR)
	assert:type(t, T_TAB)
	assert:type_or_nil(g_id, T_STR)

	local id = g_id or t.id
	local item = frames[id]
	assert(item, "no " .. id)
	local scale = t.scale or 1
	local w = math.floor(item.w * scale)
	local h = math.floor(item.h * scale)

	local sx = scale
	local sy = scale
	local ox = 0
	local oy = 0
	if t.flip_h then
		sx = -sx
		ox = w
	end

	local e = Concord.entity(self.world):give("id", t.name or id)
	if t.key then
		assert:type(t.key, T_STR)
		e:give("key", t.key)
	end
	e:give("sprite", spr_res)
		:give("pos", t.x, t.y)
		:give("atlas", item)
		:give("quad_transform", 0, sx, sy, ox, oy)
		:give("z_index", t.z or 4, false)
		:give("color", t.tint or Palette.colors.white)

	if not g_id and not t.no_col then
		if t.interact_box then
			apply_interact_box(e, t.x, t.y, t.interact_box)
		else
			e:give("collider", w, h, Enums.bump_filter.cross)
		end
		e:give("bump")

		if not t.not_interactive then
			e:give("interactive")
		end
		if t.dialogue_key then
			assert:type(t.dialogue_key, T_STR)
			e:give("dialogue_key", t.dialogue_key)
			-- e:give("dialogue_meta", unpack(t.dialogue))
			if t.dialogue_force_pause then
				assert:type(t.dialogue_force_pause, T_TAB)
				e:give("dialogue_force_pause", t.dialogue_force_pause)
			end
		end
		if t.usable_with_item then
			e:give("usable_with_item")
		end
		if t.is_door then
			e:give("is_door")
		end
		if t.is_door_ev then
			e:give("is_door_ev", t.is_door_ev)
		end
		if t.req_col_dir then
			e:give("req_col_dir", t.req_col_dir)
		end
	end

	if DEV and t.no_col then
		e:give("collider", w, h, Enums.bump_filter.cross):give("bump")
	end

	return e
end

function Room:create_grouped_items(group, group_t, frames, list)
	assert:type(group, T_TAB)
	assert:type(group_t, T_TAB)
	assert:type(frames, T_TAB)
	assert:type(list, T_TAB)

	for id, t in pairs(group) do
		local x, y = math.huge, math.huge
		local w, h = -math.huge, -math.huge
		local frame = frames[id]
		for _, e in ipairs(t) do
			local pos = e:get("pos")
			local scale = e:get("quad_transform").sx
			x = math.min(x, pos.x)
			y = math.min(y, pos.y)
			w = math.max(w, pos.x + frame.w * scale)
			h = math.max(h, pos.y + frame.h * scale)
			e:give("grouped", id)
		end

		local e_g = Concord.entity(self.world)
			:give("id", "col_" .. id)
			:give("pos", x, y)
			:give("bump")
			:give("interactive")
			:give("grouped", id)

		local gt = group_t[id]
		if gt.interact_box then
			apply_interact_box(e_g, x, y, gt.interact_box)
		else
			e_g:give("collider", w - x, h - y, Enums.bump_filter.cross)
		end
		if gt.dialogue then
			e_g:give("dialogue_meta", unpack(gt.dialogue))
		end
		if gt.usable_with_item then
			e_g:give("usable_with_item")
		end
	end
end

function Room:create_room_bounds(w, h, opt)
	assert:type_or_nil(opt, T_TAB)

	for _, v in pairs(Assemblages.Room) do
		Concord.entity(self.world):assemble(v, w, h, opt)
	end

	self.world:setResource("room_size", { width = w, height = h, opt = opt })
end

if DEV then
	function Room:debug_hot_reload()
		Log.info("Triggered hot reload", "res:", self.current_res)
		local doc_path = "src/data/rooms/" .. self.current_res .. ".lua"
		local chunk, err = loadfile(doc_path)
		assert(chunk, err)

		local raw_doc = chunk()
		assert(raw_doc and raw_doc.entities, doc_path)
		local list = Data.RoomEntityFormat.to_spawn_list(raw_doc.entities)
		local frames = require("atlases.atlas_" .. self.current_res).frames
		local spr_res = "atlas_" .. self.current_res .. "_items"

		for _, e in ipairs(self.pool) do
			local id = e:get("id").value
			local found = false
			for _, data in ipairs(list) do
				local data_id = data.name or data.id
				if data_id == id then
					found = true
					break
				end
			end

			if not found then
				e:destroy()
				print("found and deleted stale room item", id)
			end
		end

		for _, data in ipairs(list) do
			local data_id = data.name or data.id
			local found = false

			for _, e in ipairs(self.pool) do
				local id = e:get("id").value

				if id == data_id then
					local pos = e:get("pos")
					if pos.x ~= data.x then
						pos.x = data.x
						print(id, "Updated pos.x")
					end
					if pos.y ~= data.y then
						pos.y = data.y
						print(id, "Updated pos.y")
					end

					local z_index = e:get("z_index")
					if z_index.value ~= data.z then
						z_index.value = data.z
						print(id, "Updated z_index")
					end

					if data.tint then
						local color = e:get("color")
						for i, c in ipairs(Palette.cmap) do
							if color.value[i] ~= data.tint[i] then
								color.value[i] = data.tint[i]
								print(id, "Updated color." .. c)
							end
						end
					end

					found = true
					break
				end
			end

			if not found then
				local e = self:create_room_item(frames, spr_res, data)
				print("created new room item", e:get("id").value)
			end
		end
	end
end

return Room
