local Lighter = Concord.system({
	pool_flame = { "id", "lighter_flame", "point_light", "pos", "diffuse", "flame" },
})

local FLAME_POWER = 26
local FLOOR_SPILL_POWER = 52
local FLOOR_SPILL_OFFSET_X = 6
local FLOOR_SPILL_OFFSET_Y = 51
local FLOOR_SPILL_Z = 6
local FLOOR_SPILL_DIFFUSE_SCALE = 0.62
local FLAME_FRAME = 8
local EMPTY_OPEN_FRAME = 8
local SPARK_FRAME_MIN = 6
local SPARK_FRAME_MAX = 7
local WICK_X = 52
local WICK_Y = 15

local WALK_LIGHTER_BOB_DOWN = { [1] = true, [5] = true }
local WALK_EXTINGUISH_GRACE = 0.5
local WALK_EXTINGUISH_INTERVAL = 0.45

local WALK_EXTINGUISH_CHANCE = {
	[Enums.lighter_fuel_tier.full] = 0.15,
	[Enums.lighter_fuel_tier.medium] = 0.25,
	[Enums.lighter_fuel_tier.low] = 0.35,
	[Enums.lighter_fuel_tier.critical] = 0.50,
}

local IGNITION_SEQUENCES = {
	[Enums.lighter_fuel_tier.full] = {
		{ at = 0, sfx = Enums.sfx.lighter_click },
		{ at = 0.08, sfx = Enums.sfx.lighter_on, ignite = true },
	},
	[Enums.lighter_fuel_tier.medium] = {
		{ at = 0, sfx = Enums.sfx.lighter_click },
		{ at = 0.08, sfx = Enums.sfx.lighter_on, ignite = true },
	},
	[Enums.lighter_fuel_tier.low] = {
		{ at = 0, sfx = Enums.sfx.lighter_click },
		{ at = 0.25, sfx = Enums.sfx.lighter_click },
		{ at = 0.45, sfx = Enums.sfx.lighter_on, ignite = true },
	},
	[Enums.lighter_fuel_tier.critical] = {
		{ at = 0, sfx = Enums.sfx.lighter_click },
		{ at = 0.12, sfx = Enums.sfx.lighter_click },
		{ at = 0.25, sfx = Enums.sfx.lighter_spark },
		{ at = 0.40, sfx = Enums.sfx.lighter_click },
		{ at = 0.55, sfx = Enums.sfx.lighter_on, ignite = true },
	},
	[Enums.lighter_fuel_tier.empty] = {
		{ at = 0, sfx = Enums.sfx.lighter_click },
		{ at = 0.12, sfx = Enums.sfx.lighter_click },
		{ at = 0.25, sfx = Enums.sfx.lighter_spark },
		{ at = 0.55, sfx = Enums.sfx.lighter_empty },
	},
}

function Lighter:init(world)
	assert:world(world)
	self.world = world
	self.e_lighter = nil
	self.e_player = nil
	self.e_flame = nil
	self.e_floor_spill = nil
	self.ignition_complete = true
	self.ignition_timer = 0
	self.ignition_steps = nil
	self.ignition_step_idx = 1
	self.pending_ignition_spark = nil
	self.pause_open_at_frame = nil
	self.walk_lit_time = 0
	self.walk_extinguish_roll = 0
end

function Lighter:spawn_lighter(e_player)
	assert:entity(e_player)
	assert:entity(e_player)
	assert(e_player:has("player"), e_player)
	self.e_player = e_player
	self.e_lighter = Concord.entity(self.world)
		:assemble(Assemblages.Lighter.lighter, e_player)

	self.e_flame = Concord.entity(self.world)
		:assemble(Assemblages.Light.lighter_flame, FLAME_POWER)
		:give("flame_frame_flicker", e_player, {
			[8] = 1.01,
			[9] = 0.97,
			[10] = 1.02,
			[11] = 0.99,
		})
		:give("flame_instability")

	self.e_floor_spill = Concord.entity(self.world)
		:assemble(Assemblages.Light.lighter_floor_spill, FLOOR_SPILL_POWER)

	self.world:setResource("e_lighter", self.e_lighter)
	self.sparks = ParticleSystems.LighterSpark()
end

