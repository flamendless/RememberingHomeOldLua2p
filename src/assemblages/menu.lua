local Menu = {}

function Menu.desk_fast(e, ww, wh)
	assert:entity(e)
	e:give("id", "desk_fast")
		:give("animation", Animation.new_single({
			resource_id = "sheet_desk",
			frames = { "1-3", 1, "1-3", 2, "1-1", 3 },
			delay = 0.001,
			rows_count = 3,
			columns_count = 3,
			n_frames = 7,
		}, false))
		:give("pos", ww/2, wh/2)
		:give("transform", 0, 1, 1, 0.5, 0.5)
		:give("auto_scale", ww, wh, true)
		:give("color", Palette.get("white"))
end

function Menu.desk(e, ww, wh)
	assert:entity(e)
	e:give("id", "desk")
		:give("animation", Animation.new_single({
			resource_id = "sheet_desk",
			frames = { "1-3", 1, "1-3", 2, "1-1", 3 },
			delay = { 1, 0.1, 1, 0.1, 0.1, 0.1, 1 },
			rows_count = 3,
			columns_count = 3,
			n_frames = 7,
		}, false))
		:give("pos", ww/2, wh/2)
		:give("transform", 0, 1, 1, 0.5, 0.5)
		:give("auto_scale", ww, wh, true)
		:give("color", Palette.get("white"))
end

function Menu.bg_door(e, x, y, scale, ox, oy)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(ox, T_NUM)
	assert:type(oy, T_NUM)
	e:give("id", "bg_door"):give("sprite", "bg_door"):give("pos", x, y):give("transform", 0, scale, scale, ox, oy)
end

function Menu.bg_hallway(e, x, y, scale, ox, oy)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(ox, T_NUM)
	assert:type(oy, T_NUM)
	e:give("id", "bg_hallway"):give("sprite", "bg_hallway"):give("pos", x, y):give("transform", 0, scale, scale, ox, oy)
end

function Menu.sheet_title(e, ww, wh)
	assert:entity(e)
	e:give("id", "title")
		:give("animation", Animation.new_single({
			resource_id = "sheet_title",
			frames = { "1-3", 1, "1-3", 1, "1-1", 1 },
			delay = { 1, 0.1, 1, 0.1, 0.1, 0.1, 1 },
			rows_count = 1,
			columns_count = 3,
			n_frames = 3,
		}, false))
		:give("pos", 24, wh/2)
		:give("transform", 0, 1, 1, 0, 0.5)
		:give("auto_scale", ww/3, wh, true)
		:give("color", Palette.get("white", 0))
		:give("color_fade_in", 8, 4)
		:give("fade_in_target_alpha", 0.5)
		:give("menu_text")
end

function Menu.option_item(e, id, str, x, y, i, sub_i, list_id)
	assert:entity(e)
	assert:type(id, T_STR)
	assert:type(str, T_STR)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(i, T_NUM)
	assert:type(list_id, T_STR)
	e:give("id", id)
		:give("text", str)
		:give("font", "menu")
		:give("pos", x, y)
		:give("option_key", i, sub_i)
		:give("color", Palette.get("menu_text"))
		:give("list_item")
		:give("list_group", list_id)
end

function Menu.about_text(e, id, resource_id, str, x, y, color)
	assert:entity(e)
	assert:type(id, T_STR)
	assert:type(resource_id, T_STR)
	assert:type(str, T_STR)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(color, T_TAB)
	e:give("id", id)
		:give("static_text", str)
		:give("font", resource_id)
		:give("pos", x, y)
		:give("color", color)
		:give("camera")
end

function Menu.about_ext_link(e, id, resource_id, x, y)
	assert:entity(e)
	assert:type(id, T_STR)
	assert:type(resource_id, T_STR)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	local image = Resources.data.images[resource_id]
	local w, h = image:getDimensions()
	local sx, sy = 0.75, 0.75
	e:give("id", id)
		:give("sprite", resource_id)
		:give("pos", x + w * sx * 0.5, y)
		:give("color", Palette.get("white"))
		:give("camera")
		:give("bounding_box", x, y, w, h)
		:give("clickable")
		:give("hoverable")
		:give("transform", 0, sx, sy, 0.5, 0.5)
		:give("hover_change_color", Palette.get("about_hint"), 0.25)
		:give("hover_change_scale", 1.0, 0.2)
end

function Menu.btn_back(e, x, y)
	assert:entity(e)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	local w, h = 59, 45
	e:give("id", "btn_back")
		:give("sprite", "btn_back")
		:give("pos", x + w/2, y)
		:give("color", Palette.get("ui_not_hovered"))
		:give("camera")
		:give("bounding_box", x, y, w, h)
		:give("clickable")
		:give("hoverable")
		:give("transform", 0, 1, 1, 0.5, 0.5)
		:give("hover_change_color", Palette.get("about_hint"), 0.2)
		:give("hover_change_scale", 1.15, 0.2)
end

return Menu
