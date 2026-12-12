

Concord.component("bg")
Concord.component("array_image")

Concord.component("room_bg", function(c, key)
	assert:type(key, T_STR)
	c.key = key
end)

local c_sprite = Concord.component("sprite", function(c, resource_id, container)
	assert:type(resource_id, T_STR)
	assert:type_or_nil(container, T_STR)
	if container then
		assert(Enums.resource_bucket[container], container)
	end
	c.resource_id = resource_id
	c.container = container or Enums.resource_bucket.images
	c.image = Resources.data[c.container][resource_id]
	c.iw, c.ih = c.image:getDimensions()
end)

function c_sprite:serialize()
	return {
		resource_id = self.resource_id,
		container = self.container,
	}
end

function c_sprite:deserialize(data)
	assert:type(data, T_TAB)
	self:__populate(data.resource_id, data.container)
end

--TODO: (Brandon) remove with fog?
Log.debug("TODO:", "(Brandon) remove with fog?")
local c_noise_tex = Concord.component("noise_texture", function(c, w, h)
	assert:type(w, T_NUM)
	assert:type(h, T_NUM)
	c.w = w
	c.h = h
	c.texture = love.graphics.newImage(Image.generate_noise(w, h))
	c.texture:setWrap(Enums.texture_wrap["repeat"], Enums.texture_wrap["repeat"])
	c.texture:setFilter(Enums.texture_filter.linear, Enums.texture_filter.linear)
end)

function c_noise_tex:serialize()
	return {
		w = self.w,
		h = self.h,
	}
end

function c_noise_tex:deserialize(data)
	assert:type(data, T_TAB)
	self:__populate(data.w, data.h)
end
