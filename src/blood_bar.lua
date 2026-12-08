local BloodBar = class({
	name = "BloodBar",
})

local white_pixel

function BloodBar.init()
	local data = love.image.newImageData(1, 1)
	data:setPixel(0, 0, 1, 1, 1, 1)
	white_pixel = love.graphics.newImage(data)
end

function BloodBar:new(opts)
	assert:type_or_nil(opts, "table")
	opts = opts or {}
	self.shader = love.graphics.newShader(Shaders.paths.blood_bar)
	if opts.enabled then
		self.enabled = opts.enabled
	else
		self.enabled = false
	end
	local palette = 0
	if opts.palette == "black" then
		palette = 1
	end
	self.data = {
		time = 0,
		speed = opts.speed or 1,
		opacity = opts.opacity or 1.0,
		fade_width = opts.fade_width or 0.15,
		tint = opts.tint or 1.0,
		palette = palette,
		direction = opts.direction or {1, 0},
	}
end

function BloodBar:update(dt)
	assert:type(dt, "number")
	if not self.enabled then return end
	self.data.time = self.data.time + dt * self.data.speed
end

function BloodBar:draw(x, y, w, h)
	assert:type(x, "number")
	assert:type(y, "number")
	assert:type(w, "number")
	assert:type(h, "number")
	if not self.enabled then return end
	self.shader:send("time", self.data.time)
	self.shader:send("opacity", self.data.opacity)
	self.shader:send("fade_width", self.data.fade_width)
	self.shader:send("tint", self.data.tint)
	self.shader:send("palette", self.data.palette)
	self.shader:send("direction", self.data.direction)

	local prev_shader = love.graphics.getShader()
	local r, g, b, a = love.graphics.getColor()
	love.graphics.setShader(self.shader)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(white_pixel, x, y, 0, w, h)
	love.graphics.setShader(prev_shader)
	love.graphics.setColor(r, g, b, a)
end

return BloodBar
