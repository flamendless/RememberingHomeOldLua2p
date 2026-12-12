Concord.component("typewriter_timer")

Concord.component("typewriter", function(c, every)
	assert:type(every, T_NUM)
	c.every = every
end)

Concord.component("reflowprint", function(c, width, alignment, speed)
	assert:type(width, T_NUM)
	assert:type(alignment, T_STR)
	assert(Enums.align_mode[alignment], alignment)
	assert:type_or_nil(speed, T_NUM)
	c.width = width
	c.alignment = alignment
	c.dt = 0
	c.current = 1

	c.speed = speed or 2.5
end)