function Lighter:lighter_update_pos(e_player)
	assert:entity(e_player)
	assert:entity(e_player)
	assert(e_player:has("player"), e_player)
	local dir = e_player:get("body").dir
	self.e_lighter:get("anchor").padding_x = 16 * dir
	self.e_lighter:get("transform").sx = -dir
end

function Lighter:is_flame_frame_lit()
	local e = self.e_player
	if not e or not e:has("animation") then
		return false
	end

	local obj = e:get("animation").obj
	local tag = obj.base_tag
	local frame = math.floor(obj.anim8.position)

	if tag == Enums.anim_state.open_lighter or tag == Enums.anim_state.open_lighter_left then
		return frame >= FLAME_FRAME
	end
	if tag == Enums.anim_state.walk_lighter or tag == Enums.anim_state.walk_lighter_left then
		return true
	end
	if tag == Enums.anim_state.close_lighter or tag == Enums.anim_state.close_lighter_left then
		return frame < FLAME_FRAME
	end

	return false
end

function Lighter:is_instability_out()
	if not self.e_flame or not self.e_flame:has("flame_instability") then
		return false
	end
	return self.e_flame:get("flame_instability").out_timer > 0
end

function Lighter:should_show_flame()
	return self:is_flame_frame_lit()
		and self.ignition_complete
		and not self:is_instability_out()
end

function Lighter:wick_world_pos(e_player)
	assert:entity(e_player)
	assert:entity(e_player)
	assert(e_player:has("player") and e_player:has("pos"), e_player)
	local pos = e_player:get("pos")
	local sx, sy, ox, oy = Helper.get_animation_draw_params(e_player)
	local wick_y = WICK_Y
	if e_player:has("animation") then
		local obj = e_player:get("animation").obj
		if obj.base_tag == Enums.anim_state.walk_lighter then
			local frame = math.floor(obj.anim8.position)
			if not WALK_LIGHTER_BOB_DOWN[frame] then
				wick_y = WICK_Y - 1
			end
		end
	end
	return pos.x + (WICK_X - ox) * sx, pos.y + (wick_y - oy) * sy
end

function Lighter:is_player_walking_with_lighter()
	local e = self.e_player
	if not e or not e:has("body") or not e:has("animation") then
		return false
	end
	if e:get("animation").obj.base_tag ~= Enums.anim_state.walk_lighter then
		return false
	end
	return e:get("body").dx ~= 0
end

function Lighter:reset_walk_extinguish()
	self.walk_lit_time = 0
	self.walk_extinguish_roll = 0
end

function Lighter:update_walk_extinguish(dt)
	assert:type(dt, T_NUM)
	if not self:should_show_flame() or not self:is_player_walking_with_lighter() then
		self:reset_walk_extinguish()
		return
	end

	local flame_health = self.e_flame:get("flame_health")
	if flame_health and flame_health.health <= 0 then
		self:reset_walk_extinguish()
		return
	end

	self.walk_lit_time = self.walk_lit_time + dt
	if self.walk_lit_time < WALK_EXTINGUISH_GRACE then
		return
	end

	self.walk_extinguish_roll = self.walk_extinguish_roll + dt
	if self.walk_extinguish_roll < WALK_EXTINGUISH_INTERVAL then
		return
	end
	self.walk_extinguish_roll = self.walk_extinguish_roll - WALK_EXTINGUISH_INTERVAL

	local tier = self:resolve_fuel_tier()
	local chance = WALK_EXTINGUISH_CHANCE[tier and tier.id or Enums.lighter_fuel_tier.full]
	if not chance then
		return
	end
	if love.math.random() < chance then
		self:extinguish_from_walking()
	end
end

function Lighter:extinguish_from_walking()
	self:reset_walk_extinguish()
	local windable = self.e_flame:get("flame_windable")
	if windable then
		windable.extinguished = true
	end
	self:emit_instability_sparks()
	self.world:emit("play_sound_on_player", Enums.sfx.lighter_empty)
	self.world:emit("on_flame_blown_out", self.e_flame)
end

function Lighter:request_close()
	local pc = self.world:getSystem(ECS.get_system_class("player_controller"))
	if not pc or not pc.on_lighter or pc:is_lighter_closing() then
		return
	end
	self.world:emit("on_close_lighter")
end

