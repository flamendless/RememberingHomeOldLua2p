local MotionBlur = class({
	name = Enums.shaders.motion_blur,
})

function MotionBlur:new(canvas, config)
	assert(canvas:type() == "CustomCanvas", canvas)
	assert:type_or_nil(config, T_TAB)
	self.shader_code = love.graphics.newShader(Shaders.paths.motion_blur)
	self.shader_code:send("u_strength", 0.1)
	self.flag_process = false
	self.canvas = canvas
	self.previous = {}
end

function MotionBlur:store_previous(x, y, angle)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	self.previous.target = vec2(x, y)
	self.previous.angle = angle
end

function MotionBlur:set_angle(angle)
	assert:type(angle, T_NUM)
	self.shader_code:send("u_angle", angle)
end

function MotionBlur:set_strength(strength)
	assert:type(strength, T_NUM)
	self.shader_code:send("u_strength", strength)
end

function MotionBlur:post_process_draw()
	if not self.flag_process then
		return
	end
	love.graphics.setShader(self.shader_code)
	GameLayout.present_canvas(self.canvas)
	love.graphics.setShader()
end

return MotionBlur
