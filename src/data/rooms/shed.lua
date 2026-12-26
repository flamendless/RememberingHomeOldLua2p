return {
	scene = "shed",
	kind = "@enums.room_kind.interior",

	bg = { key = "bg_shed", container = Enums.resource_bucket.array_images },

	navigation = {
		default_spawn = { 197, 48 },
		doors = {
			door_right = {
				to = "@enums.game_state.Outside",
				spawn = { 73, 258, "@enums.face_dir.right" },
			},
		},
	},

	bounds = {
		left = { width = 16, x = -6 },
		right = { width = 16 },
		ground = { height = 16, y = 118, width = 400, x = 0 },
		ceiling = {
			bottom_y = 16,
			emitter_h = 10,
			emitter_margin_x = 48,
			zones = {},
		},
	},


	entities = {
		{
			at = { 112, 6 },
			frame = "bulb",
			no_col = true,
			z = 7,
		},
		{
			at = { 10, 50 },
			dialogue_key = "@enums.dialogue_knot.__light_switch__",
			frame = "light_switch",
			key = "light_switch",
			z = 4,
		},
		{
			at = { 26, 21 },
			frame = "cabinet",
			z = 6,
		},
		{
			at = { 36, 32 },
			frame = "shelf1",
			z = 5,
		},
		{
			at = { 88, 86 },
			frame = "shelf2",
			z = 5,
		},
		{
			at = { 130, 86 },
			frame = "shelf3",
			z = 5,
		},
		{
			at = { 40, 98 },
			frame = "generator",
			is_door_ev = "ev_interact_shed_generator",
			key = "generator",
			z = 4,
		},
		{
			at = { 224, 57 },
			door = true,
			frame = "door_right",
			key = "door_right",
			req_col_dir = 1,
			z = 4,
		},
	},
	lights = {
		pl = {
			lz = 90,
			ls = 190,
			fade = 12,
			fixture_drop = 17,
			pos = {
				{
					x = 114,
					y = 22,
					bulb_quad_w = 5,
					bulb_quad_h = 18,
				},
			},
		},
	},

	sounds = {
		generator_running = "generator_running",
		generator_start = "generator_start",
	},

	scene_config = {
		ambiance_key = "ambiance_shed",
		visibility = "@visibility.shed",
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