local ItemExamine = Concord.system()

local HandDecal = Assemblages.HandDecal

local CONTROL_HINT_ANCHORS = {
	Enums.anchor.left,
	Enums.anchor.center,
	Enums.anchor.right,
}

local PLAYER_CAPS = {
	Enums.player_cap.can_move,
	Enums.player_cap.can_interact,
	Enums.player_cap.can_run,
	Enums.player_cap.can_lighter,
}

local function resolve_examine_entity(world, item_id, e_item)
	assert:world(world)
	assert:type_or_nil(item_id, T_STR)
	if e_item ~= nil then
		assert:entity(e_item)
	end
	if e_item and e_item:has("item_examine") then
		return e_item
	end
	assert:type(item_id, T_STR)
	assert(Enums.item_id[item_id], item_id)
	local items = world:getSystem(ECS.get_system_class("items"))
	assert(items, "items system required for item examine")
	local e_def = items:get_item_def(item_id)
	assert(e_def and e_def:has("item_examine"), "no item_examine for " .. item_id)
	return e_def
end

local function control_hint_state(h_anchor, page_index, page_count)
	assert:type(h_anchor, T_STR)
	assert:type(page_index, T_NUM)
	assert:type(page_count, T_NUM)
	if page_count == 1 then
		if h_anchor == Enums.anchor.center then
			return true, Inputs.ui_hint_label(Enums.input.cancel)
		end
		return false
	end
	if h_anchor == Enums.anchor.center then
		return false
	end
	if h_anchor == Enums.anchor.left then
		if page_index == 1 then
			return true, Inputs.ui_hint_label(Enums.input.cancel)
		end
		return true, Inputs.ui_hint_label(Enums.input.left)
	end
	if page_index == page_count then
		return true, Inputs.ui_hint_label(Enums.input.cancel)
	end
	return true, Inputs.ui_hint_label(Enums.input.right)
end

local function set_hint_label_text(e_label, text)
	assert:entity(e_label)
	assert:type(text, T_STR)
	local static_text = e_label:get("static_text")
	if static_text.value == text then
		return
	end
	static_text.value = text
	static_text.obj = love.graphics.newText(e_label:get("font").value, text)
end

function ItemExamine:init(world)
	assert:world(world)
	self.world = world
	self.is_open = false
	self.page_index = 1
	self.page_res_ids = nil
	self.saved_caps = nil
	self.controls = {}

	local gw, gh = GameLayout.get_game_size()
	self.e_page = Concord.entity(self.world):assemble(
		Assemblages.ItemExamine.page,
		gw,
		gh,
		"lighter_guide1"
	)
	self.e_page:give("key", "item_examine_page")

	for _, h_anchor in ipairs(CONTROL_HINT_ANCHORS) do
		local x, y = HandDecal.ui_hint_anchor(0, 0, gw, gh, h_anchor)
		local id = "item_examine_hint_" .. h_anchor
		local hand, label = HandDecal.create_ui_hint_pair(self.world, " ", {
			id = id .. "_hand",
			key = id .. "_hand",
			label_id = id .. "_label",
			label_key = id .. "_label",
			x = x,
			y = y,
			start_hidden = true,
		})
		self.controls[h_anchor] = { hand = hand, label = label }
	end
	self.world:__flush()
end

function ItemExamine:layout_controls()
	local lx, ly, lw, lh = Helper.get_ltwh(self.e_page)
	for _, h_anchor in ipairs(CONTROL_HINT_ANCHORS) do
		local pair = self.controls[h_anchor]
		local x, y = HandDecal.ui_hint_below_rect(lx, ly, lw, lh, h_anchor)
		pair.hand:give("pos", x, y)
	end
	self:sync_control_labels()
end

function ItemExamine:editor_viewport_changed()
	if not self.is_open or not self.page_res_ids then
		return
	end
	self:show_page(self.page_res_ids[self.page_index])
end

function ItemExamine:set_control_hint(h_anchor, visible, label_text)
	assert:type(h_anchor, T_STR)
	assert:type(visible, T_BOO)
	assert:type_or_nil(label_text, T_STR)
	local pair = self.controls[h_anchor]
	local hand = pair.hand
	local label = pair.label
	if visible then
		assert:type(label_text, T_STR)
		set_hint_label_text(label, label_text)
		hand:remove("hidden")
		label:remove("hidden")
		local drift = HandDecal.UI_HINT.item_examine
		HandDecal.start_ui_hint_anim(
			hand,
			drift.drift_speed,
			drift.drift_amount,
			drift.damage_drift_amount
		)
	else
		hand:give("hidden")
		label:give("hidden")
		HandDecal.stop_ui_hint_anim(hand, label)
	end
end

function ItemExamine:hide_all_controls()
	for _, h_anchor in ipairs(CONTROL_HINT_ANCHORS) do
		self:set_control_hint(h_anchor, false)
	end
end

function ItemExamine:refresh_controls()
	if not self.page_res_ids then
		return
	end
	local page_index = self.page_index
	local page_count = #self.page_res_ids
	for _, h_anchor in ipairs(CONTROL_HINT_ANCHORS) do
		local visible, label_text = control_hint_state(h_anchor, page_index, page_count)
		self:set_control_hint(h_anchor, visible, label_text)
	end
