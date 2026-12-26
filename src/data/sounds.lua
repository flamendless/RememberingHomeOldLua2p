local Sounds = {}

Sounds.presets = {
	generator_running = {
		kind = "loop",
		source = "generator_running",
		volume = 0.35,
		autoplay = true,
	},
	generator_start = {
		kind = "oneshot",
		source = "car_power",
	},
	lightning_static = {
		kind = "oneshot",
		source = "static",
		volume = 0.2,
		on_player = true,
	},
	ambient_static = {
		kind = "oneshot",
		source = "static",
		volume = 0.3,
		on_player = true,
	},
	scene_bgm_test = {
		kind = "bgm",
		source = "static",
		volume = 0.12,
	},
}

function Sounds.get_preset(preset_id)
	assert:type(preset_id, T_STR)
	local preset = Sounds.presets[preset_id]
	assert(preset, "unknown sound preset: " .. preset_id)
	assert(Enums.sfx_kind[preset.kind], preset.kind)
	assert(Enums.sfx[preset.source], preset.source)
	return preset
end

function Sounds.play_args(preset)
	assert:type(preset, T_TAB)
	local source_key = preset.source
	assert(Enums.sfx[source_key], source_key)
	local source_id = Enums.sfx[source_key]
	local kind = preset.kind
	local opts = {}

	if kind == Enums.sfx_kind.loop then
		opts.persist = true
		opts.loop = true
		opts.autoplay = preset.autoplay ~= false
	elseif kind == Enums.sfx_kind.bgm then
		opts.loop = true
		opts.relative = true
	end

	for key, value in pairs(preset) do
		if key ~= "source" and key ~= "kind" then
			opts[key] = value
		end
	end

	return source_id, opts, kind
end

if DEV then
	for id in pairs(Sounds.presets) do
		assert(Sounds.get_preset(id), id)
	end
end

return Sounds