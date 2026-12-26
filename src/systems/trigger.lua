local Trigger = Concord.system({
	pool = { "trigger", "pos", "size", "on_trigger", "trigger_enabled" },
	pool_all = { "trigger", "pos", "size", "on_trigger" },
})

local function center_half_from_rect(x, y, w, h)
	local hw, hh = w * 0.5, h * 0.5
	return vec2(x + hw, y + hh), vec2(hw, hh)
end

local function passes_dir(trigger, px, py, pw, ph, tx, ty, tw, th)
	local dir = trigger.dir
	if not dir then
		return true
	end
	local cx = px + pw * 0.5
	if dir < 0 then
		return cx <= tx
	end
	return cx >= tx + tw
end

local function passes_required(e)
	if e:has("trigger_passes_required") then
		return e:get("trigger_passes_required").value
	end
	return 1
end

local function reset_trigger_progress(t)
	t.pass_count = 0
	t.stay_timer = 0
	t.inside = false
	t.dir_satisfied = false
end

local function emit_trigger(world, e_player, e, t, on_trigger)
	if t.once then
		t.fired = true
	end
	if t.mode == Enums.trigger_mode.stay then
		t.stay_timer = 0
	else
		t.pass_count = 0
	end
	world:emit(on_trigger.signal, e_player, e, unpack(on_trigger.args))
end

local function try_emit_trigger(world, e_player, e, p_center, p_half, px, py, pw, ph, dt)
	local t = e:get("trigger")
	if t.once and t.fired then
		return
	end

	local pos = e:get("pos")
	local size = e:get("size")
	local tx, ty, tw, th = pos.x, pos.y, size.w, size.h
	local t_center, t_half = center_half_from_rect(tx, ty, tw, th)

	local overlapping = intersect.aabb_aabb_overlap(p_center, p_half, t_center, t_half)
	local passed = overlapping and passes_dir(t, px, py, pw, ph, tx, ty, tw, th)
	local mode = t.mode

	if mode == Enums.trigger_mode.collide then
		if overlapping and not t.inside then
			t.pass_count = t.pass_count + 1
		end
	elseif mode == Enums.trigger_mode.passed then
		if passed and not t.dir_satisfied then
			t.pass_count = t.pass_count + 1
		end
		t.dir_satisfied = passed
	elseif mode == Enums.trigger_mode.stay then
		if not e:has("trigger_stay_duration") then
			return
		end
		if overlapping then
			t.stay_timer = t.stay_timer + dt
		else
			t.stay_timer = 0
		end
	end

	t.inside = overlapping

	local ready
	if mode == Enums.trigger_mode.stay then
		local stay = e:get("trigger_stay_duration")
		ready = overlapping and t.stay_timer >= stay.value
	else
		ready = t.pass_count >= passes_required(e)
	end

	if not ready then
		return
	end

	local on_trigger = e:get("on_trigger")
	emit_trigger(world, e_player, e, t, on_trigger)
end

function Trigger:init(world)
	assert:world(world)
	self.world = world
end

function Trigger:update(dt)
	assert:type(dt, T_NUM)
	local e_player = self.world:getResource("e_player")
	if not e_player or not e_player:has("collider") then
		return
	end

	local px, py, pw, ph = Helper.get_collider_rect(e_player)
	local p_center, p_half = center_half_from_rect(px, py, pw, ph)

	for _, e in ipairs(self.pool) do
		try_emit_trigger(self.world, e_player, e, p_center, p_half, px, py, pw, ph, dt)
	end
end

function Trigger:arm_trigger(key)
	assert:type(key, T_STR)
	local e = self.world:getEntityByKey(key)
	if not e or not e:has("trigger") then
		return
	end
	local t = e:get("trigger")
	t.fired = false
	reset_trigger_progress(t)
	e:give("trigger_enabled")
end

function Trigger:disarm_all_triggers()
	for _, e in ipairs(self.pool_all) do
		e:remove("trigger_enabled")
	end
end

