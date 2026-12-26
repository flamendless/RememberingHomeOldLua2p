local Flashlight = Concord.system({
	pool = { "id", "light_id", "point_light", "pos", "diffuse", "flashlight" },
	pool_flashlight = { "id", "flashlight_light" },
	pool_player = { "player_controller", "body", "collider" },
})

local X_BALANCER = 4
local END_LIGHT_CLOSENESS = 0.8 --how close should end light be to the start light
local MIN_LIGHT_POWER = 48
local CONSUMPTION_RATE_DEFAULT = 0.1
local consumption_rate = CONSUMPTION_RATE_DEFAULT

local function flashlight_is_off(e)
	if e:has("light_disabled") then
		return true
	end
	if e:has("light_ramp") then
		local ramp = e:get("light_ramp")
		if ramp.active and ramp.to_on then
			return true
		end
	end
	return false
end

function Flashlight:init(world)
	self.world = world
	self.player = nil

	self.pool.onAdded = function(pool, e)
		assert:equal(self.flashlight, nil, "Flashlight was already added")

		self.flashlight = e
		e:give("d_light_flicker", 0.5, 0.75, 0.25)
			:give("on_d_light_flicker_during", "flicker_sync", 0, self.flashlight, self.pool_flashlight)
			:give("d_light_flicker_repeat", -1, 7)
			:give("d_light_flicker_sure_on_after")
	end

	self.pool_player.onAdded = function(pool, e)
		assert:equal(self.player, nil, "Player was already added")
		self.player = e
		self:create_flashlight()
	end
end

function Flashlight:create_flashlight()
	Concord.entity(self.world):assemble(
		Assemblages.Light.fl_spot,
		self.player,
		Animation.get_sync_data("flashlight")
	)
	:give("battery", 100)
	:give("battery_state", Enums.battery_state.full)
	:give("light_group", Enums.light_group.player_flashlight)

	self.start_l = Concord.entity(self.world):assemble(Assemblages.Light.fl_start)
		:give("light_group", Enums.light_group.player_flashlight)
	self.end_l = Concord.entity(self.world):assemble(Assemblages.Light.fl_end)
		:give("light_group", Enums.light_group.player_flashlight)
	table.insert(self.pool_flashlight, self.start_l)
	table.insert(self.pool_flashlight, self.end_l)
end

function Flashlight:update(dt)
	assert:type(dt, T_NUM)
	if self.flashlight == nil or self.player == nil then
		return
	end

	self:update_flashlight_pos()

	if not self.flashlight:has("light_disabled") then
		self:update_battery(dt)
	end

	if Inputs.released(Enums.input.flashlight) then
		local pl = self.start_l:get("point_light")
		if flashlight_is_off(self.flashlight) then
			self.world:emit("set_light_enabled", self.flashlight, true)
			self.world:emit("set_light_enabled", self.end_l, true)
			pl.value = pl.orig_value
		else
			self.world:emit("set_light_enabled", self.flashlight, false)
			self.world:emit("set_light_enabled", self.end_l, false)
			pl.value = MIN_LIGHT_POWER
		end
	end

	self.world:emit("update_light_dir", self.flashlight)
	self.world:emit("update_light_pos", self.flashlight)
	self.world:emit("update_light_pos", self.start_l)
	self.world:emit("update_light_pos", self.end_l)
end

function Flashlight:update_flashlight_pos()
	local body = self.player:get("body")
	local p_pos = self.player:get("pos")
	local col = self.player:get("collider")
	local offset = self.player:get("fl_spawn_offset")
	local f_pos = self.flashlight:get("pos")
	local ldir = self.flashlight:get("light_dir")
	local fd = ldir.value

	local bx = p_pos.x + col.w_h
	local by = p_pos.y + col.h_h
	ldir.value[2] = offset.dy
	fd[1] = ldir.orig_value[1] * body.dir
	f_pos.x = bx + offset.x * fd[1]

	if body.dir == 1 then
		f_pos.x = f_pos.x + X_BALANCER
	end

	f_pos.y = by + offset.y

	local s_pos = self.start_l:get("pos")
	s_pos.x = f_pos.x
	s_pos.y = f_pos.y

	local strength = self.flashlight:get("point_light").value
	local e_pos = self.end_l:get("pos")
	e_pos.x = f_pos.x + strength * fd[1] * fd[4] * END_LIGHT_CLOSENESS
	e_pos.y = f_pos.y
