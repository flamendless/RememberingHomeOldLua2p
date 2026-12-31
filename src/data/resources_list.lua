local ResourcesList = {}

local fnt_common = {
	{ "ui",       "res/fonts/Jamboree.ttf",     32, "default" },
	{ "dialogue", "res/fonts/DigitalDisco.ttf", 32, "default" },
}

local player = {
	{ "sheet_player_idle",        "res/images/player/sheet_player_idle_normal.png" },
	{ "sheet_player_walk",        "res/images/player/sheet_player_walk_normal.png" },
	{ "sheet_player_run",         "res/images/player/sheet_player_run_normal.png" },
	{ "sheet_player_open_door",   "res/images/player/sheet_player_open_door_normal.png" },
	{ "sheet_player_idle_f",      "res/images/player/sheet_player_idle_flashlight.png" },
	{ "sheet_player_walk_f",      "res/images/player/sheet_player_walk_flashlight.png" },
	{ "sheet_player_run_f",       "res/images/player/sheet_player_run_flashlight.png" },
	{ "sheet_player_open_door_f", "res/images/player/sheet_player_open_door_flashlight.png" },
	{ "sheet_player_lighter",      "res/images/player/sheet_player_lighter.png" },
	{ "sheet_player_walk_lighter", "res/images/player/sheet_player_walk_lighter.png" },
	{ "lighter1",                  "res/images/items/lighter1.png" },
	{ "lighter2",                  "res/images/items/lighter2.png" },
	{ "diesel_jug",                "res/images/items/diesel_jug.png" },
	{ "hand_crank",                "res/images/items/hand_crank.png" },
}

local enemy = {
	{ "sheet_enemy_suit_idle",             "res/images/enemy_suit/sheet_enemy_idle.png" },
	{ "sheet_enemy_suit_walk",             "res/images/enemy_suit/sheet_enemy_walk.png" },
	{ "sheet_enemy_suit_lean_back",        "res/images/enemy_suit/sheet_enemy_lean_back.png" },
	{ "sheet_enemy_suit_lean_return_back", "res/images/enemy_suit/sheet_enemy_lean_return_back.png" },
}

local lighter_guides = {
	{ "lighter_guide1", "res/images/tutorial/lighter_guide1.png" },
	{ "lighter_guide2", "res/images/tutorial/lighter_guide2.png" },
	{ "lighter_guide3", "res/images/tutorial/lighter_guide3.png" },
}

local textures = {
	{ "tex_displacement", "res/textures/displacement.png" },
	{ "pause_bg",         "res/textures/pause_bg.png" },
	{ "bayer16",          "res/textures/bayer16.png" },
	{ "pal_hollow",       "res/textures/pal_hollow.png" },
	{ "tex_hand",         "res/textures/sheet_hand.png" },
}

local SHARED_IMAGES = tablex.append(lighter_guides, textures)

local sfx_common = {
	{ "car_door_open",     "res/audio/sfx/car_door_open.ogg" },
	{ "car_door_hit",      "res/audio/sfx/car_door_hit.ogg" },
	{ "trunk_open",        "res/audio/sfx/trunk_open.ogg" },
	{ "light_switch",      "res/audio/sfx/light_switch.ogg" },
	{ "lights_shutdown",   "res/audio/sfx/lights_shutdown.ogg" },
	{ "inventory_invalid", "res/audio/sfx/inventory_invalid.ogg" },
	{ "flashlight_on",     "res/audio/sfx/flashlight_on.ogg" },
	{ "car_power",         "res/audio/sfx/car_power.ogg" },
	{ "generator_running", "res/audio/sfx/generator_running.ogg" },
	{ "lighter_empty",     "res/audio/sfx/lighter_empty.ogg" },
	{ "lighter_click",     "res/audio/sfx/lighter_click.ogg" },
	{ "lighter_spark",     "res/audio/sfx/lighter_spark.ogg" },
	{ "lighter_on",        "res/audio/sfx/lighter_on.ogg" },
	{ "static",            "res/audio/sfx/static.ogg" },
	{ "motion_blur",       "res/audio/sfx/motion_blur.ogg" },
	{ "house_scream",      "res/audio/sfx/house_scream.ogg" },
}

