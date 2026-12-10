Concord.component("ui_element")

Concord.component("layer", function(c, id, n)
	assert:type(id, T_STR)
	assert:type_or_nil(n, T_NUM)
	c.id = id
	c.n = n or 0
end)