if DEV then
	local _
	local fnt = love.graphics.newFont(8)
	fnt:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)
	local debug_draw_overlay = true
	local debug_selected_key

	local function trigger_entity_key(e)
		if e:has("key") then
			return e:get("key").value
		end
		return e:get("id").value
	end

	function Trigger:debug_update(dt)
		assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end

		self.debug_show = Slab.BeginWindow("trigger", {
			Title = "Trigger",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		if Slab.CheckBox(debug_draw_overlay, "Draw overlays", { Id = "trigger.draw_overlay" }) then
			debug_draw_overlay = not debug_draw_overlay
		end

		Slab.Separator()
		Slab.Text("Trigger:")

		if #self.pool_all > 0 and not debug_selected_key then
			debug_selected_key = trigger_entity_key(self.pool_all[1])
		end

		if Slab.BeginComboBox("cb_trigger", { Selected = debug_selected_key or "" }) then
			for _, e in ipairs(self.pool_all) do
				local key = trigger_entity_key(e)
				if Slab.TextSelectable(key) then
					debug_selected_key = key
					break
				end
			end
			Slab.EndComboBox()
		end

		local e = debug_selected_key and self.world:getEntityByKey(debug_selected_key)
		if e then
			local pos = e:get("pos")
			local size = e:get("size")
			local t = e:get("trigger")
			local on_trigger = e:get("on_trigger")

			pos.x, _, _ = UIWrapper.edit_range("x", pos.x, 0, 2048, true)
			pos.y, _, _ = UIWrapper.edit_range("y", pos.y, 0, 2048, true)
			size.w, _, _ = UIWrapper.edit_range("w", size.w, 1, 2048, true)
			size.h, _, _ = UIWrapper.edit_range("h", size.h, 1, 2048, true)

			Slab.Text("signal: " .. on_trigger.signal)
			Slab.Text("mode: " .. t.mode)
			Slab.Text("dir: " .. tostring(t.dir))
			Slab.Text("once: " .. tostring(t.once))
			Slab.Text("passes_required: " .. tostring(passes_required(e)))
			Slab.Text("pass_count: " .. tostring(t.pass_count))
			Slab.Text(
				"stay_duration: "
					.. tostring(e:has("trigger_stay_duration") and e:get("trigger_stay_duration").value or "—")
			)
			Slab.Text("stay_timer: " .. tostring(t.stay_timer))
			Slab.Text("fired: " .. tostring(t.fired))
			Slab.Text("enabled: " .. tostring(e:has("trigger_enabled")))

			if Slab.Button("Arm") then
				e:give("trigger_enabled")
			end
			Slab.SameLine()
			if Slab.Button("Disarm") then
				e:remove("trigger_enabled")
			end
			Slab.SameLine()
			if Slab.Button("Reset fired") then
				t.fired = false
				reset_trigger_progress(t)
			end
		else
			Slab.Text("No trigger selected")
		end

		Slab.EndWindow()
	end

	function Trigger:debug_draw()
		if not self.debug_show or not debug_draw_overlay then
			return
		end
		local camera = self.world:getResource("camera")
		if not camera then
			return
		end

		local r, g, b, a = love.graphics.getColor()
		love.graphics.push()
		love.graphics.setLineWidth(1)
		love.graphics.setFont(fnt)

		for _, ent in ipairs(self.pool_all) do
			local pos = ent:get("pos")
			local size = ent:get("size")
			local enabled = ent:has("trigger_enabled")
			if enabled then
				love.graphics.setColor(0.2, 1, 0.35, 0.85)
			else
				love.graphics.setColor(1, 0.85, 0.2, 0.45)
			end
			love.graphics.rectangle(Enums.mode.line, pos.x, pos.y, size.w, size.h)
			if ent:has("id") then
				love.graphics.print(ent:get("id").value, pos.x, pos.y - 10)
			end
		end

		love.graphics.setColor(r, g, b, a)
		love.graphics.pop()
	end
end

return Trigger