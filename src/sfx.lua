local Sfx = {}

function Sfx.emit_play(world, preset_id, ctx)
	assert:world(world)
	assert:type(preset_id, T_STR)
	assert:type_or_nil(ctx, T_TAB)
	Data.Sounds.get_preset(preset_id)
	world:emit("play_sfx", preset_id, ctx or {})
end

function Sfx.stop_bgm(world)
	assert:world(world)
	world:emit("stop_bgm")
end

function Sfx.start_bgm(world, preset_id)
	assert:world(world)
	assert:type(preset_id, T_STR)
	Data.Sounds.get_preset(preset_id)
	world:emit("start_bgm", preset_id)
end

return Sfx