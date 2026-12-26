return {
	scene = "outside",
	kind = "@enums.room_kind.exterior",

	bg = { key = "bg_house", container = Enums.resource_bucket.array_images },

	bounds = {
		ground = { height = 48 },
		left = { width = 28, height = 72 },
		right = { width = 52, height = 72 },
	},

	navigation = {
		default_spawn = { 852, 258 },
		entries = {
			["@enums.game_state.Menu"] = { 800, 258 },
		},
		doors = {
			backdoor = { to = "@enums.game_state.StorageRoom", spawn = { 312, 48 } },
			shed = { to = "@enums.game_state.Shed", spawn = { 197, 48 } },
		},
	},

	atmosphere = "outside",


	entities = {
		{
			at = { 781, 273 },
			dialogue = {
				"outside",
				"car",
			},
			frame = "car",
			key = "car",
			not_interactive = true,
			usable_with_item = true,
			z = 4,
		},
		{
			at = { 485, 254 },
			frame = "backdoor",
			interact_box = {
				h = 62,
				w = 10,
				x = 485,
				y = 260,
			},
			is_door_ev = "ev_interact_backdoor",
			key = "backdoor",
			req_col_dir = -1,
			z = 4,
		},
		{
			at = { 351, 221 },
			frame = "frontdoor",
			is_door_ev = "ev_interact_frontdoor",
			key = "frontdoor",
			z = 4,
		},
		{
			at = { 32, 230 },
			frame = "shed",
			interact_box = {
				h = 62,
				w = 36,
				x = 70,
				y = 263,
			},
			key = "shed",
			z = 4,
		},
	},
	scene_config = {
		ambiance_key = "ambiance_outside",
		post_process = {
			"@shaders.ngrading:" .. Enums.ngrading_lut.lut_dusk,
			"@shaders.blur",
			"@shaders.glitch",
		},
		player_caps = { move = true, interact = true, run = true, lighter = true },
	},

	events = {},

	exterior = {
		bg_layers = {
			{ key = "bg_sky", fit = "screen" },
			{ key = "bg_house", layout = "quad_grid", div = 4 },
		},
		colliders = { "ground", "left_bound", "right_bound" },
		triggers = {
			{
				key = "trigger_house_window",
				at = { x = 248, anchor_y = "ground_top", y_offset = -72 },
				size = { 32, 72 },
				mode = Enums.trigger_mode.collide,
				signal = "ev_tutorial_house_window",
			},
			{
				key = "trigger_reach_shed",
				at = { x = 0, anchor_y = "ground_top", y_offset = -72 },
				size = { 24, 72 },
				mode = Enums.trigger_mode.collide,
				signal = "ev_tutorial_reach_shed",
			},
			{
				key = "trigger_car_return",
				at = { x = 744, anchor_y = "ground_top", y_offset = -72 },
				size = { 56, 72 },
				mode = Enums.trigger_mode.collide,
				signal = "ev_tutorial_car_return",
			},
		},
		light_assembles = {
			"pl_car_headlight",
			"sl_car_headlight",
			"pl_backdoor",
			"sl_backdoor",
			"pl_frontdoor",
			"sl_frontdoor",
		},
	},
}