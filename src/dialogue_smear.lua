local DialogueSmear = class({
	name = "DialogueSmear",
})

local white_pixel
local tex_vignette

function DialogueSmear.init()
	local data = love.image.newImageData(1, 1)
	data:setPixel(0, 0, 1, 1, 1, 1)
	white_pixel = love.graphics.newImage(data)
	tex_vignette = love.graphics.newImage("res/textures/vignette_part.png")
	tex_vignette:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
	tex_vignette:setWrap(Enums.texture_wrap.clampzero, Enums.texture_wrap.clampzero)
end

function DialogueSmear:new(opts)
	assert:type_or_nil(opts, T_TAB)
	opts = opts or {}
	self.shader = love.graphics.newShader(Shaders.paths.dialogue_smear)
	self.shader:send("tex_vignette", tex_vignette)

	local palette = 0
	if opts.palette == "black" then
		palette = 1
	end
	self.enabled = opts.enabled ~= false
	self.data = {
		time = 0,
		speed = opts.speed or 1,
		opacity = opts.opacity or 1.0,
		palette = palette,
		fade_top = opts.fade_top or 0.22,
		intensity = opts.intensity or 0.35,
		noise_intensity = opts.noise_intensity or 0.12,
		min_shade = opts.min_shade or 0,
		tint = opts.tint or 1,
		shade_strength = opts.shade_strength or 1,
		highlight = opts.highlight or 1,
		shadow = opts.shadow or 1,
	}
end

function DialogueSmear:update(dt)
	assert:type(dt, T_NUM)
	if not self.enabled then return end
	self.data.time = self.data.time + dt * self.data.speed
end

function DialogueSmear:draw(x, y, w, h)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	if not self.enabled then return end
	self.shader:send("time", self.data.time)
	self.shader:send("opacity", self.data.opacity)
	self.shader:send("palette", self.data.palette)
	self.shader:send("fade_top", self.data.fade_top)
	self.shader:send("intensity", self.data.intensity)
	self.shader:send("noise_intensity", self.data.noise_intensity)
	self.shader:send("min_shade", self.data.min_shade)
	self.shader:send("tint", self.data.tint)
	self.shader:send("shade_strength", self.data.shade_strength)
	self.shader:send("highlight", self.data.highlight)
	self.shader:send("shadow", self.data.shadow)

	local prev_shader = love.graphics.getShader()
	local r, g, b, a = love.graphics.getColor()
	love.graphics.setShader(self.shader)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(white_pixel, x, y, 0, w, h)
	love.graphics.setShader(prev_shader)
	love.graphics.setColor(r, g, b, a)
end

return DialogueSmear
