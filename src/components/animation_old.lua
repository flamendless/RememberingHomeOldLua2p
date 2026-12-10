Concord.component("override_animation")

local c_anim = Concord.component("animation_old", function(c, stop_on_last)
	assert:type_or_nil(stop_on_last, T_BOO)
	c.grid = nil
	c.anim8 = nil
	c.base_tag = "default"
	c.current_tag = "default"
	c.is_playing = true
	c.stop_on_last = (stop_on_last == true) and true or false
end)

function c_anim:serialize()
	return {
		base_tag = self.base_tag,
		current_tag = self.current_tag,
		is_playing = self.is_playing,
		stop_on_last = self.stop_on_last,
	}
end

function c_anim:deserialize(data)
	assert:type(data, T_TAB)
	self:__populate(data.stop_on_last)
end

Concord.component("change_animation_tag_old", function(c, new_tag, override)
	assert:type(new_tag, T_STR)
	assert:type_or_nil(override, T_BOO)
	c.new_tag = new_tag
	c.override = override
end)

Concord.component("animation_pause_at_old", function(c, at_frame)
	if type(at_frame) == "string" then
		assert(Enums.pause_at[at_frame], "Invalid 'at_frame'. Got " .. at_frame)
	end
	c.at_frame = at_frame
end)

Concord.component("animation_stop_old", function(c, event)
	assert:type(event, T_STR)
	c.event = event
end)

Concord.component("current_frame", function(c, max)
	if max then
		assert((type(max) == "number" and max > 0), max)
	end
	c.value = 0
	c.max = max
end)

Concord.component("animation_ev_update_old", function(c, ev_update)
	assert:type(ev_update, T_STR)
	c.value = ev_update
end)
