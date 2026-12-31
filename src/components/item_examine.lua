Concord.component("item_examine", function(c, data)
	assert:type(data, T_TAB)
	assert(#data > 0, "item_examine requires at least one page resource id")
	if DEV then
		for _, id in ipairs(data) do
			assert:type(id, T_STR)
		end
	end
	c.data = data
end)