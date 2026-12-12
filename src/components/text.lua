Concord.component("target_text", function(c, text)
	assert:type(text, T_STR)
	c.value = text
end)

Concord.component("text", function(c, text)
	assert:type(text, T_STR)
	c.value = text
end)

Concord.component("text_t", function(c, t)
	assert:type(t, T_TAB)
	c.value = t
	c.current_index = 1
	c.max_n = #t
end)

Concord.component("textf", function(c, limit, align)
	assert:type(limit, T_NUM)
	assert:type(align, T_STR)
	assert(Enums.align_mode[align], align)
	c.limit = limit
	c.align = align
end)

local c_static_text = Concord.component("static_text", function(c, text)
	assert:type(text, T_STR)
	c.value = text
	c.obj = nil
end)

function c_static_text:serialize()
	return {
		value = self.value,
	}
end

function c_static_text:deserialize(data)
	assert:type(data, T_TAB)
	self:__populate(data.value)
end
