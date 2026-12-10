local LivingRoom = Concord.system()

SceneBootstrap.define_interior_state(LivingRoom, Enums.game_state.LivingRoom, {
	on_player = function(self, e_player)
		local pos = e_player:get("pos")
		self.world:emit("spawn_enemy", Enums.enemy_type.suit, pos.x - 96, pos.y, e_player)
	end,
})

return LivingRoom