function Lighter:get_open_lighter_frame()
	local e = self.e_player
	if not e or not e:has("animation") then
		return nil
	end

	local obj = e:get("animation").obj
	local tag = obj.base_tag or obj.current_tag
	if tag ~= Enums.anim_state.open_lighter and tag ~= Enums.anim_state.open_lighter_left then
		return nil
	end

	return math.floor(obj.anim8.position)
end

function Lighter:is_spark_frame(frame)
	return frame >= SPARK_FRAME_MIN and frame <= SPARK_FRAME_MAX
end

function Lighter:reset_ignition()
	self.ignition_complete = true
	self.ignition_timer = 0
	self.ignition_steps = nil
	self.ignition_step_idx = 1
	self.pending_ignition_spark = nil
	self.pause_open_at_frame = nil
end

function Lighter:update_open_pause()
	if not self.pause_open_at_frame or not self.e_player then
		return
	end

	local animation = self.e_player:get("animation")
	if not animation then
		return
	end

	local obj = animation.obj
	local frame = math.floor(obj.anim8.position)
	if frame < self.pause_open_at_frame or not obj.is_playing then
		return
	end

	obj:goto_frame(self.pause_open_at_frame)
	obj:pause()
	self.pause_open_at_frame = nil
end

function Lighter:get_spark_tier_color()
	local tier = self:resolve_fuel_tier()
	if tier and tier.color then
		return tier.color
	end
	return Palette.colors.lighter_flame_full
end

function Lighter:emit_sparks_at_wick(intensity)
	if not self.sparks or not self.e_player then
		return
	end

	local x, y = self:wick_world_pos(self.e_player)
	local dir = self.e_player:get("body").dir
	local color = self:get_spark_tier_color()

	if intensity == Enums.lighter_spark_intensity.strong then
		self.sparks:burst_strong(x, y, dir, color)
	else
		self.sparks:burst_subtle(x, y, dir, color)
	end
end

function Lighter:emit_instability_sparks()
	if not self.sparks or not self.e_player then
		return
	end

	self:emit_sparks_at_wick(Enums.lighter_spark_intensity.strong)
end

function Lighter:try_emit_pending_spark(frame)
	if not self.pending_ignition_spark then
		return
	end
	if not frame or not self:is_spark_frame(frame) then
		return
	end

	Log.debug("lighter spark frame trigger", frame, self.pending_ignition_spark)
	self:emit_sparks_at_wick(self.pending_ignition_spark)
	self.pending_ignition_spark = nil
end

function Lighter:queue_ignition_spark(sfx)
	if sfx == Enums.sfx.lighter_spark then
		self.pending_ignition_spark = Enums.lighter_spark_intensity.strong
		Log.debug("lighter spark queued", self.pending_ignition_spark)
	elseif sfx == Enums.sfx.lighter_click then
		if self.pending_ignition_spark ~= Enums.lighter_spark_intensity.strong then
			self.pending_ignition_spark = Enums.lighter_spark_intensity.subtle
		end
		Log.debug("lighter spark queued", self.pending_ignition_spark)
	end

	self:try_emit_pending_spark(self:get_open_lighter_frame())
end

function Lighter:update_ignition_sparks()
	self:try_emit_pending_spark(self:get_open_lighter_frame())
end

function Lighter:play_ignition_sfx(sfx)
	self:queue_ignition_spark(sfx)
	Log.debug("TODO:", "lighter ignition sfx stub", sfx)
	self.world:emit("play_sound_on_player", sfx)
end

function Lighter:start_ignition(tier_id)
	assert:type(tier_id, T_STR)
	self.ignition_complete = false
	self.ignition_timer = 0
	self.ignition_steps = IGNITION_SEQUENCES[tier_id] or IGNITION_SEQUENCES[Enums.lighter_fuel_tier.full]
	self.ignition_step_idx = 1
	self.pending_ignition_spark = nil
end

function Lighter:update_ignition(dt)
	assert:type(dt, T_NUM)
	if self.ignition_complete or not self.ignition_steps then
		return
	end

	self.ignition_timer = self.ignition_timer + dt
	while self.ignition_step_idx <= #self.ignition_steps do
		local step = self.ignition_steps[self.ignition_step_idx]
		if self.ignition_timer < step.at then
			break
		end
		self:play_ignition_sfx(step.sfx)
		if step.ignite then
			self.ignition_complete = true
		end
		self.ignition_step_idx = self.ignition_step_idx + 1
	end
