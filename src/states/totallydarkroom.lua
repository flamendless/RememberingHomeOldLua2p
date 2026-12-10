local TotallyDarkRoom = Concord.system()

SceneBootstrap.define_interior_state(TotallyDarkRoom, Enums.game_state.TotallyDarkRoom, {
	on_setup = function(self)
		self.world:emit("set_visibility", true, Data.Visibility.dark_room)
	end,
})

return TotallyDarkRoom