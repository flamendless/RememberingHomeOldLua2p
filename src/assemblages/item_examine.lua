local ItemExamine = {}

local PAGE_MARGIN = 32

function ItemExamine.page_bounds(gw, gh)
	assert:type(gw, T_NUM)
	assert:type(gh, T_NUM)
	return gw - PAGE_MARGIN * 2, gh - PAGE_MARGIN * 2
end

function ItemExamine.page(e, gw, gh, resource_id)
	assert:entity(e)
	assert:type(gw, T_NUM)
	assert:type(gh, T_NUM)
	assert:type(resource_id, T_STR)
	local max_w, max_h = ItemExamine.page_bounds(gw, gh)
	e:give("id", "item_examine_page")
		:give("pos", gw / 2, gh / 2)
		:give("sprite", resource_id)
		:give("transform", 0, 1, 1, 0.5, 0.5)
		:give("auto_scale", max_w, max_h, true)
		:give("color", { 1, 1, 1, 1 })
		:give("ui_element")
		:give("hidden")
end

return ItemExamine