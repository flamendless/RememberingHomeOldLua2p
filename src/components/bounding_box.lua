Concord.component("bounding_box", function(c, x, y, w, h)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	c.x = x
	c.y = y
	c.w = w
	c.h = h
	c.screen_pos = {
		x = x,
		y = y,
	}
end)
