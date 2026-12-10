Concord.component("glow_disabled")
Concord.component("glow_blocker")
Concord.component("glow_blocker_disabled")

Concord.component("billboard_glow", function(c, intensity, size)
	assert:type(intensity, T_NUM)
	assert:type(size, T_NUM)
	c.intensity = intensity
	c.size = size
	c.orig_intensity = c.intensity
end)

Concord.component("glow_flicker", function(c, chance, offset)
	assert:type(chance, T_NUM)
	assert:type(offset, T_NUM)
	c.chance = chance
	c.offset = offset
end)

Concord.component("glow_pulse", function(c, speed, amplitude)
	assert:type(speed, T_NUM)
	assert:type(amplitude, T_NUM)
	c.speed = speed
	c.amplitude = amplitude
	c.time = 0
end)

Concord.component("glow_group", function(c, id)
	assert(Enums.glow_group[id], id)
	c.id = id
end)
