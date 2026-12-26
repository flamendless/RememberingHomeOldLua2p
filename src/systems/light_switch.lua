local LightSwitch = Concord.system({
	pool_lights = { "id", "point_light", "pos", "diffuse", "light_switch_id" },
})

local GLINT_MAX_DIST = 120
local GLINT_MIN_DIST = 24

function LightSwitch:init(world)
	assert:world(world)
	self.world = world
end

local function light_is_off(e)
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

function LightSwitch:toggle_light_switch(_, _, choice)
	for _, e in ipairs(self.pool_lights) do
		local valid = true
		if choice then
			local ls_id = e:get("light_switch_id").value
			valid = ls_id == choice
		end

		if valid then
			self.world:emit("play_sound_on_entity", e, Enums.sfx.light_switch)
			self.world:emit("set_light_enabled", e, light_is_off(e))
		end
	end
end

function LightSwitch:any_room_light_off()
	for _, e in ipairs(self.pool_lights) do
		if light_is_off(e) then
			return true
		end
	end
	return false
end

function LightSwitch:draw_interior_overlays(camera)
	if not camera or not self:any_room_light_off() then
		return
	end
	local e_switch = self.world:getEntityByKey("light_switch")
	local e_player = self.world:getResource("e_player")
	if not e_switch or not e_player or not e_switch:has("pos") or not e_player:has("pos") then
		return
	end
	local pc = self.world:getSystem(ECS.get_system_class("player_controller"))
	local lighter = self.world:getSystem(ECS.get_system_class("lighter"))
	if not pc or not pc.on_lighter or not lighter or not lighter:should_show_flame() then
		return
	end

	local sx, sy, sw, sh = Helper.get_ltwh(e_switch)
	local cx, cy = sx + sw * 0.5, sy + sh * 0.5
	local ppos = e_player:get("pos")
	local dx = ppos.x - cx
	local dy = (ppos.y + 32) - cy
	local dist = math.sqrt(dx * dx + dy * dy)
	if dist > GLINT_MAX_DIST then
		return
	end

	local prox = 1 - mathx.clamp((dist - GLINT_MIN_DIST) / (GLINT_MAX_DIST - GLINT_MIN_DIST), 0, 1)
	local t = love.timer.getTime()
	local flicker = 0.82 + 0.12 * math.sin(t * 7.3) + 0.06 * math.sin(t * 11.9 + 1.3)
	local alpha = (0.22 + 0.38 * prox) * flicker
	if alpha <= 0.02 then
		return
	end

	camera:attach()
	love.graphics.setShader()
	local gx, gy = sx + 6, sy + 7
	love.graphics.setColor(1.0, 0.88, 0.66, alpha)
	love.graphics.rectangle(Enums.mode.fill, gx, gy, 1, 1)
	love.graphics.setColor(1.0, 0.84, 0.60, alpha * 0.22)
	love.graphics.rectangle(Enums.mode.fill, gx - 1, gy, 1, 1)
	love.graphics.rectangle(Enums.mode.fill, gx + 1, gy, 1, 1)
	love.graphics.setColor(1, 1, 1, 1)
	camera:detach()
end

return LightSwitch
