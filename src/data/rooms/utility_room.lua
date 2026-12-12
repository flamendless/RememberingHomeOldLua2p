return {
	scene = "utility_room",
	kind = "@enums.room_kind.interior",

	bg = { key = "utility_room", container = Enums.resource_bucket.array_images },

	navigation = {
		default_spawn = { 318, 48 },
		doors = {
			left_door = { to = "@enums.game_state.Kitchen", spawn = { 398, 64 } },
		},
	},

	bounds = {
		left = { width = 16 },
		right = { width = 16 },
		ground = { height = 16 },
		ceiling = {
			bottom_y = 16,
			emitter_h = 10,
			emitter_margin_x = 48,
			zones = {},
		},
	},


	entities = {
		{
			at = { 90, 16 },
			frame = "bulb",
			no_col = true,
		},
		{
			at = { 240, 16 },
			frame = "bulb",
			name = "bulb2",
			no_col = true,
		},
		{
			at = { 48, 50 },
			dialogue_key = "@enums.dialogue_knot.__light_switch__",
			frame = "light_switch",
		},
		{
			at = { 136, 57 },
			dialogue = {
				"utility_room",
				"shelf",
			},
			frame = "shelf",
			z = 4,
		},
		{
			at = { 316, 48 },
			dialogue = {
				"utility_room",
				"electrical_box",
			},
			frame = "electrical_box",
			z = 4,
		},
		{
			at = { 128, 69 },
			frame = "ironing_board",
			no_col = true,
			scale = 0.75,
			z = 6,
		},
		{
			at = { 260, 76 },
			dialogue = {
				"utility_room",
				"washing_machine",
			},
			frame = "washing_machine",
			z = 4,
		},
		{
			at = { 110, 60 },
			frame = "broom",
			no_col = true,
			z = 4,
		},
		{
			[1] = {
				name = "basket_left",
				x = 218,
				y = 85,
				z = 4,
			},
			[2] = {
				name = "basket_right",
				scale = 0.75,
				x = 216,
				y = 92,
				z = 5,
			},
			dialogue = {
				"utility_room",
				"basket",
			},
			grouped = true,
			id = "basket",
		},
		{
			at = { 74, 96 },
			frame = "wood",
			name = "wood1",
			no_col = true,
			z = 2,
		},
		{
			at = { 89, 96 },
			frame = "wood",
			name = "wood2",
			no_col = true,
			z = 3,
		},
		{
			at = { 79, 79 },
			frame = "wood",
			name = "wood3",
			no_col = true,
			z = 4,
		},
		{
			at = { 194, 96 },
			frame = "wood",
			name = "wood4",
			no_col = true,
			z = 2,
		},
		{
			at = { 240, 96 },
			frame = "wood",
			name = "wood5",
			no_col = true,
			z = 2,
		},
		{
			at = { 284, 96 },
			frame = "wood",
			name = "wood6",
			no_col = true,
			z = 2,
		},
	},
	lights = {
		pl = {
			lz = 26,
			ls = 106,
			fade = 12,
			fixture_drop = 17,
			pos = { { x = 92 }, { x = 242 } },
		},
	},

	scene_config = {
		ambiance_key = "ambiance_utility_room",
		post_process = {
			"@shaders.ngrading:" .. Enums.ngrading_lut.lut_dusk,
			"@shaders.film_grain",
			"@shaders.blur",
			"@shaders.glitch",
		},
		player_caps = { move = true, interact = true, run = true },
	},

	events = {},
}