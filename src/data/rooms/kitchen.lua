return {
	scene = "kitchen",
	kind = "@enums.room_kind.interior",

	bg = {
		key = "kitchen",
		container = Enums.resource_bucket.array_images,
	},

	navigation = {
		default_spawn = { 443, 64 },
		doors = {
			utility_door = {
				to = "@enums.game_state.UtilityRoom",
				spawn = { 16, 48, "@enums.face_dir.right" },
			},
			right_door = {
				to = "@enums.game_state.StorageRoom",
				spawn = { 16, 48, "@enums.face_dir.right" },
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
			zones = {
				mid = { bottom_y = 49 },
			},
		},
	},


	entities = {
		{
			at = { 348, 67 },
			dialogue = {
				"kitchen",
				"ref",
			},
			frame = "ref",
			z = 5,
		},
		{
			at = { 16, 63 },
			door = true,
			frame = "left_door",
			req_col_dir = -1,
		},
		{
			at = { 396, 60 },
			door = true,
			frame = "utility_door",
			z = 5,
		},
		{
			at = { 463, 63 },
			door = true,
			frame = "right_door",
			req_col_dir = 1,
		},
		{
			at = { 48, 72 },
			dialogue = {
				"kitchen",
				"light_switch",
			},
			frame = "light_switch",
		},
		{
			at = { 64, 21 },
			frame = "light1",
			name = "light_left",
			no_col = true,
		},
		{
			at = { 360, 21 },
			frame = "light1",
			name = "light_right",
			no_col = true,
		},
		{
			at = { 180, 21 },
			frame = "light2",
			name = "light_mid",
			no_col = true,
			z = 6,
		},
		{
			at = { 164, 95 },
			frame = "table",
			no_col = true,
			z = 10,
		},
		{
			at = { 172, 102 },
			frame = "stool",
			name = "stool1",
			no_col = true,
			z = 11,
		},
		{
			at = { 202, 102 },
			frame = "stool",
			name = "stool2",
			no_col = true,
			z = 11,
		},
		{
			at = { 232, 102 },
			frame = "stool",
			name = "stool3",
			no_col = true,
			z = 11,
		},
		{
			at = { 76, 75 },
			frame = "tiles",
			no_col = true,
			z = 1,
		},
		{
			at = { 187, 72 },
			frame = "outlet",
			no_col = true,
			z = 5,
		},
		{
			at = { 232, 92 },
			frame = "stove",
			no_col = true,
			z = 3,
		},
		{
			at = { 132, 87 },
			frame = "sink",
			no_col = true,
			z = 3,
		},
		{
			at = { 64, 94 },
			frame = "b_cabinet_open1",
			z = 5,
		},
		{
			at = { 138, 98 },
			frame = "b_connector",
			no_col = true,
			z = 3,
		},
		{
			at = { 158, 98 },
			frame = "b_cabinet_single1",
			no_col = true,
			z = 3,
		},
		{
			at = { 212, 98 },
			frame = "b_cabinet_single2",
			no_col = true,
			z = 3,
		},
		{
			at = { 264, 98 },
			frame = "b_cabinet_open2",
			z = 5,
		},
		{
			at = { 66, 33 },
			frame = "t_cabinet_open",
			no_col = true,
			z = 5,
		},
		{
			at = { 122, 32 },
			frame = "t_cabinet_long",
			no_col = true,
			z = 5,
		},
		{
			at = { 216, 32 },
			frame = "t_cabinet_multi",
			no_col = true,
			z = 5,
		},
		{
			at = { 272, 32 },
			frame = "t_cabinet_single1",
			no_col = true,
			z = 5,
		},
		{
			at = { 316, 33 },
			frame = "t_cabinet_right",
			no_col = true,
			z = 5,
		},
	},
	lights = {
		pl = {
			lz = 48,
			ls = 128,
			fade = 6,
			fixture_drop = 6,
			pos = {
				{ x = 86, fixture_drop = 5 },
				{ x = 386 },
			},
		},
		pl_mid = {
			lz = 7,
			ls = 128,
			fade = 6,
			zone = "mid",
			fixture_drop = 8,
			pos = {
				{ x = 184 },
				{ x = 215 },
				{ x = 242 },
			},
		},
	},

	scene_config = {
		bgm = "scene_bgm_test",
		ambiance_key = "ambiance_kitchen",
		post_process = {
			"@shaders.ngrading:" .. Enums.ngrading_lut.lut_dusk,
			"@shaders.film_grain",
			"@shaders.blur",
			"@shaders.glitch",
		},
		player_caps = { move = true, interact = true, run = true, lighter = true },
	},

	events = {},
}