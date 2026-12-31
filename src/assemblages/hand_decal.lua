local HandDecal = {}

HandDecal.HAND_TEX = 64
HandDecal.FRAME_COUNT = 6
HandDecal.KEY_LABEL_REFERENCE_SCALE = 0.85
HandDecal.UI_HINT = {
	hand_scale = 1.05,
	uv_scale = 1.0,
	margin = 20,
	below_gap = 16,
	effects = {
		blood_amount = 0.65,
		damage_amount = 0.5,
		distort_amount = 0.6,
	},
	item_examine = {
		drift_speed = 5.6,
		drift_amount = 0.21,
		damage_drift_amount = 0.4,
	},
}
HandDecal.KEY_LABEL_OFFSET = { x = 3, y = 5 }

function HandDecal.ui_hint_hand_opts(x, y)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	return {
		x = x,
		y = y,
		scale = HandDecal.UI_HINT.hand_scale,
		uv_scale = HandDecal.UI_HINT.uv_scale,
		rotation = 0,
		blood_amount = HandDecal.UI_HINT.effects.blood_amount,
		damage_amount = HandDecal.UI_HINT.effects.damage_amount,
		distort_amount = HandDecal.UI_HINT.effects.distort_amount,
		ui_element = true,
	}
end

function HandDecal.ui_hint_anchor(wl, wt, ww, wh, h_anchor)
	assert:type(wl, T_NUM)
	assert:type(wt, T_NUM)
	assert:type(ww, T_NUM)
	assert:type(wh, T_NUM)
	assert:type(h_anchor, T_STR)
	assert(
		h_anchor == Enums.anchor.left
			or h_anchor == Enums.anchor.center
			or h_anchor == Enums.anchor.right,
		h_anchor
	)
	local half = HandDecal.HAND_TEX * HandDecal.UI_HINT.hand_scale * 0.5
	local y = wt + wh - HandDecal.UI_HINT.margin - half
	local x
	if h_anchor == Enums.anchor.left then
		x = wl + HandDecal.UI_HINT.margin + half
	elseif h_anchor == Enums.anchor.center then
		x = wl + ww * 0.5
	else
		x = wl + ww - HandDecal.UI_HINT.margin - half
	end
	return x, y
end

function HandDecal.ui_hint_below_rect(lx, ly, lw, lh, h_anchor, gap)
	assert:type(lx, T_NUM)
	assert:type(ly, T_NUM)
	assert:type(lw, T_NUM)
	assert:type(lh, T_NUM)
	assert:type(h_anchor, T_STR)
	assert:type_or_nil(gap, T_NUM)
	assert(
		h_anchor == Enums.anchor.left
			or h_anchor == Enums.anchor.center
			or h_anchor == Enums.anchor.right,
		h_anchor
	)
	gap = gap or HandDecal.UI_HINT.below_gap
	local half = HandDecal.HAND_TEX * HandDecal.UI_HINT.hand_scale * 0.5
	local y = ly + lh + gap + half
	local x
	if h_anchor == Enums.anchor.left then
		x = lx + half
	elseif h_anchor == Enums.anchor.center then
		x = lx + lw * 0.5
	else
		x = lx + lw - half
	end
	return x, y
end

function HandDecal.set_ui_hint_opacity(hand, label, opacity)
	assert:entity(hand)
	assert:entity(label)
	assert:type(opacity, T_NUM)
	assert(hand:has("decals_shaders"), hand)
	assert(label:has("color"), label)
	local data = hand:get("decals_shaders").data
	Flux.remove_by_object(data)
	data.opacity = opacity
	label:get("color").value[4] = opacity
end

function HandDecal.tick_ui_hint_shader(hand)
	assert:entity(hand)
	assert(hand:has("decals_shaders") and hand:has("ui_hint_anim"), hand)
	local anim = hand:get("ui_hint_anim")
	local data = hand:get("decals_shaders").data
	local t = data.time
	local speed = anim.drift_speed
	local blood_amp = anim.drift_amount
	local damage_amp = anim.damage_drift_amount
	local base = HandDecal.UI_HINT.effects
	data.blood_amount = math.min(
		1,
		math.max(0, base.blood_amount * (1 + blood_amp * math.sin(t * speed)))
	)
	data.damage_amount = math.min(
		1,
		math.max(0, base.damage_amount * (1 + damage_amp * math.sin(t * speed + 0.9)))
	)
end

function HandDecal.start_ui_hint_anim(hand, drift_speed, drift_amount, damage_drift_amount)
	assert:entity(hand)
	assert:type_or_nil(drift_speed, T_NUM)
	assert:type_or_nil(drift_amount, T_NUM)
	assert:type_or_nil(damage_drift_amount, T_NUM)
	assert(hand:has("decals_shaders"), hand)
	if hand:has("ui_hint_anim") then
		return
	end
	if drift_speed == nil and drift_amount == nil and damage_drift_amount == nil then
		hand:give("ui_hint_anim")
	else
		hand:give("ui_hint_anim", drift_speed, drift_amount, damage_drift_amount)
	end
	local data = hand:get("decals_shaders").data
	Flux.remove_by_object(data)
	data.opacity = 1
