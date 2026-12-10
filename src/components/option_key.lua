Concord.component("option_key", function(c, id, page)
	assert:type(id, T_NUM)
	assert:type(page, T_NUM)
	c.id = id
	c.page = page
end)

Concord.component("option_disabled")
