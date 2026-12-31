local Registry = {
	_ready = false,
	by_state_id = {},
	by_scene = {},
	nodes = {},
	spawn_index = {},
	lights_by_state = {},
	events_by_scene = {},
	atmosphere_by_state = {},
}

local function navigation_to_node(nav, bounds)
	local node = {}
	if bounds then
		node.bounds = bounds
	end
	if nav.default_spawn then
		node.default = nav.default_spawn
	end
	if nav.entries then
		node.entries = nav.entries
	end
	if nav.doors then
		node.doors = nav.doors
	end
	return node
end

local function build_spawn_index(nodes)
	local spawn_index = {}
	for from, node in pairs(nodes) do
		spawn_index[from] = spawn_index[from] or {}
		spawn_index[from].default = node.default
		for k, v in pairs(node.entries or {}) do
			spawn_index[from][k] = v
		end
		for door_id, edge in pairs(node.doors or {}) do
			if nodes[edge.to] and edge.spawn then
				spawn_index[edge.to] = spawn_index[edge.to] or {}
				if DEV and spawn_index[edge.to][from] then
					Log.warn("Rooms: spawn collision entering", edge.to, "from", from, "via door", door_id)
				end
				spawn_index[edge.to][from] = edge.spawn
			end
		end
	end
	return spawn_index
end

function Registry.build()
	assert(not Registry._ready, "RoomRegistry.build() already called")
	assert(Enums, "Enums required before room registry")
	assert(Palette, "Palette required before room registry")
	assert(Data and Data.Visibility, "Data.Visibility required before room registry")
	assert(Data and Data.AtmosphericSpecs, "Data.AtmosphericSpecs required before room registry")

	Data.Ref.set_roots({
		enums = Enums,
		palette = Palette,
		visibility = Data.Visibility,
		atmosphere = Data.AtmosphericSpecs,
		colliders = Data.Colliders,
		sounds = Data.Sounds,
	})

	for state_id, raw in pairs(Data.RoomDocs) do
		local doc = Data.Ref.resolve(raw)
		doc._state_id = state_id
		assert(doc.entities, "missing entities for scene " .. tostring(doc.scene))
		Registry.by_state_id[state_id] = doc
		if not Registry.by_scene[doc.scene] then
			Registry.by_scene[doc.scene] = doc
		end
		Registry.nodes[state_id] = navigation_to_node(doc.navigation, doc.bounds)
		if doc.lights then
			Registry.lights_by_state[state_id] = doc.lights
		end
		if doc.events then
			Registry.events_by_scene[doc.scene] = doc.events
		end
		if doc.atmosphere then
			local key = doc.atmosphere
			if type(key) == T_STR then
				Registry.atmosphere_by_state[state_id] = Data.AtmosphericSpecs[key]
			else
				Registry.atmosphere_by_state[state_id] = doc.atmosphere
			end
		end
	end

	Registry.spawn_index = build_spawn_index(Registry.nodes)

	if DEV then
		for from, node in pairs(Registry.nodes) do
			for door_id, edge in pairs(node.doors or {}) do
				if not Registry.nodes[edge.to] then
					Log.warn("Rooms: door", door_id, "in", from, "targets unknown room", tostring(edge.to))
				end
			end
		end
	end

	Registry._ready = true
end

function Registry.get_by_state(state_id)
	assert:ready(Registry._ready)
	return Registry.by_state_id[state_id]
end

function Registry.get_by_scene(scene)
	assert:ready(Registry._ready)
	return Registry.by_scene[scene]
end

function Registry.get_node(state_id)
	assert:ready(Registry._ready)
	return Registry.nodes[state_id]
end

function Registry.get_spawn_index()
	assert:ready(Registry._ready)
	return Registry.spawn_index
end

function Registry.get_lights(state_id)
	assert:ready(Registry._ready)
	return Registry.lights_by_state[state_id]
end

function Registry.get_events(scene)
	assert:ready(Registry._ready)
	return Registry.events_by_scene[scene]
end

return Registry