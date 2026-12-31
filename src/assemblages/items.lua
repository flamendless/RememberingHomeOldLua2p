local AsmItems = {}

local function inventory_item_common(e, item_id, sprite_id)
	assert:entity(e)
	assert(Enums.item_id[item_id], item_id)
	local info = Items.get_info(item_id)
	e:give("id", "item_" .. item_id)
		:give("sprite", sprite_id)
		:give("item", info.id, info.name, info.desc)
		:give("color", { 1, 1, 1, 1 })
		:give("pos", 0, 0)
		:give("transform", 0, 1, 1, 0.5, 0.5)
		:give("ui_element")
end

function AsmItems.flashlight(e)
	inventory_item_common(e, Enums.item_id.flashlight, "flashlight")
end

function AsmItems.lighter1(e)
	inventory_item_common(e, Enums.item_id.lighter1, "lighter1")
	e:give("item_examine", { "lighter_guide1", "lighter_guide2", "lighter_guide3" })
end

return AsmItems