end

function HandDecal.stop_ui_hint_anim(hand, label)
	assert:entity(hand)
	if label ~= nil then
		assert:entity(label)
	end
	assert(hand:has("decals_shaders"), hand)
	hand:remove("ui_hint_anim")
	local data = hand:get("decals_shaders").data
	Flux.remove_by_object(data)
	data.opacity = 0
	data.frame = 1
	local base = HandDecal.UI_HINT.effects
	data.blood_amount = base.blood_amount
	data.damage_amount = base.damage_amount
	data.distort_amount = base.distort_amount
	if label and label:has("color") then
		label:get("color").value[4] = 0
	end
end

function HandDecal.create_ui_hint_pair(world, label_text, opts)
	assert:world(world)
	assert:type(label_text, T_STR)
	assert:type(opts, T_TAB)
	assert:type(opts.id, T_STR)
	assert:type(opts.x, T_NUM)
	assert:type(opts.y, T_NUM)
	assert:type_or_nil(opts.key, T_STR)
	assert:type_or_nil(opts.label_id, T_STR)
	assert:type_or_nil(opts.label_key, T_STR)
	assert:type_or_nil(opts.start_hidden, T_BOO)
	assert:type_or_nil(opts.skip, T_BOO)

	local hand_opts = HandDecal.ui_hint_hand_opts(opts.x, opts.y)
	hand_opts.id = opts.id
	hand_opts.key = opts.key or opts.id
	if opts.skip then
		hand_opts.skip = true
	end

	local hand = Concord.entity(world):assemble(HandDecal.create, hand_opts)

	local label_id = opts.label_id or (opts.id .. "_label")
	local label = HandDecal.create_key_label(world, label_text, {
		id = label_id,
		key = opts.label_key or label_id,
		x = opts.x,
		y = opts.y,
		hand_scale = HandDecal.UI_HINT.hand_scale,
		ui_element = true,
		skip = opts.skip,
	})

	if opts.start_hidden then
		hand:give("hidden")
		label:give("hidden")
	end

	return hand, label
end

local DEFAULTS = {
	scale = 0.4,
	rotation = 0,
	opacity = 0,
	blood_amount = 0,
	damage_amount = 0,
	distort_amount = 0,
	z_index = MAX_Z,
	color = Palette.diffuse.hand_decals,
}

function HandDecal.create(e, opts)
	opts = opts or {}
	assert:type(opts.x, T_NUM)
	assert:type(opts.y, T_NUM)

	local scale = opts.scale or DEFAULTS.scale
	local uv_scale = opts.uv_scale or scale
	local id = opts.id or "hand_decal"

	e:give("id", id)
		:give("key", opts.key or id)
		:give("z_index", opts.z_index or DEFAULTS.z_index)
		:give("pos", opts.x, opts.y, opts.z)
		:give("color", opts.color or DEFAULTS.color)
		:give("decals", Enums.decals.hand)
		:give("decals_shaders", Enums.shaders.hand, {
			time = 0,
			frame = 1,
			opacity = opts.opacity or DEFAULTS.opacity,
			blood_amount = opts.blood_amount or DEFAULTS.blood_amount,
			damage_amount = opts.damage_amount or DEFAULTS.damage_amount,
			distort_amount = opts.distort_amount or DEFAULTS.distort_amount,
			scale = { scale, scale },
			uv_scale = uv_scale,
			rotation = opts.rotation or DEFAULTS.rotation,
		})

	if opts.ui_element then
		e:give("ui_element")
	end
	if opts.skip then
		e:give("skip")
	end

	return e
end

function HandDecal.fade_in(e, target_opacity, duration, delay)
	assert:entity(e)
	assert:type(duration, T_NUM)
	assert:type(delay, T_NUM)
	assert(e.__isEntity and e:has("decals_shaders"))
	local decals_shaders = e:get("decals_shaders")
	local data = decals_shaders.data
	Flux.remove_by_object(data)
	return Flux.to(data, duration, { opacity = target_opacity }):delay(delay or 0)
end

function HandDecal.fade_out(e, duration, on_complete)
	assert:entity(e)
	assert:type(duration, T_NUM)
	assert:type_or_nil(on_complete, T_FUN)
	assert(e:has("decals_shaders"), e)
	local decals_shaders = e:get("decals_shaders")
	local data = decals_shaders.data
	Flux.remove_by_object(data)
	return Flux.to(data, duration, { opacity = 0 }):oncomplete(function()
		e:destroy()
		if on_complete then
			on_complete()
		end
	end)
