Concord.component("trigger_enabled")

Concord.component("trigger", function(c, dir, once, mode)
	if dir ~= nil then
		assert(dir == -1 or dir == 1, dir)
	end
	if mode ~= nil then
		assert(Enums.trigger_mode[mode], mode)
	end

	local resolved_mode = mode
	if not resolved_mode then
		if dir ~= nil then
			resolved_mode = Enums.trigger_mode.passed
		else
			resolved_mode = Enums.trigger_mode.collide
		end
	end

	c.once = once ~= false
	c.dir = dir
	c.mode = resolved_mode
	c.fired = false
	c.pass_count = 0
	c.stay_timer = 0
	c.inside = false
	c.dir_satisfied = false
end)

Concord.component("trigger_passes_required", function(c, count)
	assert:type(count, T_NUM)
	assert(count > 0, count)
	c.value = count
end)

Concord.component("trigger_stay_duration", function(c, duration)
	assert:type(duration, T_NUM)
	assert(duration > 0, duration)
	c.value = duration
end)

Concord.component("on_trigger", function(c, signal, ...)
	assert:type(signal, T_STR)
	c.signal = signal
	c.args = { ... }
end)