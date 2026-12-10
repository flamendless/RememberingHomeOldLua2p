local Tween = Concord.system()

function Tween:init(world)
	assert:world(world)
	self.world = world
end

function Tween:tween_camera_pos(camera, dur, dx, dy, ease)
	assert(Gamera.isCamera(camera), camera)
	assert:type(dur, T_NUM)
	assert:type(dx, T_NUM)
	assert:type(dy, T_NUM)
	assert:type_or_nil(ease, T_STR)
	Flux.to(camera, dur, {
		x = dx,
		y = dy,
	}):ease(ease or Enums.ease.linear)
end

function Tween:tween_camera_pos_rel(camera, dur, dx, dy, ease)
	assert(Gamera.isCamera(camera), camera)
	assert:type(dur, T_NUM)
	assert:type(dx, T_NUM)
	assert:type(dy, T_NUM)
	assert:type_or_nil(ease, T_STR)
	local cx, cy = camera:getPosition()
	Flux.to(camera, dur, {
		x = cx + dx,
		y = cy + dy,
	}):ease(ease or Enums.ease.linear)
end

function Tween:tween_camera_scale(camera, dur, scale, ease)
	assert(Gamera.isCamera(camera), camera)
	assert:type(dur, T_NUM)
	assert:type(scale, T_NUM)
	assert:type_or_nil(ease, T_STR)
	local _ = Flux.to(camera, dur, { scale = scale })
		:ease(ease or Enums.ease.linear)
end

return Tween