end

function ItemExamine:sync_control_labels()
	for _, h_anchor in ipairs(CONTROL_HINT_ANCHORS) do
		local pair = self.controls[h_anchor]
		if not pair.hand:has("hidden") then
			HandDecal.sync_key_label(pair.hand, pair.label)
		end
	end
end

function ItemExamine:show_page(resource_id)
	assert:type(resource_id, T_STR)
	local gw, gh = GameLayout.get_game_size()
	local max_w, max_h = Assemblages.ItemExamine.page_bounds(gw, gh)
	self.e_page:give("pos", gw / 2, gh / 2)
	if self.e_page:has("auto_scale") then
		self.e_page:remove("auto_scale")
	end
	if self.e_page:has("transform") then
		self.e_page:remove("transform")
	end
	self.e_page:give("sprite", resource_id)
	self.e_page:give("transform", 0, 1, 1, 0.5, 0.5)
	self.e_page:give("auto_scale", max_w, max_h, true)
	self.world:__flush()
	self:layout_controls()
	self:refresh_controls()
end

function ItemExamine:set_page_visible(visible)
	assert:type(visible, T_BOO)
	if visible then
		self.e_page:remove("hidden")
	else
		self.e_page:give("hidden")
	end
end

function ItemExamine:is_active()
	return self.is_open
end

function ItemExamine:block_player()
	local e_player = self.world:getResource("e_player")
	if not e_player then
		return
	end
	self.saved_caps = {}
	for _, cap in ipairs(PLAYER_CAPS) do
		self.saved_caps[cap] = e_player:has(cap)
		self.world:emit("toggle_component", e_player, cap, false)
	end
end

function ItemExamine:restore_player()
	local e_player = self.world:getResource("e_player")
	if not e_player or not self.saved_caps then
		return
	end
	for _, cap in ipairs(PLAYER_CAPS) do
		self.world:emit("toggle_component", e_player, cap, self.saved_caps[cap])
	end
	self.saved_caps = nil
end

function ItemExamine:open_item_examine(item_id, e_item)
	assert:type_or_nil(item_id, T_STR)
	if e_item ~= nil then
		assert:entity(e_item)
	end
	assert(item_id or e_item, "item_id or e_item required")

	local e = resolve_examine_entity(self.world, item_id, e_item)
	local examine = e:get("item_examine")
	for _, res_id in ipairs(examine.data) do
		assert(Resources.data.images[res_id], res_id)
	end

	self.page_res_ids = examine.data
	self.page_index = 1
	self.is_open = true
	self:show_page(self.page_res_ids[1])
	self:set_page_visible(true)
	self:sync_control_labels()
	self.world:emit("on_interact_or_inventory")
	self:block_player()
end

function ItemExamine:close_item_examine()
	if not self.is_open then
		return
	end
	self.is_open = false
	self.page_res_ids = nil
	self.page_index = 1
	self:set_page_visible(false)
	self:hide_all_controls()
	self:restore_player()
	self.world:emit("on_leave_interact_or_inventory")
end

function ItemExamine:ev_item_examine_lighter_guide()
	self:open_item_examine(Enums.item_id.lighter1)
end

function ItemExamine:state_update(dt)
	assert:type(dt, T_NUM)
	if self.is_open and self.page_res_ids then
		local n = #self.page_res_ids
		if Inputs.pressed(Enums.input.left) and self.page_index > 1 then
			self.page_index = self.page_index - 1
			self:show_page(self.page_res_ids[self.page_index])
		elseif Inputs.pressed(Enums.input.right) and self.page_index < n then
			self.page_index = self.page_index + 1
			self:show_page(self.page_res_ids[self.page_index])
		elseif Inputs.pressed(Enums.input.cancel) then
			Inputs.flush()
			self:close_item_examine()
		end
		self:sync_control_labels()
	end
end

function ItemExamine:draw_ui()
	if not self.is_open then
		return
	end
	local gw, gh = GameLayout.get_game_size()
	love.graphics.setColor(Palette.colors.black)
	love.graphics.rectangle(Enums.mode.fill, 0, 0, gw, gh)
	love.graphics.setColor(1, 1, 1, 1)
end

if DEV then
	function ItemExamine:debug_update(dt)
		assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end

		self.debug_show = Slab.BeginWindow("item_examine", {
			Title = "Items",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		local items = self.world:getSystem(ECS.get_system_class("items"))
		local item_ids = {}
		for id in pairs(Data.Items) do
			item_ids[#item_ids + 1] = id
		end
		table.sort(item_ids)

		for _, id in ipairs(item_ids) do
			local info = Data.Items[id]
			Slab.Text(info.name .. " (" .. id .. ")")
			Slab.SameLine()
			if items and items:has_item_examine(id) then
				if Slab.Button("Examine##" .. id) then
					self.world:emit("close_item_examine")
					self.world:emit("open_item_examine", id)
				end
			else
				Slab.Text("(no examine)")
			end
		end

		Slab.EndWindow()
	end
end

return ItemExamine