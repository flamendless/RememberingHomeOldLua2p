Concord.component("custom_renderer", function(c, value)
	assert:type(value, T_STR)
	c.value = value
end)
