Concord.component("override_animation")

Concord.component("animation", function(c, obj)
	assert:type(obj, T_TAB)
	c.obj = obj
end)
