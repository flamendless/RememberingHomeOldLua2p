local Dialogues = {}

--TODO: Move this
Log.debug("TODO:", "Move this")
-- local Speakers = {
-- 	narrator = "narrator",
-- 	player = "player",
-- }

Dialogues.items = {
	start = {},
	fin = {},
	no_batteries = {
		"Batteries ran out of juice",
	},
}

local common = {
	-- item_without = {
	-- 	"there is nothing to use this item with",
	-- },
	-- cant_search_yet = {
	-- 	"I don't need any of these for now",
	-- },
	locked_door = {
		LoveInk.Helpers.text("It's locked..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	[Enums.dialogue_knot.__light_switch_on__] = {
		LoveInk.Helpers.text("Let there be light..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	[Enums.dialogue_knot.__light_switch_off__] = {
		LoveInk.Helpers.text("Lights out..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	[Enums.dialogue_knot.__light_switch_on_min__] = {
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	[Enums.dialogue_knot.__light_switch_off_min__] = {
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	[Enums.dialogue_knot.__light_switch_no_power__] = {
		LoveInk.Helpers.text("Nothing. Power's still out."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	pickup_diesel_jug = {
		LoveInk.Helpers.text("An old jug of something..."),
		LoveInk.Helpers.text("..."),
		LoveInk.Helpers.text("Some like this smell..."),
		LoveInk.Helpers.text("I don't..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	pickup_hand_crank = {
		LoveInk.Helpers.text("Kind of rusty..."),
		LoveInk.Helpers.text("..."),
		LoveInk.Helpers.text("Looks like a weapon but too short."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
}

Dialogues.utility_room = {
	start = {},
	fin = {},
	washing_machine = {
		"a washing machine",
		"it's too late to do the laundry",
	},
	basket = {
		"a basket for used clothes",
		"but there's also trash",
	},
	electrical_box = {
		"an electrical junction box",
	},
	shelf = {
		"shelf for various items",
		"I seriously need to get this organized",
	},
}

Dialogues.storage_room = {
	start = {},
	fin = {},

	shelf = {
		"A shelf for storage",
		choices = {
			{
				"search",
				"boxes and boxes of old paperworks from past cases",
				"worn out and dirty clothes",
				"various equipments and tools",
				"__search_shelf",
			},
			{ "nothing" },
		},
	},

	filing_cabinet = {
		"A sturdy filing cabinet",
		choices = {
			{
				"open",
				choices = {
					{ "first",  "spools of wires and cables", "taken from old electronics" },
					{ "second", "tapes, used pens, markers,", "screws, nails, and so on" },
					{
						"third",
						"__check_drawer_key",
						no_key_yet = {
							"it's locked. I need a key",
						},
					},
					{ "fourth", "Folders and envelopes of more materials from cases" },
				},
			},
			{ "nothing" },
		},
	},
	table = {},
}

Dialogues.kitchen = {
	start = {},
	fin = {},
	ref = {
		"A refrigerator",
	},
	light_switch = {
		"which switch to toggle?",
		choices = {
			{ "top",    "_toggle_light_switch" },
			{ "bottom", "_toggle_light_switch" },
			{ "nothing" },
		},
	},
}

Dialogues.outside = {
	start = {},
	car_doors = {
		LoveInk.Helpers.text("Handle is a little bit stuck..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	car_doors2 = {
		LoveInk.Helpers.text("Just a little bit more..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	car_doors3 = {
		LoveInk.Helpers.text("There!"),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	car_wait = {
		LoveInk.Helpers.text("I'll check first..."),
		LoveInk.Helpers.text("Wait here and try to fix the radio..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	car_wait2 = {
		LoveInk.Helpers.text("..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	car_headlights = {
		LoveInk.Helpers.text("Headlights busted..."),
		LoveInk.Helpers.text("Doe might have gutted out the trunk..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	car_trunk = {
		LoveInk.Helpers.text("There's a few items here..."),
		LoveInk.Helpers.divert("car_flashlight"),
	},
	car_flashlight = {
		LoveInk.Helpers.choice("Take the lighter?", {
			{ "yes", divert = "car_run_to_house" },
			{ "no",  divert = "car_flashlight_prompt" },
		}),
	},
	car_flashlight_prompt = {
		LoveInk.Helpers.text("It's getting dark..."),
		LoveInk.Helpers.text("Might need it later..."),
		LoveInk.Helpers.divert("car_flashlight"),
	},
	car_run_to_house = {
		LoveInk.Helpers.text("I should check the shed again..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	shed_need_car = {
		LoveInk.Helpers.text("It's going to get dark soon..."),
		LoveInk.Helpers.text("I must get my things from the car"),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	shed = {
		LoveInk.Helpers.text("Worn down..."),
		LoveInk.Helpers.text("Odd..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	shed2 = {
		LoveInk.Helpers.text("Something came from the house..."),
		LoveInk.Helpers.text("I should check it..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	fin = {},
}

Dialogues.shed = {
	start = {},
	fin = {},
	shed_interior = {
		LoveInk.Helpers.text("It's too dark in here..."),
		LoveInk.Helpers.text("Good thing I brought my pal..."),
		LoveInk.Helpers.text("..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	shed_interior_lit = {
		LoveInk.Helpers.text("Careful... walking with it lit might blow the flame out."),
		LoveInk.Helpers.text("Power's out in the house too."),
		LoveInk.Helpers.text("Let me check the old generator in here."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	generator_inspect = {
		LoveInk.Helpers.text("A generator..."),
		LoveInk.Helpers.text("I could get this running..."),
		LoveInk.Helpers.text("But something's missing."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	generator_has_diesel = {
		LoveInk.Helpers.text("It has juice now."),
		LoveInk.Helpers.text("I need something to get this started."),
		LoveInk.Helpers.choice(nil, {
			{ "start",   divert = "generator_start_fail" },
			{ "dismiss", divert = Enums.dialogue_knot.fin },
		}),
	},
	generator_has_crank = {
		LoveInk.Helpers.text("I can get this running now."),
		LoveInk.Helpers.choice(nil, {
			{ "start",   divert = "generator_start_fail" },
			{ "dismiss", divert = Enums.dialogue_knot.fin },
		}),
	},
	generator_has_both = {
		LoveInk.Helpers.text("Looks all good now."),
		LoveInk.Helpers.choice(nil, {
			{ "start",   divert = "generator_start_success" },
			{ "dismiss", divert = Enums.dialogue_knot.fin },
		}),
	},
	generator_missing_parts = {
		LoveInk.Helpers.text("Still dead. I need diesel and a hand crank."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	generator_start_fail = {
		LoveInk.Helpers.text("It has no juice to work with."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	generator_start_success = {
		LoveInk.Helpers.text("Looks like power is on now..."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	generator_running = {
		LoveInk.Helpers.text("The generator's humming along."),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
}

Dialogues.office2 = {
	start = {},
	test = {
		LoveInk.Helpers.text("Test from LoveInk"),
		LoveInk.Helpers.choice("check shelf?", {
			{ "yes",       divert = Enums.dialogue_knot.fin },
			{ "im scared", divert = "test" },
		}),
		LoveInk.Helpers.divert(Enums.dialogue_knot.fin),
	},
	fin = {},
}

for k, _ in pairs(Dialogues) do
	for k2, v2 in pairs(common) do
		Dialogues[k][k2] = v2
	end
end

if DEV then
	for k, v in pairs(Dialogues) do
		assert(v.start, "make sure it has start node for dialogue " .. k)
		assert(v.fin, "make sure it has fin node for dialogue " .. k)

		for id, subt in pairs(v) do
			for _, d in ipairs(subt) do
				if d.type == "choice" then
					assert(#d.options == 2, "enforce 2 options for choice " .. id .. " of dialogue " .. k)
				end
			end
		end
	end
end

return Dialogues
