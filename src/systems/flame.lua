local Flame = Concord.system({
	pool = { "flame", "point_light", "pos", "diffuse" },
})

local HEALTH_FLICKER_MIN = 3
local HEALTH_FLICKER_MAX = 7
local HEALTH_FLICKER_DURATION_MIN = 0.1
local HEALTH_FLICKER_DURATION_MAX = 0.25
local STRENGTH_MIN_RATIO = 0.5
local SPARK_BRIGHTNESS = 2.5
local SHRINK_STRENGTH_MULT = 0.4

function Flame:init(world)
	assert:world(world)
	self.world = world
end

function Flame:is_lit(e)
	assert:entity(e)
	if e:has("flame_suppressed") then
		return false
	end
	local instability = e:get("flame_instability")
	if instability and instability.out_timer > 0 then
		return false
	end
	local flame_windable = e:get("flame_windable")
	if flame_windable and flame_windable.extinguished then
		return false
	end
	local flame_health = e:get("flame_health")
	if flame_health and flame_health.health <= 0 then
		return false
	end
	return true
end

function Flame:health_strength_ratio(flame_health)
	local ratio = flame_health.health / flame_health.max_health
	local t = math.sqrt(ratio)
	return ratio, STRENGTH_MIN_RATIO + (1 - STRENGTH_MIN_RATIO) * t
end

