--filled in systems/transform
Concord.component("pos_vec2")

Concord.component("pos", function(c, x, y, z)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type_or_nil(z, T_NUM)
	c.x = x
	c.y = y
	c.z = z
	c.orig_x = x
	c.orig_y = y
	c.orig_z = z
end)

Concord.component("ref_pos_vec2", function(c, x, y)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	c.value = vec2(x, y)
end)

Concord.component("size", function(c, w, h)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	c.w = w
	c.h = h
end)

Concord.component("controller_origin", function(c)
	c.x, c.y = nil, nil
	c.vec2 = vec2()
end)
