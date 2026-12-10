Concord.component("lighter_flame", function(c, power)
	assert:type(power, T_NUM)
	c.power = power
	c.orig_power = power
end)
