Concord.component("trigger_enabled")

Concord.component("trigger", function(c, dir, once)
	if dir ~= nil then
		assert(dir == -1 or dir == 1, dir)
	end
	c.once = once ~= false
	c.dir = dir
	c.fired = false
end)

Concord.component("on_trigger", function(c, signal, ...)
	assert:type(signal, "string")
	c.signal = signal
	c.args = { ... }
end)