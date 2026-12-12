return {
	scene = "office1",
	kind = "@enums.room_kind.interior",

	bg = { key = "office1", container = Enums.resource_bucket.array_images },

	navigation = {
		default_spawn = { 127, 64 },
		doors = {
			door_right = {
				to = "@enums.game_state.Office2",
				spawn = { 86, 64, "@enums.face_dir.right" },
			},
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
			zones = {},
		},
	},


	entities = {
		{
			at = { 72, 16 },
			frame = "ceiling_light",
			name = "ceiling_light1",
			no_col = true,
			z = 6,
		},
		{
			at = { 226, 16 },
			frame = "ceiling_light",
			name = "ceiling_light2",
			no_col = true,
			z = 6,
		},
		{
			at = { 432, 16 },
			frame = "ceiling_light",
			name = "ceiling_light3",
			no_col = true,
			z = 6,
		},
		{
			at = { 604, 16 },
			frame = "ceiling_light",
			name = "ceiling_light4",
			no_col = true,
			z = 6,
		},
		{
			at = { 25, 109 },
			frame = "office_chair",
			no_col = true,
			z = 4,
		},
		{
			at = { 101, 130 },
			frame = "trash",
			z = 6,
		},
		{
			at = { 41, 108 },
			frame = "desk",
			no_col = true,
			z = 6,
		},
		{
			at = { 350, 72 },
			door = true,
			frame = "main_door",
			no_col = true,
			z = 6,
		},
		{
			at = { 696, 74 },
			door = true,
			frame = "door_right",
			z = 6,
		},
		{
			at = { 146, 56 },
			frame = "glasswindow",
			no_col = true,
			z = 4,
		},
		{
			at = { 476, 56 },
			frame = "glasswindow2",
			no_col = true,
			z = 4,
		},
		{
			at = { 290, 86 },
			frame = "dispenser",
			z = 6,
		},
		{
			at = { 300, 109 },
			frame = "plants",
			name = "plants_left1",
			no_col = true,
			z = 8,
		},
		{
			at = { 320, 109 },
			frame = "plants",
			name = "plants_left2",
			no_col = true,
			z = 8,
		},
		{
			at = { 412, 109 },
			frame = "plants_2",
			name = "plants_right1",
			no_col = true,
			z = 8,
		},
		{
			at = { 432, 109 },
			frame = "plants_2",
			name = "plants_right2",
			no_col = true,
			z = 8,
		},
		{
			at = { 559, 86 },
			frame = "bookshelf",
			z = 6,
		},
		{
			at = { 110, 114 },
			frame = "chairs",
			name = "chairs1",
			no_col = true,
			z = 6,
		},
		{
			at = { 197, 114 },
			frame = "chairs",
			name = "chairs2",
			no_col = true,
			z = 6,
		},
		{
			at = { 466, 114 },
			frame = "chairs",
			name = "chairs3",
			no_col = true,
			z = 6,
		},
		{
			at = { 129, 123 },
			frame = "table",
			name = "table1",
			no_col = true,
			z = 99,
		},
		{
			at = { 216, 123 },
			frame = "table",
			name = "table2",
			no_col = true,
			z = 99,
		},
		{
			at = { 69, 108 },
			frame = "pc",
			z = 7,
		},
		{
			at = { 89, 110 },
			frame = "desk_plant",
			no_col = true,
			z = 8,
		},
	},
	lights = {
		pl = {
			lz = 60,
			ls = 156,
			fade = 8,
			fixture_drop = 19,
			pos = {
				{ x = 123 },
				{ x = 275 },
				{ x = 484 },
				{ x = 657 },
			},
		},
		pc_light = {
			x = 70,
			y = 108,
			z = 3,
			intensity = 6,
			w = 16,
			h = 11,
			rows = 4,
			cols = 4,
		},
	},

	scene_config = {
		ambiance_key = "ambiance_office1",
		post_process = {
			"@shaders.ngrading:" .. Enums.ngrading_lut.lut_dusk,
			"@shaders.film_grain",
			"@shaders.blur",
			"@shaders.dither_gradient",
			"@shaders.glitch",
		},
		scale_bounds = { sx = 1.5 },
		player_caps = { move = true, interact = true, run = true, lighter = true },
	},

	events = {},
}