end

function HandDecal.pulse_opacity(e, duration, count, min_opacity, max_opacity)
	assert:entity(e)
	assert:type(duration, T_NUM)
	assert:type(count, T_NUM)
	assert(e.__isEntity and e:has("decals_shaders"))
	min_opacity = min_opacity or 0
	max_opacity = max_opacity or 1
	count = count or 0

	local decals_shaders = e:get("decals_shaders")
	local data = decals_shaders.data
	Flux.remove_by_object(data)
	local cycles = 0
	local fade_in, fade_out

	local infinite = not count or count <= 0

	fade_out = function()
		Flux.to(data, duration, { opacity = min_opacity }):oncomplete(function()
			cycles = cycles + 1
			if not infinite and cycles >= count * 2 then
				return
			end
			fade_in()
		end)
	end

	fade_in = function()
		Flux.to(data, duration, { opacity = max_opacity }):oncomplete(function()
			cycles = cycles + 1
			if not infinite and cycles >= count * 2 then
				return
			end
			fade_out()
		end)
	end

	if data.opacity >= max_opacity then
		fade_out()
	else
		fade_in()
	end
end

function HandDecal.set_progress(e, progress, base_opacity, label, opts)
	assert:entity(e)
	assert:type(progress, T_NUM)
	assert:type_or_nil(base_opacity, T_NUM)
	if label ~= nil then
		assert:entity(label)
	end
	assert:type_or_nil(opts, T_TAB)
	if not e or not e:has("decals_shaders") then
		return
	end
	opts = opts or {}
	progress = mathx.clamp(progress, 0, 1)
	base_opacity = base_opacity or 0.9
	local decals_shaders = e:get("decals_shaders")
	local data = decals_shaders.data
	if opts.animate_frame ~= false then
		data.frame = math.min(
			HandDecal.FRAME_COUNT,
			math.max(1, 1 + math.floor(progress * HandDecal.FRAME_COUNT))
		)
	end
	local opacity = base_opacity
	if opts.fade_opacity then
		opacity = base_opacity * (1 - progress)
	end
	data.opacity = opacity
	data.blood_amount = progress
	data.damage_amount = progress
	data.distort_amount = progress

	if label and label:has("color") then
		local label_color = label:get("color")
		label_color.value[4] = opacity
	end
end

function HandDecal.key_label_scale(hand_scale)
	return hand_scale / HandDecal.KEY_LABEL_REFERENCE_SCALE
end

function HandDecal.create_key_label(world, text, opts)
	opts = opts or {}
	assert:type(text, T_STR)

	local hand_scale = opts.hand_scale or HandDecal.KEY_LABEL_REFERENCE_SCALE
	local text_scale = HandDecal.key_label_scale(hand_scale)
	local id = opts.id or "hand_key_label"
	local e = Concord.entity(world)
		:give("id", id)
		:give("key", opts.key or id)
		:give("static_text", text)
		:give("font", "ui")
		:give("pos", opts.x or 0, opts.y or 0)
		:give("color", { 1, 1, 1, opts.opacity or 0 })
		:give("transform", 0, text_scale, text_scale, 0.5, 0.5)
		:give("z_index", opts.z_index or MAX_Z)

	if opts.ui_element then
		e:give("ui_element")
	end
	if opts.skip then
		e:give("skip")
	end

	return e
end

function HandDecal.sync_key_label(hand, label, camera, ox, oy)
	assert:entity(hand)
	assert:entity(label)
	assert(hand:has("decals_shaders"), hand)
	assert(label:has("pos") and label:has("color"), label)
	assert:type_or_nil(ox, T_NUM)
	assert:type_or_nil(oy, T_NUM)

	ox = ox or HandDecal.KEY_LABEL_OFFSET.x
	oy = oy or HandDecal.KEY_LABEL_OFFSET.y
	local hand_decals_shaders = hand:get("decals_shaders")
	local label_color = label:get("color")
	label_color.value[4] = hand_decals_shaders.data.opacity

	local hand_pos = hand:get("pos")
	local label_pos = label:get("pos")
	if camera then
		local sx, sy = camera:toScreen(hand_pos.x, hand_pos.y)
		label_pos.x = sx + ox
		label_pos.y = sy + oy
	else
		label_pos.x = hand_pos.x + ox
		label_pos.y = hand_pos.y + oy
	end
end

function HandDecal.fade_key_label(e, duration, on_complete)
	assert:entity(e)
	assert:type(duration, T_NUM)
	assert:type_or_nil(on_complete, T_FUN)
	assert(e:has("color"), e)
	local color = e:get("color")
	Flux.to(color.value, duration, { [4] = 0 }):oncomplete(function()
		e:destroy()
		if on_complete then
			on_complete()
		end
	end)
end

return HandDecal