function Flame:resolve_fuel_tier(fuel_tiers, ratio)
	for i, tier in ipairs(fuel_tiers.tiers) do
		if ratio >= tier.min_ratio then
			fuel_tiers.tier_index = i
			return tier
		end
	end
	fuel_tiers.tier_index = #fuel_tiers.tiers
	return fuel_tiers.tiers[#fuel_tiers.tiers]
end

function Flame:trigger_health_flicker(e)
	assert:entity(e)
	local flicker = e:get("flame_flicker")
	if not flicker then
		return
	end
	flicker.flicker_timer = HEALTH_FLICKER_DURATION_MIN
		+ love.math.random() * (HEALTH_FLICKER_DURATION_MAX - HEALTH_FLICKER_DURATION_MIN)
	flicker.next_threshold = love.math.random(HEALTH_FLICKER_MIN, HEALTH_FLICKER_MAX)
end

function Flame:consume_health_flicker(e, health_lost)
	assert:entity(e)
	if health_lost <= 0 or not e:has("flame_flicker") then
		return
	end

	local flicker = e:get("flame_flicker")
	flicker.since_flicker = flicker.since_flicker + health_lost
	while flicker.since_flicker >= flicker.next_threshold do
		flicker.since_flicker = flicker.since_flicker - flicker.next_threshold
		self:trigger_health_flicker(e)
	end
end

function Flame:update_frame_flicker(e)
	assert:entity(e)
	local ff = e:get("flame_frame_flicker")
	if not ff then
		return
	end

	local e_source = self.world:getEntityByKey(ff.anim_key)
	if not e_source or not e_source:has("animation") then
		ff.light_mult = 1
		return
	end

	local obj = e_source:get("animation").obj
	local frame = math.floor(obj.anim8.position)
	ff.light_mult = ff.frame_mults[frame] or 1
end

function Flame:update_flame_strength(e)
	assert:entity(e)
	if e:has("light_ramp") and e:get("light_ramp").active then
		return
	end
	local pl = e:get("point_light")
	local diffuse = e:get("diffuse")
	local color_ratio = 1
	local strength_ratio = 1
	local tier_color = nil

	local flame_health = e:get("flame_health")
	local fuel_tiers = e:get("flame_fuel_tiers")
	if fuel_tiers and flame_health then
		local ratio = flame_health.health / flame_health.max_health
		local tier = self:resolve_fuel_tier(fuel_tiers, ratio)
		strength_ratio = tier.strength_cap or 1
		tier_color = tier.color
	else
		if flame_health then
			color_ratio, strength_ratio = self:health_strength_ratio(flame_health)
		end
	end

	pl.value = pl.orig_value * strength_ratio

	local frame_flicker = e:get("flame_frame_flicker")
	if frame_flicker then
		self:update_frame_flicker(e)
		if self:is_lit(e) then
			pl.value = pl.value * frame_flicker.light_mult
		end
	end

	local instability = e:get("flame_instability")
	if instability then
		if instability.shrink_timer > 0 then
			pl.value = pl.value * SHRINK_STRENGTH_MULT
		end
		if instability.spark_timer > 0 then
			pl.value = pl.value * SPARK_BRIGHTNESS
		end
	end

	local windable = e:get("flame_windable")
	local flicker = e:get("flame_flicker")
	local wind_flicker = false
	if windable and windable.flicker_timer > 0 then
		wind_flicker = true
	end
	local health_flicker = false
	if flicker and flicker.flicker_timer > 0 and not frame_flicker then
		health_flicker = true
	end
	if wind_flicker or health_flicker then
		pl.value = pl.value * (0.55 + love.math.random() * 0.45)
	end

	if tier_color then
		diffuse.value[1] = tier_color[1]
		diffuse.value[2] = tier_color[2]
		diffuse.value[3] = tier_color[3]
		if instability and instability.spark_timer > 0 then
			diffuse.value[1] = tier_color[1] * SPARK_BRIGHTNESS
			diffuse.value[2] = tier_color[2] * SPARK_BRIGHTNESS
			diffuse.value[3] = tier_color[3] * SPARK_BRIGHTNESS
		end
	else
		local orig = diffuse.orig_value
		local min_r = orig[1] * 0.3
		local min_g = orig[2] * 0.15
		local min_b = orig[3] * 0.05
		diffuse.value[1] = min_r + (orig[1] - min_r) * color_ratio
		diffuse.value[2] = min_g + (orig[2] - min_g) * color_ratio
		diffuse.value[3] = min_b + (orig[3] - min_b) * color_ratio
	end

	self.world:emit("update_light_pos", e)
	self.world:emit("update_light_diffuse", e)
end

function Flame:update_flame_pos(e)
	assert:entity(e)
	local anchor = e:get("flame_anchor")
	local windable = e:get("flame_windable")
	local pos = e:get("pos")

	if anchor then
		local offset = 0
		if windable then
			offset = windable.offset
		end
		local dir = anchor.dir
		pos.x = anchor.base_x + offset * dir
		pos.y = anchor.base_y
	end

	if self:is_lit(e) then
		if e:has("light_ramp") then
			local ramp = e:get("light_ramp")
			local ramping_off = ramp.active and not ramp.to_on
			if e:has("light_disabled") or ramping_off then
				self.world:emit("set_light_enabled", e, true)
			end
		else
			e:remove("light_disabled")
		end
	else
		if e:has("light_ramp") then
			local ramp = e:get("light_ramp")
			local ramping_on = ramp.active and ramp.to_on
			if not e:has("light_disabled") or ramping_on then
				self.world:emit("set_light_enabled", e, false)
			end
		else
			e:give("light_disabled")
		end
	end

	self.world:emit("update_light_pos", e)
end

function Flame:update(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool) do
		local lit = self:is_lit(e)
		local health = e:get("flame_health")
		local prev_health = 0
		if health then
			prev_health = health.health
		end

		if lit and health and e:has("flame_fuel_drain") then
			health.health = math.max(0, health.health - dt * health.consumption_rate)
			if health.health <= 0 then
				local flame_windable = e:get("flame_windable")
				if flame_windable then
					flame_windable.extinguished = true
				end
				self.world:emit("on_flame_health_empty", e)
			end
		end

		local flicker = e:get("flame_flicker")
		if health and flicker then
			self:consume_health_flicker(e, prev_health - health.health)
			flicker.flicker_timer = math.max(0, flicker.flicker_timer - dt)
		end

		local instability = e:get("flame_instability")
		if instability then
			instability.out_timer = math.max(0, instability.out_timer - dt)
			instability.shrink_timer = math.max(0, instability.shrink_timer - dt)
			instability.spark_timer = math.max(0, instability.spark_timer - dt)
		end

		self:update_flame_strength(e)
		self:update_flame_pos(e)
	end
end

if DEV then
	local flags = {
		show_radius = false,
	}

	function Flame:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end
		self.debug_show = Slab.BeginWindow("flame", {
			Title = "Flame",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		for _, e in ipairs(self.pool) do
			local health = e:get("flame_health")
			if health then
				local id_c = e:get("id")
				local id
				if id_c then
					id = id_c.value
				else
					id = "flame"
				end
				health.health, _, _ = UIWrapper.edit_range(
					id .. " health",
					health.health,
					0,
					health.max_health
				)
			end
		end

		if Slab.CheckBox(flags.show_radius, "show radius", { Id = "flame.show_radius" }) then
			flags.show_radius = not flags.show_radius
		end

		Slab.EndWindow()
	end

	function Flame:debug_draw()
		if not flags.show_radius then
			return
		end

		for _, e in ipairs(self.pool) do
			local pos = e:get("pos")
			local pl = e:get("point_light")
			love.graphics.setColor(1, 0, 0, 1)
			love.graphics.circle(Enums.mode.line, pos.x, pos.y, pl.value)
		end
	end
end

return Flame
