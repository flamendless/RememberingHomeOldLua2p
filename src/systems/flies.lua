local Flies = Concord.system({
	pool = { "id", "bug", "fly" },
})

function Flies:init(world)
	assert:world(world)
	self.world = world
end

function Flies:generate_flies(n, start_p, min_dist, motion)
	assert(type(n) == T_NUM and n > 0, n)
	assert(start_p:type() == "vec2", start_p)
	assert(type(min_dist) == T_NUM and min_dist > 0, min_dist)
	assert:type(motion, T_TAB)

	local sx, sy = start_p:unpack()

	for i = 1, n do
		local angle = love.math.random(-2 * math.pi, 2 * math.pi)
		local p = vec2(sx, sy)
		p:sadd(love.math.random(-min_dist, min_dist), 0)
		p:rotate_around_inplace(angle, start_p)
		local radius = love.math.random(min_dist, min_dist * 1.5)
		Concord.entity(self.world)
			:give("id", "fly" .. i)
			:give("fly", radius, motion)
			:give("bug")
			:give("color", { 0, 0, 0, 1 })
			:give("point", 4)
			:give("pos", p:unpack())
			:give("ref_pos_vec2", sx, sy)
			:give("z_index", 99, false)
	end
end

function Flies:generate_flies_for_room_lights(room_id, motion)
	assert:type(room_id, T_STR)
	assert:type(motion, T_TAB)

	local d = Data.Rooms.get_lights(room_id)
	assert(d, room_id)
	for i in ipairs(d.pl.pos) do
		local x, y = Helper.get_fly_ref_xy(room_id, "pl", i)
		self:generate_flies(
			love.math.random(8, 16),
			vec2(x, y),
			love.math.random(8, 12),
			motion
		)
	end
	if d.pl_mid then
		for i in ipairs(d.pl_mid.pos) do
			local x, y = Helper.get_fly_ref_xy(room_id, "pl_mid", i)
			self:generate_flies(
				love.math.random(8, 16),
				vec2(x, y),
				love.math.random(4, 8),
				motion
			)
		end
	end
end

function Flies:update(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool) do
		local pos = e:get("pos")
		local ref = e:get("ref_pos_vec2").value
		local fly = e:get("fly")

		fly.turn_timer = fly.turn_timer - dt
		if fly.turn_timer <= 0 then
			local a = math.rad(love.math.random(30, 120))
			if love.math.random() < 0.5 then a = -a end

			local cosA = math.cos(a)
			local sinA = math.sin(a)

			local vx = fly.vel_x * cosA - fly.vel_y * sinA
			local vy = fly.vel_x * sinA + fly.vel_y * cosA
			fly.vel_x, fly.vel_y = vx, vy

			fly.turn_timer = 0.05 + love.math.random() * 0.4
		end

		fly.sharp_timer = fly.sharp_timer - dt
		if fly.sharp_timer <= 0 then
			fly.vel_x = fly.vel_x + (love.math.random() - 0.5) * fly.sharp_impulse
			fly.vel_y = fly.vel_y + (love.math.random() - 0.5) * fly.sharp_impulse
			fly.sharp_timer = 0.1 + love.math.random() * 0.3
		end

		local dx = ref.x - pos.x
		local dy = ref.y - pos.y
		local dist = math.sqrt(dx * dx + dy * dy)
		local comfortable_dist = fly.max_radius

		if dist > comfortable_dist then
			fly.vel_x = fly.vel_x + (dx / dist) * fly.pull
			fly.vel_y = fly.vel_y + (dy / dist) * fly.pull
		end

		local speed = math.sqrt(fly.vel_x * fly.vel_x + fly.vel_y * fly.vel_y)
		local max_speed = fly.max_speed + love.math.random(-fly.max_speed_var, fly.max_speed_var)

		if speed > max_speed then
			fly.vel_x = fly.vel_x / speed * max_speed
			fly.vel_y = fly.vel_y / speed * max_speed
		end

		pos.x = pos.x + fly.vel_x * dt
		pos.y = pos.y + fly.vel_y * dt
	end
end

function Flies:set_flies_visibility(bool)
	assert:type(bool, T_BOO)

	if #self.pool == 0 then
		Log.warn("pool is 0")
	end

	for _, e in ipairs(self.pool) do
		if bool then
			e:remove("hidden")
		else
			e:give("hidden")
		end
	end
end

return Flies
