Concord.component("z_index", function(c, z, sortable)
	assert:type(z, T_NUM)
	assert:type_or_nil(sortable, T_BOO)
	c.value = z
	c.sortable = sortable ~= false
end)
