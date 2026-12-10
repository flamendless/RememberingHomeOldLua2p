Concord.component("move_by", function(c, x, y, duration, delay)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.x = x
	c.y = y
	c.duration = duration
	c.delay = delay or 0
end)

Concord.component("move_repeat")

Concord.component("move_to_x", function(c, x_pos, duration, delay)
	assert:type(x_pos, T_NUM)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.target_x = x_pos
	c.duration = duration
	c.delay = delay or 0
end)

Concord.component("move_to_original", function(c, duration, delay)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.duration = duration
	c.delay = delay or 0
end)
