local Kitchen = Concord.system()

SceneBootstrap.define_interior_state(Kitchen, Enums.game_state.Kitchen, {
	on_setup = function(self)
		SceneBootstrap.spawn_world_pickup(self.world, {
			item_id = Enums.item_id.hand_crank,
			image_id = "hand_crank",
			x = 290,
			y = 85,
			z = 6,
			event = "ev_pickup_hand_crank",
		})
	end,
})

function Kitchen:ev_pickup_hand_crank(e_player, e_item)
	assert:entity(e_player)
	assert:entity(e_item)
	if not Items.has(Enums.item_id.hand_crank) then
		Items.add(Enums.item_id.hand_crank)
	end
	e_player:remove("within_interactive")
	self.world:emit("start_dialogue", e_player, e_player, "pickup_hand_crank")
	e_item:destroy()
end

return Kitchen