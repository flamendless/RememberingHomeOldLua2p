Concord.component("flashlight")
Concord.component("flashlight_light")

Concord.component("battery", function(c, pct)
	if pct then
		assert((type(pct) == "number" and pct > 0 and pct <= 100), pct)
	end
	c.pct = pct
	c.orig_pct = pct
end)

local c_bs = Concord.component("battery_state", function(c, state)
	c.value = state
end)

function c_bs:set(state)
	self.value = state
end

Concord.component("fl_spawn_offset", function(c, x, y)
	assert:type_or_nil(x, T_NUM)
	assert:type_or_nil(y, T_NUM)

	c.x = x or 0
	c.y = y or 0
	c.dy = 0
	c.orig_x = c.x
	c.orig_y = c.y
	c.orig_dy = c.dy
end)
