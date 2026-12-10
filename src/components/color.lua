Concord.component("alpha_range", function(c, min, max)
	assert:type(min, T_NUM)
	assert:type(max, T_NUM)
	c.min = min
	c.max = max
end)

Concord.component("color", function(c, color, original)
	assert:type(color, T_TAB)
	assert:type_or_nil(original, T_TAB)
	c.value = { unpack(color) }
	c.original = original or { unpack(color) }
end)

Concord.component("color_fade_in_out", function(c, duration, count)
	assert:type(duration, T_NUM)
	assert:type_or_nil(count, T_NUM)
	c.duration = duration
	c.count = count or 0
end)

Concord.component("fade_to_black", function(c, duration, delay)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.duration = duration
	c.delay = delay or 0
end)

local c_lc = Concord.component("lerp_colors", function(c, colors, duration, delay)
	assert:type(colors, T_TAB)
	assert:type_or_nil(duration, T_NUM)

	c.index = 1
	c.colors = colors
	c.duration = duration or 1.5
	c.delay = delay or 0.15
end)

function c_lc:serialize()
	return {
		index = self.index,
		colors = self.colors,
		duration = self.duration,
		delay = self.delay,
	}
end

function c_lc:deserialize(data)
	assert:type(data, T_TAB)
	self.index = data.index
	self.colors = data.colors
	self.duration = data.duration
	self.delay = data.delay
end

Concord.component("target_color", function(c, target, duration, delay)
	assert:type(target, T_TAB)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.target = { unpack(target) }
	c.duration = duration
	c.delay = delay or 0
end)

Concord.component("color_fade_in", function(c, duration, delay)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.duration = duration
	c.delay = delay or 0
end)

Concord.component("color_fade_out", function(c, duration, delay)
	assert:type(duration, T_NUM)
	assert:type_or_nil(delay, T_NUM)
	c.duration = duration
	c.delay = delay or 0
end)

Concord.component("fade_in_target_alpha", function(c, alpha)
	assert:type(alpha, T_NUM)
	c.value = alpha
end)

Concord.component("remove_blink_on_end")
Concord.component("blink", function(c, dur, count)
	assert:type(dur, T_NUM)
	assert:type(count, T_NUM)
	c.dur = dur
	c.count = count * 2
	c.completed = 0
end)
