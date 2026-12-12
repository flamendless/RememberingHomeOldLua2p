local RandomizeUV = Concord.system({
	pool_room_item = { "room_item", "atlas" },
})

function RandomizeUV:init(world)
	assert:world(world)
	self.world = world
	self.orig_data = {}
	self.has_randomized = false
	self.power = 8
end

function RandomizeUV:update(dt)
	assert:type(dt, T_NUM)
	if not self.has_randomized then
		return
	end
	for _, e in ipairs(self.pool_room_item) do
		local quad = e:get("quad")
		local dx = love.math.random() < 0.5 and -self.power or self.power
		local dy = love.math.random() < 0.5 and -self.power or self.power
		local x, y = quad.info.x, quad.info.y
		x = x + dt * dx
		y = y + dt * dy
		quad.quad:setViewport(x, y, quad.info.w, quad.info.h)
	end
end

function RandomizeUV:randomize_uv()
	Log.info("Randomizing UV for room items")
	local choices = {}
	for i, e in ipairs(self.pool_room_item) do
		local id = e:get("id")
		local quad = e:get("quad")
		choices[i] = { id = id.value, info = quad.info }
	end

	for _, e in ipairs(self.pool_room_item) do
		local id = e:get("id")
		local quad = e:get("quad")
		if not self.orig_data[id.value] then
			self.orig_data[id.value] = tablex.copy(quad.info)
		end

		local other = tablex.take_random(choices)
		self.world:emit("update_atlas", e, other.info)
	end
	self.has_randomized = true
end

function RandomizeUV:reset_uv()
	if not self.has_randomized then
		return
	end
	Log.info("Resetting UV for room items")
	for _, e in ipairs(self.pool_room_item) do
		local id = e:get("id")
		assert(self.orig_data[id.value], id.value .. " is missing orig quad data")
		self.world:emit("update_atlas", e, self.orig_data[id.value])
	end
	tablex.clear(self.orig_data)
	self.has_randomized = false
end

function RandomizeUV:multi_randomize_uv(dur, chance)
	assert((type(dur) == T_NUM and dur > 0), dur)
	assert((type(chance) == T_NUM and chance > 0), chance)
	Timer.during(dur, function()
		local r = love.math.random()
		if r <= chance then
			self:randomize_uv()
		end
	end)
end

function RandomizeUV:debug_update(dt)
	assert:type(dt, T_NUM)
	if not self.debug_show then
		return
	end
	self.debug_show = Slab.BeginWindow("randomize_uv", {
		Title = "RandomizeUV",
		IsOpen = self.debug_show,
		ConstrainPosition = GameLayout.active(),
	})
	if Slab.Button("randomize") then
		self:randomize_uv()
	end
	if Slab.Button("multi randomize") then
		self:multi_randomize_uv(3, 0.3)
	end
	if Slab.Button("reset") then
		self:reset_uv()
	end
	Slab.EndWindow()
end

return RandomizeUV
