--TODO: (Brandon) make parallax stop system signal?
Log.debug("TODO: (Brandon) make parallax stop system signal?")
Concord.component("parallax_stop")

Concord.component("parallax", function(c, vx, vy)
	assert:type(vx, T_NUM)
	assert:type(vy, T_NUM)
	c.vx = vx
	c.vy = vy
end)

Concord.component("parallax_multi_sprite", function(c, tag)
	assert:type(tag, T_STR)
	c.value = tag
end)

Concord.component("parallax_gap", function(c, gap)
	assert:type(gap, T_NUM)
	c.value = gap
end)
