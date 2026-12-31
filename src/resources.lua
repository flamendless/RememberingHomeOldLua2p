local Resources = {
	meta = {},
	data = {},
}

local mt = {}
mt.__index = function(t, i)
	local id
	for k, v in pairs(Resources.data) do
		if t == v then
			id = k
			break
		end
	end
	error(i .. " is invalid key for Resources:" .. id .. " for state " .. (GameStates.current_id or ""))
end

Resources.meta = Data.ResourcesList

function Resources.get_meta(key)
	assert:type(key, T_STR)
	local src = Resources.meta[key]
	assert(src, "key " .. key .. " is invalid")
	local t = tablex.copy(src)

	t[Enums.resource_bucket.images] = tablex.append(
		{},
		src[Enums.resource_bucket.images],
		src[Enums.resource_bucket.array_images]
	)
	t[Enums.resource_bucket.array_images] = nil

	return t
end

function Resources.set_resources(t)
	assert:type(t, T_TAB)
	tablex.clear(Resources.data)
	assert(#Resources.data == 0, Resources.data)
	for k, _ in pairs(t) do
		Resources.data[k] = t[k]

		setmetatable(Resources.data[k], mt)
	end
end

function Resources.copy_array_images(resources)
	assert:type(resources, T_TAB)
	for k, v in pairs(resources[Enums.resource_bucket.array_images]) do
		resources[Enums.resource_bucket.images][k] = v
	end
end

function Resources.clean()
	for k, t in pairs(Resources.data) do
		for name, _ in pairs(t) do
			if not Cache.has_resource(name) then
				Resources.data[k][name]:release()
				Resources.data[k][name] = nil
				Log.trace("Cleaned:", k, name)
			else
				Log.trace("Cached, skipping:", k, name)
			end
		end
		Resources.data[k] = nil
	end

	Cache.clean_resources()
end

return Resources
