

Concord.component("transform", function(c, rotation, sx, sy, ox, oy, kx, ky)
	assert:type_or_nil(rotation, T_NUM)
	assert:type_or_nil(sx, T_NUM)
	assert:type_or_nil(sy, T_NUM)
	assert:type_or_nil(ox, T_NUM)
	assert:type_or_nil(oy, T_NUM)
	assert:type_or_nil(kx, T_NUM)
	assert:type_or_nil(ky, T_NUM)

	c.rotation = rotation or 0
	c.sx = sx or 1
	c.sy = sy or 1
	c.ox = ox or 0
	c.oy = oy or 0
	c.kx = kx or 0
	c.ky = ky or 0
	c.orig_sx = c.sx
	c.orig_sy = c.sy
end)

Concord.component("quad_transform", function(c, rotation, sx, sy, ox, oy, kx, ky)
	assert:type_or_nil(rotation, T_NUM)
	assert:type_or_nil(sx, T_NUM)
	assert:type_or_nil(sy, T_NUM)
	assert:type_or_nil(ox, T_NUM)
	assert:type_or_nil(oy, T_NUM)
	assert:type_or_nil(kx, T_NUM)
	assert:type_or_nil(ky, T_NUM)

	c.rotation = rotation or 0
	c.sx = sx or 1
	c.sy = sy or 1
	c.ox = ox or 0
	c.oy = oy or 0
	c.kx = kx or 0
	c.ky = ky or 0
	c.orig_sx = c.sx
	c.orig_sy = c.sy
end)

-- INFO: fake pulsing/animation via scale manipulation
Concord.component("fake_pulse", function(c, sx, sy, speed)
	assert:type(sx, T_NUM)
	assert:type(sy, T_NUM)
	assert:type(speed, T_NUM)
	c.sx = sx
	c.sy = sy
	c.speed = speed
	c.dirx = 1
	c.diry = 1
end)

Concord.component("depth_zoom", function(c, zoom_factor)
	assert:type(zoom_factor, T_NUM)
	c.value = zoom_factor
end)
