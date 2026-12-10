Concord.component("light_disabled")
Concord.component("player_ambient_light")

Concord.component("light_id", function(c, n)
	assert:type(n, T_NUM)
	c.value = n
end)

Concord.component("light_group", function(c, id)
	assert(Enums.light_group[id], id)
	c.value = id
end)

Concord.component("light_switch_id", function(c, id)
	assert:type(id, T_STR)
	c.value = id
end)

Concord.component("point_light", function(c, size)
	assert:type(size, T_NUM)
	c.value = size
	c.orig_value = size
end)

Concord.component("light_dir", function(c, t)
	assert:type(t, T_TAB)
	c.value = t
	c.orig_value = tablex.copy(t)
end)

Concord.component("diffuse", function(c, t)
	assert:type(t, T_TAB)
	c.value = t
	c.orig_value = tablex.copy(t)
end)

Concord.component("light_rings", function(c, opts)
	assert:type_or_nil(opts, T_TAB)
	opts = opts or {}
	c.count = opts.count or 5
	c.strength = opts.strength or 0.35
	c.power = opts.power or 1.0
	c.inner = opts.inner or 0.06
	c.outer = opts.outer or 0.92
end)

Concord.component("light_fading", function(c, amount, dir)
	assert:type(amount, T_NUM)
	assert((type(dir) == "number" and (dir == -1 or dir == 1)), dir)
	c.amount = amount
	c.dir = dir
end)

Concord.component("d_light_flicker_remove_after")
Concord.component("d_light_flicker_sure_on_after")
Concord.component("d_light_flicker", function(c, during, on_chance, off_chance)
	assert:type(during, T_NUM)
	assert((type(on_chance) == "number" and on_chance >= 0 and on_chance <= 1), on_chance)
	assert((type(off_chance) == "number" and off_chance >= 0 and off_chance <= 1), off_chance)
	c.during = during
	c.on_chance = on_chance
	c.off_chance = off_chance
end)

Concord.component("d_light_flicker_repeat", function(c, count, delay)
	assert:type_or_nil(count, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.count = count or 0
	c.delay = delay or 0
	c.inf = c.count == -1
end)
