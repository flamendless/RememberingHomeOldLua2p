local Light = Concord.system({
	pool = { "id", "pos", "transform", "color", "light", "sprite" },
})

local function randomf(min, max)
	return min + love.math.random() * (max - min)
end

local function generate_recolor(e)
	assert:entity(e)
	local light = e:get("light")
	local color = e:get("color").value
	local timer = e:get("light_timer")
	local recolor = e:get("light_recolor")
	local range = recolor.color_range
	local power_range = recolor.power_range
	local speed_range = recolor.speed_range

	color[1] = randomf(range.min[1], range.max[1])
	color[2] = randomf(range.min[2], range.max[2])
	color[3] = randomf(range.min[3], range.max[3])

	light.power = randomf(power_range.x, power_range.y)
	timer.value = randomf(speed_range.x, speed_range.y)
end

local function generate_flicker(e)
	assert:entity(e)
	local flicker = e:get("light_flicker")
	local color = e:get("color").value
	local r = love.math.random()

	if r < flicker.off_chance then
		color[4] = 0.3
	else
		color[4] = 1
	end
end

local function manage_offset(shape, transform, sprite)
	local w, h = sprite:getDimensions()

	if shape == Enums.light_shape.round or shape == Enums.light_shape.rectangle then
		transform.ox = w/2
		transform.oy = h/2
	elseif shape == Enums.light_shape.cone then
		transform.ox = 0
		transform.oy = h/2
	end
end

function Light:init(world)
	assert:world(world)
	self.world = world
	self.ambient = { 0, 0, 0 }

	self.pool.onAdded = function(pool, e)
		local light = e:get("light")
		local recolor = e:get("light_recolor")
		local flash = e:get("light_flash")
		local flicker = e:get("light_flicker")

		if recolor or flash or flicker then
			e:give("light_timer")
		end

		manage_offset(light.light_shape, e:get("transform"), e:get("sprite").image)
	end
end

function Light:set_ambient_light(color)
	assert:type(color, T_TAB)
	self.ambient = color
end

function Light:create_light_map(x, y, w, h, scale)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	assert:type_or_nil(scale, T_NUM)
	self.x = x
	self.y = y
	self.w = w
	self.h = h
	self.scale = scale or 1
	self.light_map = love.graphics.newCanvas(w, h)
end

function Light:update_light(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool) do
		local light = e:get("light")
		local timer = e:get("light_timer")
		local recolor = e:get("light_recolor")
		local flash = e:get("light_flash")
		local flicker = e:get("light_flicker")
		local disabled = e:get("light_disabled")

		if not disabled and timer then
			if recolor then
				if timer.value > 0 then
					timer.value = timer.value - dt
				else
					generate_recolor(e)
				end
			elseif flash then
				local max_power = flash.max_power
				local speed = flash.speed

				timer.value = timer.value + dt
				if light.power < max_power then
					light.power = (max_power * timer.value) / speed
				else
					--TODO: (Brandon) do not remove the entity
					Log.debug("TODO:", "(Brandon) do not remove the entity")
					e:remove()
				end
			elseif flicker then
				if timer.value > 0 then
					timer.value = timer.value - dt
				else
					generate_flicker(e)
				end
			end
		end
	end
end

function Light:draw_light_start()
	love.graphics.setCanvas(self.light_map)
	love.graphics.setBlendMode(Enums.blend_mode.add)
	love.graphics.clear(self.ambient)
end

function Light:draw_light()
	local _r, _g, _b, _a = love.graphics.getColor()

	for _, e in ipairs(self.pool) do
		local light = e:get("light")
		local disabled = e:get("light_disabled")
		local hidden = e:get("hidden")

		if not (disabled or hidden) then
			local color = e:get("color").value
			local sprite = e:get("sprite").image
			local power = light.power
			local pos = e:get("pos")
			local transform = e:get("transform")
			local quad = e:get("quad")

			love.graphics.setColor(color)
			if quad then
				love.graphics.draw(
					sprite,
					quad.quad,
					pos.x,
					pos.y,
					transform.rot,
					transform.sx * power,
					transform.sy * power,
					transform.ox,
					transform.oy
				)
			else
				love.graphics.draw(
					sprite,
					pos.x,
					pos.y,
					transform.rot,
					transform.sx * power,
					transform.sy * power,
					transform.ox,
					transform.oy
				)
			end
		end
	end

	love.graphics.setColor(_r, _g, _b, _a)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
end

function Light:draw_light_end(x, y)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	love.graphics.setBlendMode(Enums.blend_mode.multiply, Enums.blend_alpha_mode.premultiplied)
	love.graphics.draw(self.light_map, x, y, 0, self.scale, self.scale)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
end

function Light:cleanup()
	self.world:clear()
	if self.light_map then
		self.light_map:release()
	end
end

function Light:debug_update(dt)
	assert:type(dt, T_NUM)
	if not self.debug_show then
		return
	end
	self.debug_show = Slab.BeginWindow("light", {
		Title = "Light",
		IsOpen = self.debug_show,
		ConstrainPosition = GameLayout.active(),
	})
	local t = { self.ambient[1], self.ambient[2], self.ambient[3], 1 }
	local ret = Slab.ColorPicker({ Color = t })
	--TODO: (Brandon) replace this when Slab got updated
	Log.debug("TODO:", "(Brandon) replace this when Slab got updated")
	if ret.Button == 1 then
		self.ambient[1] = ret.Color[1]
		self.ambient[2] = ret.Color[2]
		self.ambient[3] = ret.Color[3]
	end
	Slab.EndWindow()
end

return Light
