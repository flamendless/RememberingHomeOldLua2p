local GameLayout = {
	x = 0,
	y = 0,
	w = 1024,
	h = 640,
}

function GameLayout.active()
	return DEV and EDITOR
end

function GameLayout.refresh()
	if not GameLayout.active() then
		return
	end
	local mode = Config.getWindowMode()
	GameLayout.w = mode.width
	GameLayout.h = mode.height
	local ww, wh = love.graphics.getDimensions()
	GameLayout.x = math.floor((ww - GameLayout.w) * 0.5)
	GameLayout.y = math.floor((wh - GameLayout.h) * 0.5)
end

function GameLayout.init()
	assert(GameLayout.active())
	love.window.maximize()
	GameLayout.refresh()
	love.graphics.setBackgroundColor(0.12, 0.12, 0.14, 1)
end

function GameLayout.get_rect()
	return GameLayout.x, GameLayout.y, GameLayout.w, GameLayout.h
end

function GameLayout.get_game_size()
	if GameLayout.active() then
		return GameLayout.w, GameLayout.h
	end
	return love.graphics.getDimensions()
end

function GameLayout.fit_scale(world_w, world_h)
	assert:type(world_w, T_NUM)
	assert:type(world_h, T_NUM)
	local gw, gh = GameLayout.get_game_size()
	return math.min(gw / world_w, gh / world_h)
end

function GameLayout.apply_camera(camera)
	assert(Gamera.isCamera(camera), camera)
	if GameLayout.active() then
		camera:setWindow(0, 0, GameLayout.w, GameLayout.h)
	else
		local ww, wh = love.graphics.getDimensions()
		camera:setWindow(0, 0, ww, wh)
	end
end

function GameLayout.apply_camera_screen(camera)
	assert(Gamera.isCamera(camera), camera)
	if GameLayout.active() then
		camera:setWindow(GameLayout.x, GameLayout.y, GameLayout.w, GameLayout.h)
	else
		local ww, wh = love.graphics.getDimensions()
		camera:setWindow(0, 0, ww, wh)
	end
end

function GameLayout.camera_to_world(camera, mx, my)
	assert(Gamera.isCamera(camera), camera)
	if GameLayout.active() then
		mx = mx - GameLayout.x
		my = my - GameLayout.y
	end
	return camera:toWorld(mx, my)
end

function GameLayout.draw_border()
	if not GameLayout.active() then
		return
	end
	local x, y, w, h = GameLayout.get_rect()
	love.graphics.setColor(1, 0, 0, 1)
	love.graphics.setLineWidth(2)
	love.graphics.rectangle(Enums.mode.line, x, y, w, h)
	love.graphics.setLineWidth(1)
	love.graphics.setColor(1, 1, 1, 1)
end

function GameLayout.present_canvas(canvas)
	assert(canvas:type() == "CustomCanvas")
	if not GameLayout.active() then
		canvas:render_n()
		return
	end
	local x, y = GameLayout.get_rect()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setBlendMode("alpha", "premultiplied")
	love.graphics.draw(canvas.canvas, x, y, 0, 1, 1)
	love.graphics.setBlendMode("alpha")
end

return GameLayout