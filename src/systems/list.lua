local List = Concord.system({
	pool = { "list_item", "list_group" },
})

function List:init(world)
	self.world = world
	self.groups = {}
	self.focus_stack = {}
	self.focused = nil

	self.pool.onAdded = function(pool, e)
		local group_id = e:get("list_group").value
		local group = self.groups[group_id]
		assert(group, group_id .. " does not exist")
		table.insert(group.entities, e)
		self.focused = group_id
		if #group.entities == 1 then
			self:update_cursor(1)
		end
	end
end

function List:update(dt)
	assert:type(dt, T_NUM)
	if not self.focused then
		return
	end
	local group = self.groups[self.focused]
	if not group then
		return
	end
	local delta
	if group.is_grid then
		delta = self:update_list_grid(group)
	else
		delta = self:update_list(group)
	end
	local cursor_new_index = delta and self:update_cursor()

	if not group.entities then
		return
	end
	for i, e in ipairs(group.entities) do
		local min = group.per_page * group.offset
		local max = group.per_page * (group.offset + 1)
		local list_item = e:get("list_item")
		list_item.on_current_page = (i > min) and (i <= max)
		if cursor_new_index and i ~= cursor_new_index then
			e:remove("list_cursor")
			local signal = "on_list_cursor_remove_" .. self.focused
			self.world:emit(signal, e)
		end
	end
end

function List:create_list_group(id, vertical_only, per_page, use_max_threshold, limit)
	assert(Enums.list_group[id], id)
	assert:type(vertical_only, T_BOO)
	assert((type(per_page) == T_NUM and per_page > 0), per_page)
	assert:equal(self.groups[id], nil, id .. " was already added")
	assert:type_or_nil(use_max_threshold, T_BOO)
	if limit then
		assert((use_max_threshold and type(limit) == T_NUM and limit > 0), limit)
	end
	self.groups[id] = {
		entities = {},
		cursor = 1,
		offset = 0,
		vertical_only = vertical_only,
		per_page = per_page,
		limit = limit,
		use_max_threshold = use_max_threshold,
	}
	Log.trace("created list:", id)
end

function List:create_list_group_grid(id, rows, cols)
	assert(Enums.list_group[id], id)
	assert:equal(self.groups[id], nil, id .. " was already added")
	assert(type(rows) == T_NUM and rows > 0, rows)
	assert(type(cols) == T_NUM and cols > 0, cols)
	self.groups[id] = {
		entities = {},
		cursor = 1,
		offset = 0,
		rows = rows,
		cols = cols,
		is_grid = true,
		per_page = rows * cols,
	}
	Log.trace("created list grid:", id)
end

function List:update_list(group)
	local delta = 0

	if Inputs.pressed(Enums.input.interact) then
		local index = group.per_page * group.offset + group.cursor
		local e = group.entities[index]
		assert(e, e)
		local signal = "on_list_item_interact_" .. self.focused
		self.world:emit(signal, e)
	elseif group.vertical_only then
		if Inputs.pressed(Enums.input.up) then
			delta = -1
		elseif Inputs.pressed(Enums.input.down) then
			delta = 1
		end
	elseif Inputs.pressed(Enums.input.left) or Inputs.pressed(Enums.input.up) then
		delta = -1
	elseif Inputs.pressed(Enums.input.right) or Inputs.pressed(Enums.input.down) then
		delta = 1
	end

	if delta == 0 then
		return false
	end
	group.cursor = group.cursor + delta

	if group.cursor > group.per_page then
		group.cursor = 1
		group.offset = group.offset + 1
	elseif group.cursor <= 0 then
		group.cursor = group.per_page
		group.offset = group.offset - 1
	end

	if not group.use_max_threshold then
		local index = group.offset * group.per_page + group.cursor
		local limit = #group.entities
		if index > limit then
			group.cursor = 1
			group.offset = 0
		elseif index <= 0 then
			if limit == group.per_page then
				group.cursor = limit
				group.offset = 0
			else
				group.cursor = limit % group.per_page
				group.offset = limit % group.cursor
			end
		end
	else
		if group.offset * group.per_page > group.limit - 1 then
			group.cursor = 1
			group.offset = 0
		elseif group.offset < 0 then
			group.cursor = group.per_page
			group.offset = group.limit / group.per_page - 1
		end
	end

	return true
