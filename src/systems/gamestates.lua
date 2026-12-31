local GameStatesSystem = Concord.system()

function GameStatesSystem:init(world)
	assert:world(world)
	self.world = world
	self.is_switching = false
end

function GameStatesSystem:switch_state(next_state, dur, delay)
	assert:type(next_state, T_STR)
	assert:type_or_nil(dur, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	if self.is_switching then
		return
	end
	if GameStates.current_id == next_state then
		return
	end

	Log.info("switching state to", next_state)
	self.is_switching = true
	Fade.fade_out(function()
		if GameStates.current_id == Enums.game_state.Splash then
			Save.set_flag("splash_done", true, true)
		end
		GameStates.switch(next_state)
		Log.info("switched state to", next_state)
		self.is_switching = false
	end, dur, delay)
end

function GameStatesSystem:save_game()
	-- local data = self.world:serialize()
	-- Utils.serial.write($_SAVESTATE_FILENAME, data)
end

function GameStatesSystem:load_game()
	-- local data = Utils.serial.read($_SAVESTATE_FILENAME)
	-- self.world:deserialize(data, true)
end

if DEV then
	function GameStatesSystem:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end
		self.debug_show = Slab.BeginWindow("gs", {
			Title = "GameStatesSystem",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})
		if Slab.BeginComboBox("cb_gs", { Selected = self.world.current_id }) then
			for _, v in ipairs(Enums.ordered.game_state) do
				if Slab.TextSelectable(v) then
					self:switch_state(v, 1.5, 0.5)
					break
				end
			end
			Slab.EndComboBox()
		end
		Slab.EndWindow()
	end

	function GameStatesSystem:state_keypressed(key)
	assert:type(key, T_STR)
		if not love.keyboard.isDown("lshift") then
			return
		end
		if key == "0" then
			Fade.set_alpha(0)
		else
			local i = tonumber(key)
			if i and i >= 1 and i <= (#Enums.ordered.game_state - 2) then
				self:switch_state(Enums.ordered.game_state[i + 2], 0)
			end
		end
	end
end

return GameStatesSystem
