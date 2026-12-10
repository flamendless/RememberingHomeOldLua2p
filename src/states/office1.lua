local Office1 = Concord.system()

SceneBootstrap.define_interior_state(Office1, Enums.game_state.Office1, {
	on_setup = function(self)
		for _, v in pairs(Assemblages.Office1.glows) do
			v(self.world)
		end
	end,
	on_player = function(self, e_player)
		self.e_player = e_player
	end,
})

return Office1