end

function Lighter:resolve_fuel_tier()
	if not self.e_flame or not self.e_flame:has("flame_fuel_tiers") then
		return nil
	end
	local flame_health = self.e_flame:get("flame_health")
	if not flame_health or flame_health.max_health <= 0 then
		return nil
	end
	local fuel_tiers = self.e_flame:get("flame_fuel_tiers")
	local ratio = flame_health.health / flame_health.max_health
	local flame = self.world:getSystem(ECS.get_system_class("flame"))
	return flame:resolve_fuel_tier(fuel_tiers, ratio)
end

function Lighter:trigger_flicker_boost()
	if not self.e_flame or not self.e_flame:has("flame_flicker") then
		return
	end
	local flicker = self.e_flame:get("flame_flicker")
	flicker.flicker_timer = 0.1 + love.math.random() * 0.15
	flicker.next_threshold = love.math.random(2, 4)
end

function Lighter:update_instability(dt)
	assert:type(dt, T_NUM)
	if not self.e_flame or not self.e_flame:has("flame_instability") then
		return
	end

	if not self:is_flame_frame_lit() or not self.ignition_complete then
		return
	end

	local flame_health = self.e_flame:get("flame_health")
	if not flame_health or flame_health.health <= 0 then
		return
	end

	local tier = self:resolve_fuel_tier()
	if not tier then
		return
	end

	local instability = self.e_flame:get("flame_instability")
	instability.next_roll = instability.next_roll - dt
	if instability.next_roll > 0 then
		return
	end

	if tier.id == Enums.lighter_fuel_tier.full then
		return
	elseif tier.id == Enums.lighter_fuel_tier.medium then
		instability.next_roll = 0.5 + love.math.random() * 0.5
		self:trigger_flicker_boost()
	elseif tier.id == Enums.lighter_fuel_tier.low then
		instability.next_roll = 0.4 + love.math.random() * 0.8
		self:trigger_flicker_boost()
		if love.math.random() < 0.4 then
			instability.shrink_timer = 0.15
		end
	elseif tier.id == Enums.lighter_fuel_tier.critical then
		instability.next_roll = 0.2 + love.math.random() * 0.5
		self:trigger_flicker_boost()
		local roll = love.math.random()
		if roll < 0.3 then
			instability.out_timer = 0.08 + love.math.random() * 0.12
		elseif roll < 0.6 then
			instability.shrink_timer = 0.15
		else
			instability.spark_timer = 0.05 + love.math.random() * 0.08
			self:emit_instability_sparks()
		end
	end
end

function Lighter:anim_open_lighter(e_player)
	assert:entity(e_player)
	assert:entity(e_player)
	assert(e_player:has("player"), e_player)
	if e_player ~= self.e_player or not self.e_flame then
		return
	end

	if self.e_flame:has("flame_windable") then
		self.e_flame:get("flame_windable").extinguished = false
	end

	local flame_health = self.e_flame:get("flame_health")
	if not flame_health or flame_health.health <= 0 then
		self.pending_ignition_spark = nil
		self.pause_open_at_frame = EMPTY_OPEN_FRAME
		self:start_ignition(Enums.lighter_fuel_tier.empty)
		return
	end

	local tier = self:resolve_fuel_tier()
	local tier_id = tier and tier.id or Enums.lighter_fuel_tier.full
	self.pending_ignition_spark = nil
	self:start_ignition(tier_id)
end

function Lighter:anim_close_lighter(e_player)
	assert:entity(e_player)
	assert:entity(e_player)
	assert(e_player:has("player"), e_player)
	if e_player ~= self.e_player then
		return
	end
	self:reset_ignition()
end

function Lighter:on_close_lighter()
	self:reset_ignition()
end

function Lighter:on_flame_blown_out(e)
	assert:entity(e)
	if self.e_flame and e == self.e_flame then
		self:request_close()
	end
end

function Lighter:on_flame_health_empty(e)
	assert:entity(e)
	if self.e_flame and e == self.e_flame then
		self:request_close()
	end
end

