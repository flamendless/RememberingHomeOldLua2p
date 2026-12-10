local AsmDust = {}

function AsmDust.emitter(e, key, x, y, w, h, opts)
	assert:entity(e)
	assert:type(key, T_STR)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	assert:type_or_nil(opts, T_TAB)

	e:give("id", key)
		:give("key", key)
		:give("dust", opts)
		:give("pos", x, y)
		:give("size", w, h)
end

return AsmDust
