return {
	scene = "living_room",
	kind = "@enums.room_kind.interior",

	bg = { key = "living_room", container = Enums.resource_bucket.array_images },

	navigation = {
		default_spawn = { 360, 64 },
		doors = {
			door = { to = "DiningArea" },
		},
	},

	bounds = {
		left = { width = 16 },
		right = { width = 16 },
		ground = { height = 16 },
		ceiling = {
			bottom_y = 21,
			emitter_h = 10,
			emitter_margin_x = 48,
			zones = {
				mid = { bottom_y = 45 },
			},
		},
	},


	entities = {
		{
			at = { 354, 58 },
			door = true,
			frame = "door",
		},
		{
			at = { 81, 21 },
			frame = "light",
			name = "light1",
			no_col = true,
		},
		{
			at = { 320, 21 },
			frame = "light",
			name = "light2",
			no_col = true,
		},
		{
			at = { 56, 46 },
			frame = "painting",
		},
		{
			at = { 108, 97 },
			frame = "chair",
			no_col = true,
			z = 5,
		},
		{
			at = { 116, 113 },
			frame = "stool",
			no_col = true,
			z = 5,
		},
		{
			at = { 148, 117 },
			frame = "table",
			no_col = true,
			z = 5,
		},
		{
			at = { 164, 21 },
			frame = "fireplace",
			no_col = true,
		},
		{
			at = { 180, 82 },
			frame = "fireplace_inner",
			z = 5,
		},
		{
			at = { 250, 62 },
			frame = "clock",
		},
		{
			at = { 276, 80 },
			frame = "table2",
			no_col = true,
			z = 5,
		},
		{
			at = { 58, 99 },
			frame = "plant",
			name = "plant1",
			no_col = true,
		},
		{
			at = { 76, 99 },
			frame = "plant",
			name = "plant2",
			no_col = true,
		},
		{
			at = { 94, 99 },
			frame = "plant",
			name = "plant3",
			no_col = true,
		},
		{
			at = { 332, 99 },
			frame = "plant",
			name = "plant4",
			no_col = true,
		},
		{
			at = { 396, 99 },
			frame = "plant",
			name = "plant5",
			no_col = true,
		},
	},
	lights = {
		pl = {
			lz = 90,
			ls = 128,
			fade = 8,
			fixture_drop = 17,
			pos = { { x = 91 }, { x = 329 } },
		},
		pl_mid = {
			lz = 2,
			ls = 64,
			fade = 32,
			zone = "mid",
			pos = {
				{ x = 186, y = 53 },
				{ x = 193, y = 45 },
				{ x = 202, y = 45 },
				{ x = 209, y = 53 },
			},
		},
	},

	scene_config = {
		ambiance_key = "ambiance_living_room",
		post_process = {
			"@shaders.ngrading:" .. Enums.ngrading_lut.lut_dusk,
			"@shaders.film_grain",
			"@shaders.blur",
			"@shaders.dither_gradient",
			"@shaders.glitch",
		},
		player_caps = { move = true, interact = true, run = true, lighter = true },
	},

	events = {},
}