function Lighter:update(dt)
	assert:type(dt, T_NUM)
	if not self.e_player or not self.e_flame then
		return
	end

	local anchor = self.e_flame:get("flame_anchor")
	local bx, by = self:wick_world_pos(self.e_player)
	anchor.base_x = bx
	anchor.base_y = by
	anchor.dir = self.e_player:get("body").dir

	self:update_ignition(dt)
	self:update_ignition_sparks()
	self:update_open_pause()
	self:update_instability(dt)
	self:update_walk_extinguish(dt)

	if self.sparks then
		self.sparks:update(dt)
	end

	if self:should_show_flame() then
		self.e_flame:remove("flame_suppressed")
	else
		self.e_flame:give("flame_suppressed")
	end

	self:update_floor_spill()
end

function Lighter:update_floor_spill()
	if not self.e_floor_spill or not self.e_player or not self.e_flame then
		return
	end

	local flame_health = self.e_flame:get("flame_health")
	local has_fuel = (not flame_health) or flame_health.health > 0
	local windable = self.e_flame:get("flame_windable")
	local not_extinguished = (not windable) or not windable.extinguished
	local show_spill = self:should_show_flame() and has_fuel and not_extinguished

	if not show_spill then
		if not self.e_floor_spill:has("light_disabled") then
			self.world:emit("set_light_enabled", self.e_floor_spill, false)
		end
		return
	end

	local ppos = self.e_player:get("pos")
	local dir = self.e_player:get("body").dir
	local anchor = self.e_flame:get("flame_anchor")
	local sp = self.e_floor_spill:get("pos")
	sp.x = anchor.base_x + FLOOR_SPILL_OFFSET_X * dir
	sp.y = ppos.y + FLOOR_SPILL_OFFSET_Y
	sp.z = FLOOR_SPILL_Z

	local fd = self.e_flame:get("diffuse").value
	local sd = self.e_floor_spill:get("diffuse").value
	sd[1] = fd[1] * FLOOR_SPILL_DIFFUSE_SCALE
	sd[2] = fd[2] * FLOOR_SPILL_DIFFUSE_SCALE
	sd[3] = fd[3] * FLOOR_SPILL_DIFFUSE_SCALE

	local flame_pl = self.e_flame:get("point_light")
	local spill_pl = self.e_floor_spill:get("point_light")
	if flame_pl and spill_pl then
		local ratio = mathx.clamp(flame_pl.value / FLAME_POWER, 0, 1.2)
		spill_pl.value = FLOOR_SPILL_POWER * ratio
	end

	if self.e_floor_spill:has("light_disabled") then
		self.world:emit("set_light_enabled", self.e_floor_spill, true)
	end
	if self.e_floor_spill:has("light_id") then
		self.world:emit("update_light_pos", self.e_floor_spill)
		self.world:emit("update_light_diffuse", self.e_floor_spill)
	end
end

function Lighter:draw_lighter_sparks()
	if self.sparks then
		self.sparks:draw()
	end
end

function Lighter:set_lighter_fuel(amount)
	assert:type(amount, T_NUM)
	if not self.e_flame or not self.e_flame:has("flame_health") then
		return
	end

	local health = self.e_flame:get("flame_health")
	health.health = math.max(0, math.min(health.max_health, amount))

	local windable = self.e_flame:get("flame_windable")
	if windable then
		windable.extinguished = health.health <= 0
	end
end

if DEV then
	local _
	local flags = {
		freeze_fuel = false,
	}
	function Lighter:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end

		self.debug_show = Slab.BeginWindow("lighter", {
			Title = "Lighter",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		local health
		if self.e_flame and self.e_flame:has("flame_health") then
			health = self.e_flame:get("flame_health")
			health.health, _, _ = UIWrapper.edit_range("fuel", health.health, 0, health.max_health)
		else
			Slab.Text("Lighter flame not spawned")
		end

		local fuel_levels = { 0, 25, 50, 75, 100 }
		for i, amount in ipairs(fuel_levels) do
			if i > 1 then
				Slab.SameLine()
			end
			if Slab.Button(tostring(amount)) then
				self:set_lighter_fuel(amount)
			end
		end

		if self.e_flame and Slab.CheckBox(flags.freeze_fuel, "freeze fuel", { Id = "lighter.freeze_fuel" }) then
			flags.freeze_fuel = not flags.freeze_fuel
			if flags.freeze_fuel then
				self.e_flame:remove("flame_fuel_drain")
			else
				self.e_flame:give("flame_fuel_drain")
			end
		end

		Slab.EndWindow()
	end
end

return Lighter
