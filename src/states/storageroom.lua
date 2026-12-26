local StorageRoom = Concord.system()

SceneBootstrap.define_interior_state(StorageRoom, Enums.game_state.StorageRoom, {
	on_setup = function(self)
		SceneBootstrap.spawn_world_pickup(self.world, {
			item_id = Enums.item_id.diesel_jug,
			image_id = "diesel_jug",
			x = 244,
			y = 93,
			z = 6,
			event = "ev_pickup_diesel_jug",
		})
	end,
	on_player = function(self, e_player)
		self.e_player = e_player
	end,
	after_init = function(self)
		if not DEV then
			return
		end
		-- TODO: (Brandon) set ants start and end pos based on room?
		Log.debug("TODO:", "(Brandon) set ants start and end pos based on room?")
		local storage_fly_motion = {
			max_speed = 200,
			max_speed_var = 50,
			sharp_impulse = 300,
			initial_vel = 7,
			pull_radius_min = 2,
			pull_radius_max = 4,
		}
		local opts = {
			scatter_away_from = {
				self.e_player,
				love.math.random(16, 32),
				love.math.random(48, 72),
			},
		}
		self.world:emit("generate_ants", 64, vec2(64, 32), vec2(56, 4), true, 32, opts)
		self.world:emit("generate_ants", 64, vec2(88, 102), vec2(108, 4), true, 32, opts)
		self.world:emit("generate_flies_for_room_lights", Enums.game_state.StorageRoom, storage_fly_motion)

		self.world:__flush()
		self.world:emit("move_ants")
	end,
})

function StorageRoom:search_shelf(e, dialogues_t)
	assert:entity(e)
	local can_search = false
	if not can_search then
		local t = tablex.copy(Dialogues.get("common", "cant_search_yet"))
		self.world:emit("spawn_dialogue_ex", t)
	else
		TODO("get item")
	end
end

function StorageRoom:ev_pickup_diesel_jug(e_player, e_item)
	assert:entity(e_player)
	assert:entity(e_item)
	if not Items.has(Enums.item_id.diesel_jug) then
		Items.add(Enums.item_id.diesel_jug)
	end
	e_player:remove("within_interactive")
	self.world:emit("start_dialogue", e_player, e_player, "pickup_diesel_jug")
	e_item:destroy()
end

function StorageRoom:check_drawer_key(e, dialogues_t)
	assert:entity(e)
	local has_key = Items.has(Enums.item_id.storage_room_drawer_key)
	if not has_key then
		local t = tablex.copy(dialogues_t.no_key_yet)
		self.world:emit("spawn_dialogue_ex", t)
	else
		TODO("open and get item")
	end
end

return StorageRoom