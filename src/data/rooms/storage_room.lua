return {
	scene = "storage_room",
	kind = "@enums.room_kind.interior",

	bg = { key = "storage_room", container = Enums.resource_bucket.array_images },

	navigation = {
		default_spawn = { 312, 48 },
		doors = {
			right_door = { to = "@enums.game_state.Outside", spawn = { 446, 258 } },
			left_door = { to = "@enums.game_state.Kitchen", spawn = { 443, 64 } },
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
			at = { 16, 31 },
			door = true,
			frame = "left_door",
			req_col_dir = -1,
			z = 4,
		},
		{
			at = { 332, 47 },
			door = true,
			frame = "right_door",
			req_col_dir = 1,
			z = 4,
		},
		{
			at = { 64, 48 },
			dialogue_key = "@enums.dialogue_knot.__light_switch__",
			frame = "light_switch",
		},
		{
			at = { 97, 42 },
			frame = "ladder",
			no_col = true,
			z = 4,
		},
		{
			at = { 208, 52 },
			dialogue = {
				"storage_room",
				"shelf",
			},
			frame = "shelf",
			z = 6,
		},
		{
			at = { 309, 42 },
			frame = "shelf_side",
			no_col = true,
			z = 3,
		},
		{
			at = { 102, 72 },
			dialogue = {
				"storage_room",
				"table",
			},
			frame = "table",
			z = 6,
		},
		{
			at = { 107, 91 },
			frame = "tires",
			z = 5,
		},
		{
			at = { 180, 68 },
			dialogue = {
				"storage_room",
				"filing_cabinet",
			},
			frame = "filing_cabinet",
			z = 6,
		},
		{
			at = { 76, 90 },
			frame = "barrell",
			no_col = true,
			z = 5,
		},
		{
			at = { 142, 90 },
			frame = "barrell",
			name = "barrell2",
			no_col = true,
			z = 4,
		},
		{
			at = { 264, 90 },
			frame = "barrell",
			name = "barrell3",
			no_col = true,
			z = 4,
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
		ambiance_key = "ambiance_storage_room",
		post_process = {
			"@shaders.ngrading:" .. Enums.ngrading_lut.lut_dusk,
			"@shaders.film_grain",
			"@shaders.blur",
			"@shaders.glitch",
		},
		player_caps = { move = true, interact = true, run = true },
	},

	events = {
		ceiling_emitters = {
			{
				key = "ceiling_main",
				x = 48,
				w = 320,
				dust = {
					direction = math.pi / 2,
					strength = 0.9,
					size = 1.0,
				},
				on_walk = { chance = 0.25 },
			},
		},
		ambient = {
			enabled = true,
			interval = { min = 12, max = 30 },
			events = {
				{ type = "lightning", weight = 1, opts = {} },
				{ type = "sound", weight = 2, opts = { source = "static", volume = 0.3, on_player = true } },
				{ type = "dust_ceiling", weight = 3, opts = { key = "ceiling_main" } },
				{
					type = "light_wind_pass",
					weight = 2,
					opts = {
						direction = Enums.face_dir.left,
						mode = Enums.light_wind_mode.flicker,
						stagger = 0.08,
					},
				},
			},
		},
		sequence = {
			once = true,
			save_key = "storage_intro",
			steps = {
				{ delay = 2.0, type = "sound", opts = { source = "static", volume = 0.25, on_player = true } },
				{ delay = 0.5, type = "dust_ceiling", opts = { key = "ceiling_main" } },
				{ delay = 1.5, type = "lightning", opts = {} },
				{
					delay = 3.0,
					type = "light_wind_pass",
					opts = {
						direction = Enums.face_dir.right,
						mode = Enums.light_wind_mode.flicker,
						stagger = 0.06,
					},
				},
			},
		},
	},
}