local Preloader = {
	percent = 0,
}

local keys = {
	[Enums.resource_bucket.images] = "newImage",
	[Enums.resource_bucket.image_data] = "newImageData",
	[Enums.resource_bucket.array_images] = "newArrayImage",
	[Enums.resource_bucket.sources] = "newSource",
	[Enums.resource_bucket.fonts] = "newFont",
}

function Preloader.start(resources, container, on_complete)
	assert:type(resources, T_TAB)
	assert:type(container, T_TAB)
	assert:type(on_complete, T_FUN)
	Preloader.percent = 0
	local i = 1
	local data = {}
	local userdata = {}
	for kind, t in pairs(resources) do
		for j = 1, #t do
			local id, path, font_size, font_sub = unpack(t[j])
			local stub = false

			if kind == Enums.resource_bucket.images or kind == Enums.resource_bucket.image_data then
				data[i] = { keys[kind], path }
			elseif kind == Enums.resource_bucket.array_images then
				data[i] = { keys[kind], { path } }
			elseif kind == Enums.resource_bucket.sources then
				--TODO: all sources are stubs for now
				-- local source_type = t[j][3] or Enums.audio_source_type.static
				-- data[i] = { keys[kind], path, source_type }
				stub = true
			elseif kind == Enums.resource_bucket.fonts then
				if not font_sub then
					id = id .. "_" .. font_size
				end
				data[i] = { keys[kind], path, font_size }
			end

			if not stub and data[i] then
				userdata[i] = id
				i = i + 1
			end
		end
	end

	Preloader.load(data, userdata, container, on_complete)
end

function Preloader.load(data, userdata, container, on_complete)
	assert:type(data, T_TAB)
	if #data == 0 then
		on_complete()
		return
	end
	local preloader = Lily.loadMulti(data)
	preloader:setUserData(userdata)
	preloader:onLoaded(function(_, _, _)
		local to_load = preloader:getCount()
		local completed = preloader:getLoadedCount()
		Preloader.percent = (completed / to_load) * 100
	end)

	preloader:onComplete(function(id, tbl_data)
		for i, tbl in ipairs(tbl_data) do
			local pid = id[i]
			local pdata = tbl[1]
			local data_type = pdata:type()

			if data_type == "Image" then
				local tt = pdata:getTextureType()
				pdata:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
				if tt == "array" then
					assert:type(container[Enums.resource_bucket.array_images], T_TAB)
					container[Enums.resource_bucket.array_images][pid] = pdata
				end
				assert:type(container[Enums.resource_bucket.images], T_TAB)
				container[Enums.resource_bucket.images][pid] = pdata
			elseif data_type == "ImageData" then
				assert:type(container[Enums.resource_bucket.image_data], T_TAB)
				container[Enums.resource_bucket.image_data][pid] = pdata
			elseif data_type == "Source" then
				assert:type(container[Enums.resource_bucket.sources], T_TAB)
				container[Enums.resource_bucket.sources][pid] = pdata
			elseif data_type == "Font" then
				assert:type(container[Enums.resource_bucket.fonts], T_TAB)
				pdata:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
				container[Enums.resource_bucket.fonts][pid] = pdata
			end

			local str = string.format("Loaded: #%i - %s : %s", i, data_type, pid)
			Log.trace(str)
		end

		on_complete()
	end)
end

return Preloader
