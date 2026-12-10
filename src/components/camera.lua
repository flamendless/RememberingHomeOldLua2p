Concord.component("cullable", function(c)
	c.value = false
end)

Concord.component("bar_height", function(c, h)
	assert:type(h, T_NUM)
	c.value = h
end)

local c_cam = Concord.component("camera", function(c, camera, is_main)
	if camera then
		assert(Gamera.isCamera(camera), camera)
	end
	assert:type_or_nil(is_main, T_BOO)
	c.camera = camera
	c.is_main = is_main
end)

function c_cam:serialize()
	local x, y, w, h = self.camera:getWorld()
	return {
		data = { x, y, w, h },
		is_main = self.is_main,
	}
end

function c_cam:deserialize(data)
	assert:type(data, T_TAB)
	self.camera = Gamera.new(unpack(data.data))
	self.is_main = data.is_main
end

Concord.component("camera_transform", function(c, rot, scale)
	assert:type(rot, T_NUM)
	assert:type(scale, T_NUM)
	c.rot = rot
	c.scale = scale
end)

Concord.component("camera_clip", function(c, w, h, color)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	assert:type(color, T_TAB)
	c.w = w
	c.h = h
	c.color = color
end)

Concord.component("camera_follow_offset", function(c, x, y)
	assert:type_or_nil(x, T_NUM)
	assert:type_or_nil(y, T_NUM)
	c.x = x or 0
	c.y = y or 0
end)
