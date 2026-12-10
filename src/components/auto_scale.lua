Concord.component("auto_scale", function(c, tw, th, is_proportion, is_floored)
	assert:type(tw, T_NUM)
	assert:type(th, T_NUM)
	assert:type_or_nil(is_proportion, T_BOO)
	assert:type_or_nil(is_floored, T_BOO)
	c.tw = tw
	c.th = th
	c.is_proportion = is_proportion or false
	c.is_floored = is_floored or false
end)
