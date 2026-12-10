Concord.component("speed", function(c, vx, vy)
	assert:type_or_nil(vx, T_NUM)
	assert:type_or_nil(vy, T_NUM)
	c.vx = vx or 0
	c.vy = vy or 0
end)

Concord.component("speed_data", function(c, speed_data)
	assert:type_or_nil(speed_data, T_TAB)

	for _, v in ipairs(speed_data) do
		assert:type(v.x, T_NUM)
		assert:type(v.y, T_NUM)
	end

	c.speed_data = speed_data
end)

Concord.component("hspeed", function(c, hspeed)
	assert:type(hspeed, T_NUM)
	c.value = hspeed
end)
