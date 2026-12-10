Concord.component("angle", function(c, radius, angle)
	assert:type(radius, T_NUM)
	assert:type_or_nil(angle, T_NUM)
	c.radius = radius
	c.angle = angle or 0
	c.orig_radius = radius
end)

Concord.component("angular_speed", function(c, speed, dir)
	assert:type(speed, T_NUM)
	assert:type(dir, T_NUM)
	c.speed = speed
	c.dir = dir
end)
