Concord.component("usable_with_item")
Concord.component("item_preview")
Concord.component("room_item")

Concord.component("item_id", function(c, id)
	assert:type(id, T_STR)
	c.value = Enums.item[id]
end)

Concord.component("item", function(c, id, name, desc)
	assert:type(id, T_STR)
	assert:type(name, T_STR)
	assert:type(desc, T_STR)
	c.id = id
	c.name = name
	c.desc = desc
end)
