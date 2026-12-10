local c_attach_to = Concord.component("attach_to", function(c, e_target)
	assert(e_target.__isEntity, e_target)
	e_target:ensure("key")
	c.key = e_target:get("key").value
end)

function c_attach_to:serialize()
	return { key = self.key }
end

function c_attach_to:deserialize(data)
	assert:type(data, T_TAB)
	self.key = data.key
end

Concord.component("attach_to_offset", function(c, ox, oy)
	assert:type(ox, T_NUM)
	assert:type(oy, T_NUM)
	c.ox = ox
	c.oy = oy
end)

Concord.component("attach_to_spawn_point", function(c, x, y)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	c.x = x
	c.y = y
end)