end

function List:update_list_grid(group)
	local dx, dy = 0, 0
	if Inputs.pressed(Enums.input.interact) then
		local index = group.per_page * group.offset + group.cursor
		assert(group.entities[index], index)
		local signal = "on_list_item_interact_" .. self.focused
		self.world:emit(signal, group.entities[index])
	elseif Inputs.pressed(Enums.input.left) then
		dx = -1
	elseif Inputs.pressed(Enums.input.right) then
		dx = 1
	elseif Inputs.pressed(Enums.input.up) then
		dy = -1
	elseif Inputs.pressed(Enums.input.down) then
		dy = 1
	end

	if dx == 0 and dy == 0 then
		return false
	end
	if dx ~= 0 then
		group.cursor = group.cursor + dx
	elseif dy ~= 0 then
		group.cursor = group.cursor + dy * group.cols
	end

	if group.cursor > group.per_page then
		group.cursor = group.cursor - group.per_page
	elseif group.cursor <= 0 then
		group.cursor = group.per_page - math.abs(group.cursor)
	end

	return true
end

function List:update_cursor(index)
	if index then
		assert((type(index) == T_NUM and index > 0), index)
	end
	local group = self.groups[self.focused]
	local cursor_new_index = index or (group.per_page * group.offset + group.cursor)
	local e_hovered = group.entities[cursor_new_index]
	if not e_hovered then
		return
	end
	if e_hovered:has("list_item_skip") then
		return
	end
	if e_hovered then
		e_hovered:give("list_cursor", cursor_new_index)
		local signal = "on_list_cursor_update_" .. self.focused
		self.world:emit(signal, e_hovered)
		return cursor_new_index
	end
end

function List:clear_focus()
	if self.focused then
		local group_id = self.focused
		local group = self.groups[group_id]
		if group then
			for _, e in ipairs(group.entities) do
				if e:has("list_cursor") then
					e:remove("list_cursor")
					self.world:emit("on_list_cursor_remove_" .. group_id, e)
				end
				e:get("list_group").is_focused = false
			end
		end
		table.insert(self.focus_stack, self.focused)
	end
	self.focused = nil
end

function List:set_focus_list(group_id, override_cursor)
	local group = self.groups[group_id]
	if group_id then
		assert(Enums.list_group[group_id], group_id)
		assert(group, group_id)
	end
	if self.focused then
		table.insert(self.focus_stack, self.focused)
	end
	self.focused = group_id
	for k, g in pairs(self.groups) do
		for _, e in ipairs(g.entities) do
			e:get("list_group").is_focused = k == group_id
		end
	end
	group.cursor = override_cursor or group.cursor
	self:update_cursor(group.cursor)
	Log.trace("focused list:", group_id)
end

function List:destroy_list(group_id)
	assert(Enums.list_group[group_id], group_id)
	if not self.groups[group_id] then
		return
	end
	local group = self.groups[group_id]
	for _, e in ipairs(group.entities) do
		e:destroy()
	end
	tablex.clear(group)
	self.groups[group_id] = nil
	self.focused = table.remove(self.focus_stack, #self.focus_stack)
	Log.trace("deleted list:", group_id, "new focus:", self.focused)
end

function List:cleanup()
	for _, group in pairs(self.groups) do
		for _, e in ipairs(group.entities) do
			e:destroy()
		end
	end
	tablex.clear(self.groups)
	tablex.clear(self.focus_stack)
	self.focused = nil
end

local selected

function List:debug_update(dt)
	assert:type(dt, T_NUM)
	if not self.debug_show then
		return
	end
	self.debug_show = Slab.BeginWindow("list_sys", {
		Title = "List",
		IsOpen = self.debug_show,
		ConstrainPosition = GameLayout.active(),
	})

	if Slab.BeginComboBox("cb_groups", { Selected = selected or self.focused }) then
		for id in pairs(self.groups) do
			if Slab.TextSelectable(id) then
				selected = id
				break
			end
		end
		Slab.EndComboBox()
	end

	local group = self.groups[selected or self.focused]
	if group and group.entities then
		for _, e in ipairs(group.entities) do
			Slab.CheckBox(e:has("list_cursor"), e:get("text").value)
		end
	end
	Slab.EndWindow()
end

return List
