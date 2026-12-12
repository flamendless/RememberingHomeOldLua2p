local DitherGradient = class({
	name = Enums.shaders.dither_gradient,
})

local ranges = {
	depth = { min = 0, max = 32 },
	dither_size = { min = 0, max = 32 },
	contrast = { min = 0, max = 4 },
	offset = { min = -1, max = 1 },
}

function DitherGradient:new(is_active, t_dither, t_pal, values)
	assert:type_or_nil(is_active, T_BOO)
	if t_dither then
		assert(t_dither:type() == "Image", t_dither)
	end
	if t_pal then
		assert(t_pal:type() == "Image", t_pal)
	end
	assert:type_or_nil(values, T_TAB)
	self.is_active = not not is_active --default is false
	self.shader = love.graphics.newShader(Shaders.paths.dither_gradient)

	self.depth = values and values.depth or 32
	self.dither_size = values and values.dither_size or 1
	self.contrast = values and values.contrast or 1
	self.offset = values and values.offset or 0

	assert((self.depth >= ranges.depth.min and self.depth <= ranges.depth.max), self)
	assert(
		self.dither_size >= ranges.dither_size.min and self.dither_size <= ranges.dither_size.max,
		self.dither_size
	)
	assert((self.contrast >= ranges.contrast.min and self.contrast <= ranges.contrast.max), self)
	assert((self.offset >= ranges.offset.min and self.offset <= ranges.offset.max), self)

	local tex_dither = t_dither or Resources.data.images.bayer16
	tex_dither:setWrap(Enums.texture_wrap["repeat"], Enums.texture_wrap["repeat"])
	local tex_palette = t_pal or Resources.data.images.pal_hollow

	self.shader:send("u_tex_dither", tex_dither)
	self.shader:send("u_tex_palette", tex_palette)
	self.shader:send("u_size_tex_dither", { tex_dither:getPixelDimensions() })
	self.shader:send("u_size_tex_palette", { tex_palette:getPixelDimensions() })
	self:update_values()
end

function DitherGradient:update_values()
	self.shader:send("u_depth", self.depth)
	self.shader:send("u_dither_size", self.dither_size)
	self.shader:send("u_contrast", self.contrast)
	self.shader:send("u_offset", self.offset)
end

if DEV then
	local opt_slider_int = {
		ReturnOnText = false,
		NumbersOnly = true,
		Precision = 0,
	}

	local opt_slider_float = {
		ReturnOnText = false,
		NumbersOnly = true,
		Precision = 2,
	}

	function DitherGradient:debug_slider(id, val, min, max, opt)
		Slab.Text(id)
		Slab.SameLine()
		if Slab.InputNumberSlider(id, val, min, max, opt) then
			assert(self[id], id)
			self[id] = Slab.GetInputNumber()
			self.shader:send("u_" .. id, self[id])
		end
	end

	function DitherGradient:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end

		self.debug_show = Slab.BeginWindow("dither_gradient", {
			Title = self:type(),
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})
		self:debug_slider("depth", self.depth, ranges.depth.min, ranges.depth.max, opt_slider_int)
		self:debug_slider("dither_size", self.dither_size, ranges.dither_size.min, ranges.dither_size.max, opt_slider_int)
		self:debug_slider("contrast", self.contrast, ranges.contrast.min, ranges.contrast.max, opt_slider_float)
		self:debug_slider("offset", self.offset, ranges.offset.min, ranges.offset.max, opt_slider_float)
		Slab.EndWindow()
	end
end

return DitherGradient
