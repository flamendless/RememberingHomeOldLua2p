local Animation = class({
	name = "Animation",
})

local function prepare_clip(clip)
	assert:type(clip, T_TAB)
	assert:type(clip.resource_id, T_STR)
	assert:type(clip.frames, T_TAB)
	assert:type(clip.rows_count, T_NUM)
	assert:type(clip.columns_count, T_NUM)

	clip.spritesheet = Resources.data.images[clip.resource_id]
	assert(clip.spritesheet, clip.resource_id)
	clip.sheet_width, clip.sheet_height = clip.spritesheet:getDimensions()
	clip.frame_width = math.floor(clip.sheet_width / clip.columns_count)
	clip.frame_height = math.floor(clip.sheet_height / clip.rows_count)
	return clip
end

local function prepare_clips(data, mods)
	assert:type(data, T_TAB)
	for _, clip in pairs(data) do
		prepare_clip(clip)
	end
	if mods then
		for tag, v in pairs(mods) do
			assert(data[tag], tag)
			local target = v[1]
			data[target] = tablex.copy(data[tag])
			data[target].is_flipped = true
		end
	end
	return data
end

local function bind_stop_on_last(self)
	if self.stop_on_last then
		self:on("loop", function()
			self:pause_at_end()
		end)
	end
end

function Animation:new(clips, first, is_multi, stop_on_last)
	assert:type(is_multi, T_BOO)
	self.clips = clips
	self.cache = {}
	self.callbacks = {}
	self.is_multi = is_multi
	self.current_tag = nil
	self.base_tag = nil
	self.is_playing = true
	self.is_flipped = false
	self.frame = 1
	self.frame_max = 0
	self.dirty = true
	self.stop_on_last = stop_on_last == true
	self:_build(first, first)
	bind_stop_on_last(self)
end

function Animation.get_multi_by_id(id, tbl)
	assert:type(id, T_STR)
	assert:type(tbl, T_TAB)
	assert(Data.AnimationData[id], id)
	local data, mods = {}, {}
	for _, v in ipairs(tbl) do
		assert:type(v, T_STR)
		data[v] = tablex.copy(Data.AnimationData[id][v])
		mods[v] = { v .. "_left", "flipH" }
	end
	return data, mods
end

function Animation.get(id)
	assert:type(id, T_STR)
	assert(Data.AnimationData[id], id)
	return tablex.copy(Data.AnimationData[id])
end

function Animation.get_sync_data(id)
	assert:type(id, T_STR)
	assert(Data.AnimationSyncData[id], id)
	return tablex.copy(Data.AnimationSyncData[id])
end

function Animation.new_single(clip, stop_on_last)
	prepare_clip(clip)
	return Animation({ default = clip }, "default", false, stop_on_last == true)
end

function Animation.new_multi(data, mods, first)
	assert:type(first, T_STR)
	prepare_clips(data, mods)
	assert(data[first], first)
	return Animation(data, first, true, false)
end

function Animation:set_data(data, mods, first)
	prepare_clips(data, mods)
	if first then
		assert(data[first], first)
	end
	self.clips = data
	self.cache = {}
	self.callbacks = {}
end

function Animation:_build(tag, base_tag)
	local clip = self.clips[tag]
	assert(clip, tag)

	local cached = self.cache[tag]
	local obj_grid, obj_animation
	if cached then
		obj_grid = cached.grid
		obj_animation = cached.animation
	else
		obj_grid = Anim8.newGrid(
			clip.frame_width, clip.frame_height, clip.sheet_width, clip.sheet_height
		)
		obj_animation = Anim8.newAnimation(obj_grid(unpack(clip.frames)), clip.delay, function(_, loops)
			self:_on_loop(loops)
		end)
		if clip.is_flipped then
			obj_animation:flipH()
		end
		self.cache[tag] = { grid = obj_grid, animation = obj_animation }
	end

	self.grid = obj_grid
	self.anim8 = obj_animation
	self.current_tag = tag
	self.base_tag = base_tag or tag
	self.is_flipped = clip.is_flipped == true
	self.frame_max = #obj_animation.frames
	self.frame = obj_animation.position

	if clip.start_frame then
		obj_animation:gotoFrame(clip.start_frame)
	end

	self.dirty = true
	return clip
