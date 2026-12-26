local Palette = {
	cmap = {
		"r",
		"g",
		"b",
		"a",
	},
}

-- TODO: (Brandon) finalize colors
Log.debug("TODO:", "(Brandon) finalize colors")

Palette.colors = {
	black = { 0, 0, 0 },
	white = { 1, 1, 1 },
	red = { 1, 0, 0 },
	camera_clip = { 0, 0, 0 },
	red_desaturated = { 0.450980, 0.086275, 0.058824 },

	menu_text = { 1.000000, 1.000000, 1.000000 },
	menu_select = { 0.450980, 0.086275, 0.058824 },
	menu_disabled = { 0.298039, 0.298039, 0.298039 },

	about_normal = { 1.000000, 1.000000, 1.000000 },
	about_hint = { 1.000000, 0.090196, 0.266667 },

	ui_show_key_text = { 1, 1, 1 },
	ui_key = { 0.121568627, 0.078431373, 0.207843137 },
	ui_hold_progress = { 0.988235294, 0.988235294, 0.925490196 },
	ui_feedback = { 0.380392, 0.878431, 0.635294 },
	ui_not_hovered = { 0.800000, 0.788235, 0.854902 },
	ui_hovered = { 1.000000, 1.000000, 1.000000 },
	ui_dialogue = { 1.000000, 1.000000, 1.000000 },
	hovered_choice = { 1, 0, 0 },

	outline = { 1, 1, 1 },

	inventory_cell = { 0.623529411765, 0.63137254902, 0.556862745098 },
	note_list = { 0, 0, 0 },
	note_on_hovered = { 1, 0, 0 },

	dialogue_important = { 0.8, 0, 0 },

	lighter_flame_full = { 3, 2, 0.5 },
	lighter_flame_medium = { 2.4, 1.5, 0.35 },
	lighter_flame_low = { 1.8, 1.4, 0.25 },
	lighter_flame_critical = { 1.8, 0.4, 0.12 },

	dust = { 0.055, 0.055, 0.055 },
}

for k, v in pairs(Palette.colors) do
	assert:equal(v[4], nil, k .. " must have no alpha set")
end

Palette.diffuse = {
	player_ambient_light = { 0.36, 0.36, 0.36 },

	--intro
	ambiance_intro = { 1, 1, 1, 1 },
	car = { 1, 1, 1 },
	post = { 1, 1, 1 },

	--TODO: finalize
	ambiance_survival = { 0, 0, 0, 0.5 },

	--outside
	ambiance_outside = { 0.89, 0.6, 0.86, 0.91 },
	firefly = { 3, 2.5, 0 },
	car_headlight_pl = { 5, 4.5, 2.3 },
	car_headlight_sl = { 3, 3, 1 },
	car_headlight_pool = { 1.5, 1.5, 0.5 },
	door_pl = { 1.62, 1.46, 1.06 },
	door_sl = { 4, 4, 1 },
	door_pl_front = { 1.377, 1.241, 0.901 },
	door_sl_front = { 2.8, 2.8, 0.7 },
	car_glow = { 0.71, 0.7, 0.67 },
	hand_decals = { 1, 0, 0, 0.7 },
	glow_hand_decals = { 1, 0, 0, 1 },

	ambiance_storage_room = { 0.7, 0.7, 0.7, 0.3 },
	storage_room_bulb_light = { 1.44, 1.64, 0.2 },

	ambiance_utility_room = { 0.7, 0.7, 0.7, 0.3 },
	utility_room_bulb_light = { 1.44, 1.64, 0.2 },

	ambiance_kitchen = { 0.7, 0.7, 0.7, 0.3 },
	kitchen_side = { 1.44, 1.64, 0.2 },
	kitchen_mid_pl = { 1, 1.12, 0.1 },

	ambiance_living_room = { 0.7, 0.7, 0.7, 0.3 },
	living_room_mid_pl = { 2.28, 1.56, 0.5 },
	living_room_side = { 1.44, 1.64, 0.2 },

	ambiance_office1 = { 0.18, 0.29, 1, 0.3 },
	office1_sides = { 1.44, 1.64, 0.2 },
	office1_pc = { 2.67, 1.33, 0.67 },

	ambiance_office2 = { 0.18, 0.29, 1, 0.3 },
	office2_sides = { 1.44, 1.64, 0.2 },

	ambiance_totally_dark_room = { 0.7, 0.7, 0.7, 0.0 },
	ambiance_shed = { 0.58, 0.6, 0.64, 0.25 },
	shed_ambient_light = { 0.14, 0.16, 0.2 },
	shed_bulb_light = { 1.44, 1.64, 0.2 },

	lighter_flame = { 3, 2, 0.5 },
	candle_flame = { 2.5, 1.6, 0.4 },
}
Log.debug("TODO:", "finalize")

function Palette.get(color, alpha)
	assert:type(color, T_STR)
	assert(Palette.colors[color], color)
	assert:type_or_nil(alpha, T_NUM)
	local c = Palette.colors[color]
	local a = alpha or c[4] or 1
	return { c[1], c[2], c[3], a }
end

function Palette.get_diffuse(color)
	assert:type(color, T_STR)
	assert(Palette.diffuse[color], color)
	return { unpack(Palette.diffuse[color]) }
end

function Palette.spark_colors_from_tier(tier_color)
	assert:type(tier_color, T_TAB)
	local r, g, b = tier_color[1], tier_color[2], tier_color[3]
	local peak = math.max(r, g, b, 1)
	local scale = 1 / peak
	r, g, b = r * scale, g * scale, b * scale
	return r, g, b, 0,
		r, g, b, 0.83984375,
		r * 0.95, g * 0.95, b * 0.5, 0.5,
		math.min(r * 1.04, 1), g, b * 0.8, 0
end

return Palette