ResourcesList[Enums.game_state.Splash] = {
	[Enums.resource_bucket.images] = {
		{ "flamendless_logo", "res/images/splash/flamendless_logo.png" },
		{ "sheet_wits",       "res/images/splash/sheet_wits.png" },
		{ "tex_displacement", "res/textures/displacement.png" },
		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		{ "tex_hand",         "res/textures/sheet_hand.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "ui",         "res/fonts/Jamboree.ttf",   32,  "default" },
		{ "firefly",    "res/fonts/Firefly.ttf",    172, "default" },
		{ "uncle_type", "res/fonts/uncle_type.ttf", 32 },
	},
}

ResourcesList[Enums.game_state.Menu] = {
	[Enums.resource_bucket.images] = {
		{ "bg_door",     "res/images/menu/bg_door.png" },
		{ "bg_hallway",  "res/images/menu/bg_hallway.png" },
		{ "sheet_desk",  "res/images/menu/sheet_desk.png" },
		{ "sheet_title", "res/images/menu/sheet_title.png" },
		{ "discord",     "res/images/menu/icon_discord.png" },
		{ "twitter",     "res/images/menu/icon_twitter.png" },
		{ "website",     "res/images/menu/icon_website.png" },
		{ "mail",        "res/images/menu/icon_mail.png" },
		{ "btn_back",    "res/images/menu/btn_back.png" },
		{ "keyboard1",   "res/ui/keyboard1.png" },
		{ "keyboard2",   "res/ui/keyboard2.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "menu",        "res/fonts/Jamboree.ttf",     24, "default" },
		{ "about",       "res/fonts/DigitalDisco.ttf", 20 },
		{ "about",       "res/fonts/DigitalDisco.ttf", 64 },
	},
}

ResourcesList[Enums.game_state.Intro] = {
	[Enums.resource_bucket.images] = {
		{ "intro",     "res/images/intro/bg.png" },
		{ "intro_gen", "res/images/intro/bg_gen.png" },
		{ "atlas_intro",       "res/images/atlases/intro.png" },
		{ "sheet_car",         "res/images/intro/sheet_car.png" },
		{ "sheet_car_reflect", "res/images/intro/sheet_car_reflect.png" },
		{ "sheet_splat",       "res/ui/sheet_splat.png" },
		{ "rain_drop_tilted",  "res/images/rain/rain_drop_tilted.png" },
		{ "rain_drop_tilted2", "res/images/rain/rain_drop_tilted2.png" },
		{ "dummy",             "res/textures/dummy.png" },
		{ "atlas_keys",        "res/ui/atlas_keys.png" },
		{ "sheet_title",       "res/images/intro/sheet_title.png" },
		{ "tex_hand",          "res/textures/sheet_hand.png" },
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_afternoon_16", "res/lut/lut_afternoon_16.png" },
		{ "lut_afternoon_64", "res/lut/lut_afternoon_64.png" },
		{ "lut_dusk_16",      "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64",      "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.Outside] = {
	[Enums.resource_bucket.images] = {
		{ "rain_drop",        "res/images/rain/rain_drop.png" },
		{ "rain_drop2",       "res/images/rain/rain_drop2.png" },
		{ "sheet_cloud",      "res/ui/sheet_cloud.png" },
		{ "sheet_splat",      "res/ui/sheet_splat.png" },
		{ "sheet_brush",      "res/ui/sheet_brush.png" },
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },

		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		{ "sign",                 "res/images/tutorial/sign.png" },
		{ "sheet_window_scratch", "res/images/tutorial/sheet_window_scratch.png" },
		unpack(SHARED_IMAGES),
	},
	[Enums.resource_bucket.array_images] = {
		{ "bg_sky",      "res/images/outside/bg_sky.png" },
		{ "bg_sky_gen",  "res/images/outside/bg_sky_gen.png" },
		{ "bg_house",    "res/images/outside/bg_house.png" },
		{ "bg_house_gen", "res/images/outside/bg_house_gen.png" },
		{ "atlas_outside_items", "res/images/atlases/outside.png" },
		{ "firefly",             "res/images/outside/firefly.png" },
		{ "splashes",            "res/images/outside/splashes.png" },
		{ "splashes_low",        "res/images/outside/splashes_low.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.Shed] = {
	[Enums.resource_bucket.images] = {
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },

		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		{ "run_poster", "res/images/tutorial/run_poster.png" },
		unpack(SHARED_IMAGES),
	},
	[Enums.resource_bucket.array_images] = {
		{ "bg_shed",          "res/images/shed/bg_shed.png" },
		{ "bg_shed_gen",      "res/images/shed/bg_shed_gen.png" },
		{ "atlas_shed_items", "res/images/atlases/shed.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.StorageRoom] = {
	[Enums.resource_bucket.images] = {
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },

		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		unpack(SHARED_IMAGES),
	},
	[Enums.resource_bucket.array_images] = {
		{ "storage_room",     "res/images/storage_room/storage_room.png" },
		{ "storage_room_gen", "res/images/storage_room/storage_room_gen.png" },
		{ "atlas_storage_room_items", "res/images/atlases/storage_room.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.UtilityRoom] = {
	[Enums.resource_bucket.images] = {
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },

		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		unpack(SHARED_IMAGES),
	},
	[Enums.resource_bucket.array_images] = {
		{ "utility_room",     "res/images/utility_room/utility_room.png" },
		{ "utility_room_gen", "res/images/utility_room/utility_room_gen.png" },
		{ "atlas_utility_room_items", "res/images/atlases/utility_room.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},

	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.Kitchen] = {
	[Enums.resource_bucket.images] = {
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },

		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		unpack(SHARED_IMAGES),
	},
	[Enums.resource_bucket.array_images] = {
		{ "kitchen",     "res/images/kitchen/kitchen.png" },
		{ "kitchen_gen", "res/images/kitchen/kitchen_gen.png" },
		{ "atlas_kitchen_items", "res/images/atlases/kitchen.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.LivingRoom] = {
	[Enums.resource_bucket.images] = {
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },

		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		unpack(SHARED_IMAGES),
	},
	[Enums.resource_bucket.array_images] = {
		{ "living_room",     "res/images/living_room/living_room.png" },
		{ "living_room_gen", "res/images/living_room/living_room_gen.png" },
		{ "atlas_living_room_items", "res/images/atlases/living_room.png" },
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}
ResourcesList[Enums.game_state.LivingRoom][Enums.resource_bucket.array_images] = tablex.append(
	ResourcesList[Enums.game_state.LivingRoom][Enums.resource_bucket.array_images],
	player
)
ResourcesList[Enums.game_state.LivingRoom][Enums.resource_bucket.array_images] = tablex.append(
	ResourcesList[Enums.game_state.LivingRoom][Enums.resource_bucket.array_images],
	enemy
)

ResourcesList[Enums.game_state.Office1] = {
	[Enums.resource_bucket.images] = {
		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		unpack(textures),
	},
	[Enums.resource_bucket.array_images] = {
		{ "office1",     "res/images/office1/office1.png" },
		{ "office1_gen", "res/images/office1/office1_gen.png" },
		{ "atlas_office1_items", "res/images/atlases/office1.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.Office2] = {
	[Enums.resource_bucket.images] = {
		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		unpack(textures),
		{ "vignette_part",    "res/textures/vignette_part.png" },
	},
	[Enums.resource_bucket.array_images] = {
		{ "office2",     "res/images/office2/office2.png" },
		{ "office2_gen", "res/images/office2/office2_gen.png" },
		{ "atlas_office2_items", "res/images/atlases/office2.png" },
		unpack(player),
	},
	[Enums.resource_bucket.image_data] = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	[Enums.resource_bucket.fonts] = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
	[Enums.resource_bucket.sources] = sfx_common,
}

ResourcesList[Enums.game_state.TotallyDarkRoom] = ResourcesList[Enums.game_state.LivingRoom]

if DEV then
	local sfx_ids = {}
	for _, row in ipairs(sfx_common) do
		sfx_ids[row[1]] = true
	end
	for sfx_id in pairs(Enums.sfx) do
		assert(sfx_ids[sfx_id], "sfx_common missing Enums.sfx." .. sfx_id)
	end
end

return ResourcesList
