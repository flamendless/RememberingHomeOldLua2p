local Office2 = Concord.system()

SceneBootstrap.define_interior_state(Office2, Enums.game_state.Office2, {
	on_player = function(self, e_player)
		self.e_player = e_player
		self.world:emit("on_toggle_equip_flashlight")
	end,
})

return Office2