end

function Animation:_on_loop(loops)
	self:emit("loop", loops)
	if self.callbacks.finish then
		self:emit("finish")
	end
end

function Animation:on(event, fn)
	assert:type(event, T_STR)
	assert:type(fn, T_FUN)
	local cbs = self.callbacks[event]
	if not cbs then
		cbs = {}
		self.callbacks[event] = cbs
	end
	cbs[#cbs + 1] = { fn = fn, once = false }
	return self
end

function Animation:once(event, fn)
	assert:type(event, T_STR)
	assert:type(fn, T_FUN)
	local cbs = self.callbacks[event]
	if not cbs then
		cbs = {}
		self.callbacks[event] = cbs
	end
	cbs[#cbs + 1] = { fn = fn, once = true }
	return self
end

function Animation:off(event)
	assert:type(event, T_STR)
	self.callbacks[event] = nil
	return self
end

function Animation:emit(event, ...)
	assert:type(event, T_STR)
	local cbs = self.callbacks[event]
	if not cbs then
		return
	end
	local keep
	for i = 1, #cbs do
		local cb = cbs[i]
		cb.fn(...)
		if not cb.once then
			keep = keep or {}
			keep[#keep + 1] = cb
		end
	end
	self.callbacks[event] = keep
end

function Animation:play(tag, base_tag, override)
	assert:type(tag, T_STR)
	assert:type_or_nil(base_tag, T_STR)
	if not override and tag == self.current_tag then
		return self
	end
	self.callbacks = {}
	bind_stop_on_last(self)
	self:_build(tag, base_tag)
	self.anim8:gotoFrame(1)
	self.frame = self.anim8.position
	self.anim8:resume()
	self.is_playing = true
	return self
end

function Animation:update(dt)
	assert:type(dt, T_NUM)
	local a = self.anim8
	a:update(dt)
	self.frame = a.position
	self.is_playing = a.status == "playing"
	self:emit("update", dt)
end

function Animation:pause_at_start()
	self.anim8:pauseAtStart()
	self.is_playing = false
	return self
end

function Animation:pause_at_end()
	self.anim8:pauseAtEnd()
	self.is_playing = false
	return self
end

function Animation:pause()
	self.anim8:pause()
	self.is_playing = false
	return self
end

function Animation:goto_frame(n)
	assert(type(n) == T_NUM and n > 0, n)
	self.anim8:gotoFrame(n)
	self.frame = self.anim8.position
	return self
end

function Animation:stop(event)
	assert:type(event, T_STR)
	self.anim8[event](self.anim8)
	self.is_playing = false
	self:emit("finish")
	return self
end

function Animation:resume()
	self.anim8:resume()
	self.is_playing = true
	return self
end

function Animation:invalidate_tag(tag)
	if tag then
		self.cache[tag] = nil
	else
		self.cache = {}
	end
	return self
end

function Animation:current_clip()
	return self.clips[self.current_tag]
end

function Animation:get_quad()
	return self.anim8:getFrameInfo()
end

function Animation:get_frame_info(x, y, r, sx, sy, ox, oy, kx, ky)
	assert:type_or_nil(x, T_NUM)
	assert:type_or_nil(y, T_NUM)
	assert:type_or_nil(r, T_NUM)
	assert:type_or_nil(sx, T_NUM)
	assert:type_or_nil(sy, T_NUM)
	assert:type_or_nil(ox, T_NUM)
	assert:type_or_nil(oy, T_NUM)
	assert:type_or_nil(kx, T_NUM)
	assert:type_or_nil(ky, T_NUM)
	return self.anim8:getFrameInfo(x, y, r, sx, sy, ox, oy, kx, ky)
end

return Animation
