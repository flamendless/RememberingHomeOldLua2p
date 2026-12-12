local Canvas = class({
	name = "CustomCanvas",
})

function Canvas.init_canvases(canvases)
	assert:type(canvases, T_TAB)
	local game_size = { x = 128, y = 32 }
	local ww, wh = GameLayout.get_game_size()
	local scale = math.min(ww / game_size.x, wh / game_size.y)
	local mid_canvas_prop = {}
	local top_canvas_prop = {}
	local bot_canvas_prop = {}

	mid_canvas_prop.width = game_size.x * scale
	mid_canvas_prop.height = game_size.y * scale
	mid_canvas_prop.x = 0
	mid_canvas_prop.y = math.floor(wh/2 - mid_canvas_prop.height/2)
	mid_canvas_prop.scale = scale

	local rem_height = wh - mid_canvas_prop.height

	top_canvas_prop.width = ww
	top_canvas_prop.height = math.floor(rem_height/2)
	top_canvas_prop.x = 0
	top_canvas_prop.y = 0
	top_canvas_prop.scale = scale

	bot_canvas_prop.width = ww
	bot_canvas_prop.height = math.floor(rem_height/2)
	bot_canvas_prop.x = 0
	bot_canvas_prop.y = math.floor(wh/2 + mid_canvas_prop.height/2)
	bot_canvas_prop.scale = scale

	Canvas.create_main(canvases)
	if canvases.top == nil then
		canvases.top = Canvas(top_canvas_prop)
	else
		canvases.top:set(top_canvas_prop)
	end

	if canvases.mid == nil then
		canvases.mid = Canvas(mid_canvas_prop)
	else
		canvases.mid:set(mid_canvas_prop)
	end

	if canvases.bot == nil then
		canvases.bot = Canvas(bot_canvas_prop)
	else
		canvases.bot:set(bot_canvas_prop)
	end
end

function Canvas.create_game_framebuffer()
	local ww, wh = GameLayout.get_game_size()
	local main_canvas_prop = {
		width = ww,
		height = wh,
		x = 0,
		y = 0,
		scale = 1,
	}
	return Canvas(main_canvas_prop)
end

function Canvas.create_main(canvases)
	canvases = canvases or {}
	local ww, wh = GameLayout.get_game_size()
	local main_canvas_prop = {}
	main_canvas_prop.width = ww
	main_canvas_prop.height = wh
	main_canvas_prop.x = 0
	main_canvas_prop.y = 0
	main_canvas_prop.scale = 1
	if canvases.main == nil then
		canvases.main = Canvas(main_canvas_prop)
	else
		canvases.main:set(main_canvas_prop)
	end
	return canvases.main
end

function Canvas:new_default(x, y, width, height, rotation, scale)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(width, T_NUM)
	assert:type(height, T_NUM)
	assert:type(rotation, T_NUM)
	assert:type(scale, T_NUM)
	self.canvas = love.graphics.newCanvas(width, height)
	self.canvas:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
	self.x, self.y = x, y
	self.width, self.height = width, height
	self.rotation = rotation
	self.scale = scale
	return self
end

function Canvas:new_from_table(tbl)
	assert:type(tbl, T_TAB)
	self.x = tbl.x
	self.y = tbl.y
	self.width = tbl.width
	self.height = tbl.height
	self.rotation = tbl.rotation
	self.scale = tbl.scale or 1
	self.canvas = love.graphics.newCanvas(self.width, self.height)
	self.canvas:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
	return self
end

function Canvas:new_from_canvas(source)
	assert(source:type() == "CustomCanvas", source)
	self.canvas = love.graphics.newCanvas(source.width, source.height)
	self.canvas:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
	self.x, self.y = source.x, source.y
	self.width, self.height = source.width, source.height
	self.rotation = source.rotation
	self.scale = source.scale
	return self
end

function Canvas:new(x, y, width, height, rotation, scale)
	assert:one_of(type(x), { T_NUM, T_TAB }, x)
	assert:type_or_nil(y, T_NUM)
	assert:type_or_nil(width, T_NUM)
	assert:type_or_nil(height, T_NUM)
	assert:type_or_nil(rotation, T_NUM)
	assert:type_or_nil(scale, T_NUM)
	if type(x) == T_TAB then
		if x.type and x:type() == "Canvas" then
			self:new_from_canvas(x)
		else
			self:new_from_table(x)
		end
	elseif type(x) == T_NUM then
		self:new_default(x, y, width, height, rotation, scale)
	end
end

function Canvas:set(x, y, width, height, rotation, scale)
	assert:one_of(type(x), { T_NUM, T_TAB }, x)
	if type(x) == T_NUM then
		assert:type(y, T_NUM)
		assert:type(width, T_NUM)
		assert:type(height, T_NUM)
		assert:type_or_nil(rotation, T_NUM)
		assert:type_or_nil(scale, T_NUM)
	end
	local _x, _y, _w, _h, _rotation, _scale

	if type(x) == T_NUM then
		_x = x
		_y = y
		_w = width
		_h = height
		_rotation = rotation
		_scale = scale or 1
	elseif type(x) == T_TAB then
		if x.type and x:type() == "Canvas" then
			local c = x

			_x = c.x
			_y = c.y
			_w = c.width
			_h = c.height
			_rotation = c.rotation
			_scale = c.scale
		else
			local tbl = x

			_x = tbl.x
			_y = tbl.y
			_w = tbl.width
			_h = tbl.height
			_rotation = tbl.rotation
			_scale = tbl.scale or 1
		end
	end

	self.width = _w
	self.height = _h
	self.x = _x
	self.y = _y
	self.rotation = _rotation
	self.scale = _scale
end

function Canvas:attach()
	love.graphics.setCanvas(self.canvas)
	love.graphics.clear(0, 0, 0, 1)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
	love.graphics.setColor(1, 1, 1, 1)
end

function Canvas:detach()
	love.graphics.setCanvas()
end

function Canvas:override_draw(fn)
	assert:type(fn, T_FUN)
	self:attach()
	fn()
	self:detach()
end

function Canvas:render()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setBlendMode(Enums.blend_mode.alpha, Enums.blend_alpha_mode.premultiplied)
	love.graphics.draw(self.canvas, self.x, self.y, self.rotation, self.scale, self.scale)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
end

function Canvas:render_n()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setBlendMode(Enums.blend_mode.alpha, Enums.blend_alpha_mode.premultiplied)
	love.graphics.draw(self.canvas)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
end

return Canvas