end

function Flashlight:update_battery(dt)
	assert:type(dt, T_NUM)
	if not self.flashlight then
		return
	end
	if not self.flashlight:has("battery") then
		return
	end
	local battery = self.flashlight:get("battery")
	local bs = self.flashlight:get("battery_state")
	if bs.value == Enums.battery_state.empty then
		return
	end

	local f_pl = self.flashlight:get("point_light")
	if f_pl.value <= 0 then
		bs:set(Enums.battery_state.empty)
		self.world:emit("set_light_enabled", self.flashlight, false)
		self.flashlight:remove("battery"):remove("d_light_flicker")
		self.world:emit("set_light_enabled", self.end_l, false)
		self.start_l:give("point_light", MIN_LIGHT_POWER)
		return
	end

	local ramp = self.flashlight:get("light_ramp")
	if ramp and ramp.active then
		return
	end

	battery.pct = battery.pct - dt * consumption_rate
	f_pl.value = f_pl.orig_value * battery.pct / 100

	local flicker = self.flashlight:get("d_light_flicker")
	local f_repeat = self.flashlight:get("d_light_flicker_repeat")
	if bs.value == Enums.battery_state.full and battery.pct <= 50 then
		bs:set(Enums.battery_state.low)
		flicker.during = 0.5
		flicker.on_chance = 0.65
		flicker.off_chance = 0.35
		f_repeat.delay = 2
	elseif bs.value == Enums.battery_state.low and battery.pct <= 25 then
		bs:set(Enums.battery_state.critical)
		flicker.during = 0.3
		flicker.on_chance = 0.5
		flicker.off_chance = 0.5
		f_repeat.delay = 1.25
	end
end

if DEV then
	local _
	local flags = {
		pos = true,
	}

	function Flashlight:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end
		self.debug_show = Slab.BeginWindow("fl", {
			Title = "Flashlight",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})
		if Slab.CheckBox(flags.pos, "draw", { Id = "flashlight.draw" }) then
			flags.pos = not flags.pos
		end

		local battery
		if self.flashlight and self.flashlight:has("battery") then
			battery = self.flashlight:get("battery")
		end
		if battery then
			Slab.Text("state: " .. self.flashlight:get("battery_state").value)
			UIWrapper.edit_range("battery", battery.pct, 0, 100)
			consumption_rate, _, _ = UIWrapper.edit_range("consumption rate", consumption_rate, 0, 10)
			local pl = self.flashlight:get("point_light")
			UIWrapper.edit_range("power", pl.value, 0, pl.orig_value)

			local p_pos = self.player:get("pos")
			local col = self.player:get("collider")
			local offset = self.player:get("fl_spawn_offset")
			local ldir = self.flashlight:get("light_dir")
			local fd = ldir.value
			local bx = p_pos.x + col.w_h
			local by = p_pos.y + col.h_h
			local fx = bx + offset.x * fd[1]
			local fy = by + offset.y
			UIWrapper.edit_number("x", fx, true)
			UIWrapper.edit_number("y", fy, true)

		end
		Slab.EndWindow()
	end

	function Flashlight:debug_draw()
		if not flags.pos then
			return
		end

		local body = self.player:get("body")
		local p_pos = self.player:get("pos")
		local col = self.player:get("collider")
		local offset = self.player:get("fl_spawn_offset")
		local ldir = self.flashlight:get("light_dir")
		local fd = ldir.value
		local bx = p_pos.x + col.w_h
		local by = p_pos.y + col.h_h
		local fx = bx + offset.x * fd[1]
		local fy = by + offset.y

		if body.dir == 1 then
			fx = fx + X_BALANCER
		end

		love.graphics.setColor(1, 0, 0, 1)
		love.graphics.circle(Enums.mode.fill, fx, fy, 2)

		local e_pos = self.end_l:get("pos")
		love.graphics.setColor(1, 0, 0, 1)
		love.graphics.circle(Enums.mode.fill, e_pos.x, e_pos.y, 2)
	end
end

return Flashlight
