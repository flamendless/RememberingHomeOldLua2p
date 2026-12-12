local DeferredLighting = Concord.system({
	pool = { "id", "point_light", "pos", "diffuse" },
	pool_disabled = {
		"id",
		"light_id",
		"light_disabled",
		"point_light",
		"pos",
		"diffuse",
	},
	pool_fading = {
		"id",
		"light_id",
		"point_light",
		"pos",
		"diffuse",
		"light_fading",
	},
	pool_flicker = {
		"id",
		"light_id",
		"point_light",
		"pos",
		"diffuse",
		"d_light_flicker",
	},
	pool_ramp = {
		"id",
		"light_id",
		"point_light",
		"pos",
		"diffuse",
		"light_ramp",
	},
})

local lvfp = { { "u_lpos", "float", 4 } }    -- pos.xyz, scale
local lvft = { { "u_ldir", "float", 4 } }    -- dir.xyz, angle
local lvfd = { { "u_diffuse", "float", 3 } } -- color
local lvfr = { { "u_lrings", "float", 4 } }  -- count, strength, power, inner
local lvfro = { { "u_lring_outer", "float", 1 } }
local RING_MESH_OFF = { 0, 0, 1, 0.06 }
local RA = { 0.9951847266722, 0.098017140329561 }
local MAX_LIGHTS = 64 -- TODO: we can lower this to 16, but for Outside must be 64
local OMNI_LIGHT_DIR = { 0, 0, -1, -1 }
local flux_easing = require("modules.flux.flux").easing

local function ramp_ease(ramp, progress)
	local ease_name = ramp.ease or Enums.ease.expoout
	local fn = flux_easing[ease_name] or flux_easing.linear
	return fn(math.min(1, progress))
end

local function restore_light_from_orig(e)
	local pl = e:get("point_light")
	local diff = e:get("diffuse")
	pl.value = pl.orig_value
	diff.value[1] = diff.orig_value[1]
	diff.value[2] = diff.orig_value[2]
	diff.value[3] = diff.orig_value[3]
end

local function zero_light_values(e)
	local pl = e:get("point_light")
	local diff = e:get("diffuse")
	pl.value = 0
	diff.value[1] = 0
	diff.value[2] = 0
	diff.value[3] = 0
end

function DeferredLighting:init(world)
	assert:world(world)
	Log.debug("TODO:", "we can lower this to 16, but for Outside must be 64")
	self.world = world
	self.timer = Timer.new()
	self.flicker_handles = {}

	self.lighting_pass = love.graphics.newShader(Shaders.paths.df_lighting)
	self.ambiance = { 1, 1, 1, 1 }
	self.groups = {}
	self.mesh = self:create_mesh_point()
	self.buffers = {
		Canvas.create_game_framebuffer(),
		Canvas.create_game_framebuffer(),
	}

	self.pool.onAdded = function(pool, e)
		local pos = e:get("pos")
		local pl = e:get("point_light")
		local diffuse = e:get("diffuse")
		local ld = e:get("light_dir")
		local id = #pool
		self.mesh.pos:setVertex(id, { pos.x, pos.y, pos.z, pl.value })
		self.mesh.diffuse:setVertex(id, diffuse.value)
		if ld then
			self.mesh.dir:setVertex(id, ld.value)
		end
		local rings, outer = self:ring_mesh_values(e)
		self.mesh.rings:setVertex(id, rings)
		self.mesh.ring_outer:setVertex(id, { outer })
		e:give("light_id", id)

		local light_group = e:get("light_group")
		local group_id
		if light_group then
			group_id = light_group.value
		end
		if group_id then
			if not self.groups[group_id] then
				self.groups[group_id] = {}
			end
			table.insert(self.groups[group_id], e)
		end
	end

	self.pool_disabled.onAdded = function(pool, e)
		self.mesh.diffuse:setVertex(e:get("light_id").value, { 0, 0, 0 })
	end

	self.pool_disabled.onRemoved = function(pool, e)
		if e:has("light_ramp") then
			local ramp = e:get("light_ramp")
			if ramp.active and ramp.to_on then
				return
			end
		end
		local diffuse = e:get("diffuse")
		self.mesh.diffuse:setVertex(e:get("light_id").value, diffuse.value)
	end

	self.pool_flicker.onAdded = function(pool, e)
		self:start_flicker(e)
	end

	self.pool_flicker.onRemoved = function(pool, e)
		self:cancel_flicker_timer(e)
	end
end

function DeferredLighting:cancel_flicker_timer(e)
	assert:entity(e)
	local handle = self.flicker_handles[e]
	if handle then
		self.timer:cancel(handle)
		self.flicker_handles[e] = nil
	end
end

function DeferredLighting:stop_flicker(e)
	assert:entity(e)
	self:cancel_flicker_timer(e)
	if not e:has("d_light_flicker") then
		return
	end
	e:remove("d_light_flicker")
	if e:has("d_light_flicker_remove_after") then
		e:remove("d_light_flicker_remove_after")
	end
	if e:has("d_light_flicker_repeat") then
		e:remove("d_light_flicker_repeat")
	end
	if e:has("d_light_flicker_sure_on_after") then
		e:remove("d_light_flicker_sure_on_after")
	end
	if e:has("on_d_light_flicker_during") then
		e:remove("on_d_light_flicker_during")
	end
	if e:has("on_d_light_flicker_after") then
		e:remove("on_d_light_flicker_after")
	end
end

function DeferredLighting:start_flicker(e)
	assert:entity(e)
	local dlf = e:get("d_light_flicker")
	if not dlf then
		return
	end

	self:cancel_flicker_timer(e)

	local diff = e:get("diffuse")
	local on_diff = { unpack(diff.value) }
	local signal_during = e:get("on_d_light_flicker_during")
	local signal_after = e:get("on_d_light_flicker_after")

	local handle = self.timer:during(dlf.during, function()
		if not e:has("d_light_flicker") then
			return
		end
		local c = Lume.weightedchoice({ on = dlf.on_chance, off = dlf.off_chance })
		if c == "on" then
			diff.value[1] = on_diff[1]
			diff.value[2] = on_diff[2]
			diff.value[3] = on_diff[3]
		elseif c == "off" then
			diff.value[1] = 0
			diff.value[2] = 0
			diff.value[3] = 0
		end
		self:update_light_diffuse(e)
		if signal_during then
			self.world:emit(signal_during.signal, unpack(signal_during.args))
		end
	end, function()
		self.flicker_handles[e] = nil
		if not e:has("d_light_flicker") then
			return
		end
		if signal_after then
			self.world:emit(signal_after.signal, unpack(signal_after.args))
		end
		local on_repeat = e:get("d_light_flicker_repeat")
		if e:has("d_light_flicker_remove_after") then
			diff.value[1] = on_diff[1]
			diff.value[2] = on_diff[2]
			diff.value[3] = on_diff[3]
			self:update_light_diffuse(e)
			if signal_during then
				self.world:emit(signal_during.signal, unpack(signal_during.args))
			end
			e:remove("d_light_flicker")
				:remove("d_light_flicker_remove_after")
				:remove("on_d_light_flicker_during")
				:remove("on_d_light_flicker_after")
		elseif on_repeat then
			on_repeat.count = on_repeat.count - 1
			if e:has("d_light_flicker_sure_on_after") then
				diff.value[1] = on_diff[1]
				diff.value[2] = on_diff[2]
				diff.value[3] = on_diff[3]
				self:update_light_diffuse(e)
				if signal_during then
					self.world:emit(signal_during.signal, unpack(signal_during.args))
				end
			end
			if on_repeat.count > 0 or on_repeat.inf then
				if on_repeat.delay ~= 0 then
					GameStates.after(on_repeat.delay, function()
						self:start_flicker(e)
					end)
				else
					self:start_flicker(e)
				end
			else
				e:remove("d_light_flicker_repeat")
			end
		end
	end)

	self.flicker_handles[e] = handle
end

function DeferredLighting:set_draw(id)
	assert:type(id, T_STR)
	self.ev_draw_main_id = id
end

function DeferredLighting:set_ambiance(t)
	assert:type(t, T_TAB)
	if not self.orig_ambiance then
		self.orig_ambiance = { unpack(t) }
	end
	self.ambiance = { unpack(t) }
end

function DeferredLighting:update(dt)
	assert:type(dt, T_NUM)
	self.timer:update(dt)
	self:update_light_ramp(dt)
	self:update_light_fading(dt)
end

function DeferredLighting:apply_ambiance()
	love.graphics.setColor(self.ambiance)
end

function DeferredLighting:disable_all_lights(opts)
	assert:type_or_nil(opts, T_TAB)
	opts = opts or {}
	for _, e in ipairs(self.pool) do
		self:stop_flicker(e)
		e:give("light_disabled")
	end
	if opts.play_sound then
		self.world:emit("play_sound_on_player", Enums.sfx.lights_shutdown, opts.sound_opts)
	end
end

function DeferredLighting:enable_all_lights()
	for _, e in ipairs(self.pool_disabled) do
		e:remove("light_disabled")
	end
end

function DeferredLighting:shutdown_lights()
	self:disable_all_lights({ play_sound = true })
end

function DeferredLighting:set_light_enabled(e, enabled)
	assert:entity(e)
	assert:type(enabled, T_BOO)
	if e:has("light_ramp") then
		local ramp = e:get("light_ramp")
		if not enabled and ramp.instant_off then
			ramp.active = false
			restore_light_from_orig(e)
			e:give("light_disabled")
			return
		end
		self:begin_light_ramp(e, enabled)
		return
	end
	if enabled then
		e:remove("light_disabled")
	else
		e:give("light_disabled")
	end
end

function DeferredLighting:begin_light_ramp(e, to_on)
	assert:entity(e)
	assert:type(to_on, T_BOO)
	local ramp = e:get("light_ramp")
	if not ramp then
		return
	end

	local pl = e:get("point_light")
	local diff = e:get("diffuse")

	ramp.to_on = to_on
	ramp.elapsed = 0
	ramp.active = true

	if to_on then
		if e:has("light_disabled") then
			e:remove("light_disabled")
			zero_light_values(e)
			ramp.from_pl = 0
			ramp.from_diff = { 0, 0, 0 }
		else
			ramp.from_pl = pl.value
			ramp.from_diff = { diff.value[1], diff.value[2], diff.value[3] }
		end
		self:update_light_pos(e)
		self:update_light_diffuse(e)
	else
		ramp.from_pl = pl.value
		ramp.from_diff = { diff.value[1], diff.value[2], diff.value[3] }
	end
end

function DeferredLighting:update_light_ramp(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool_ramp) do
		local ramp = e:get("light_ramp")
		if ramp.active then
			ramp.elapsed = ramp.elapsed + dt
			local raw_t = ramp.duration > 0 and (ramp.elapsed / ramp.duration) or 1
			local t = ramp_ease(ramp, raw_t)

			local pl = e:get("point_light")
			local diff = e:get("diffuse")
			local orig = diff.orig_value

			if ramp.to_on then
				pl.value = ramp.from_pl + (pl.orig_value - ramp.from_pl) * t
				diff.value[1] = ramp.from_diff[1] + (orig[1] - ramp.from_diff[1]) * t
				diff.value[2] = ramp.from_diff[2] + (orig[2] - ramp.from_diff[2]) * t
				diff.value[3] = ramp.from_diff[3] + (orig[3] - ramp.from_diff[3]) * t
			else
				local inv = 1 - t
				pl.value = ramp.from_pl * inv
				diff.value[1] = ramp.from_diff[1] * inv
				diff.value[2] = ramp.from_diff[2] * inv
				diff.value[3] = ramp.from_diff[3] * inv
			end

			self:update_light_pos(e)
			self:update_light_diffuse(e)

			if raw_t >= 1 then
				ramp.active = false
				if ramp.to_on then
					restore_light_from_orig(e)
					self:update_light_pos(e)
					self:update_light_diffuse(e)
				else
					restore_light_from_orig(e)
					e:give("light_disabled")
				end
			end
		end
	end
end

function DeferredLighting:toggle_light_group(group_id, state)
	assert(Enums.light_group[group_id], group_id)
	assert:type(state, T_BOO)
	for _, other in ipairs(self.groups[group_id]) do
		self:set_light_enabled(other, state)
	end
end

function DeferredLighting:light_group_set_disable(group_id, is_d, e)
	assert(Enums.light_group[group_id], group_id)
	assert:type(is_d, T_BOO)
	assert:entity(e)

	for _, other in ipairs(self.groups[group_id]) do
		if e ~= other then
			self:set_light_enabled(other, not is_d)
		end
	end
end

function DeferredLighting:update_light_pos(e)
	assert:entity(e)
	if e:has("light_disabled") then
		return
	end
	local pl = e:get("point_light")
	local pos = e:get("pos")
	self.mesh.pos:setVertex(e:get("light_id").value, { pos.x, pos.y, pos.z, pl.value })
end

function DeferredLighting:update_light_radius_group(group_id, e)
	assert:type(group_id, T_STR)
	assert:entity(e)
	local pl = e:get("point_light")
	for _, other in ipairs(self.groups[group_id]) do
		local o_id = other:get("light_id").value
		local o_pl = other:get("point_light")
		local o_pos = other:get("pos")
		if e ~= other then
			o_pl.value = pl.value
			o_pl.orig_value = pl.orig_value
		end
		self.mesh.pos:setVertex(o_id, { o_pos.x, o_pos.y, o_pos.z, o_pl.value })
	end
end

function DeferredLighting:update_light_pos_group(group_id, e, prop)
	assert:type(group_id, T_STR)
	assert:entity(e)
	local pos = e:get("pos")
	for _, other in ipairs(self.groups[group_id]) do
		local o_id = other:get("light_id").value
		local o_pos = other:get("pos")
		local o_pl = other:get("point_light")
		if e ~= other then
			o_pos[prop] = pos[prop]
			o_pos.z = pos.z
		end
		self.mesh.pos:setVertex(o_id, { o_pos.x, o_pos.y, o_pos.z, o_pl.value })
	end
end

function DeferredLighting:update_light_diffuse(e)
	assert:entity(e)
	if e:has("light_disabled") then
		return
	end
	local diffuse = e:get("diffuse")
	self.mesh.diffuse:setVertex(e:get("light_id").value, diffuse.value)
end

function DeferredLighting:update_light_diff_group(group_id, e, prop)
	assert:type(group_id, T_STR)
	assert:entity(e)
	local diff = e:get("diffuse").value
	for _, other in ipairs(self.groups[group_id]) do
		local o_id = other:get("light_id").value
		local o_diff = other:get("diffuse").value
		if e ~= other then
			o_diff[prop] = diff[prop]
		end
		self.mesh.diffuse:setVertex(o_id, o_diff)
	end
end

function DeferredLighting:update_light_dir(e)
	assert:entity(e)
	if e:has("light_disabled") then
		return
	end
	local dir = e:get("light_dir")
	if not dir then
		return
	end
	self.mesh.dir:setVertex(e:get("light_id").value, dir.value)
end

function DeferredLighting:update_light_fading(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool_fading) do
		local ramping = e:has("light_ramp") and e:get("light_ramp").active
		if not ramping and not e:has("light_disabled") then
			local lp = e:get("point_light")
			local f = e:get("light_fading")
			if lp.value >= lp.orig_value then
				f.dir = -1
			elseif lp.value <= lp.orig_value - f.amount then
				f.dir = 1
			end
			lp.value = lp.value + f.amount * f.dir * dt
			self:update_light_pos(e)
		end
	end
end

function DeferredLighting:ring_mesh_values(e)
	assert:entity(e)
	local rings = e:get("light_rings")
	if not rings then
		return RING_MESH_OFF, 0.92
	end
	return {
		rings.count,
		rings.strength,
		rings.power,
		rings.inner,
	}, rings.outer
end

function DeferredLighting:update_light_rings(e)
	assert:entity(e)
	if e:has("light_disabled") then
		return
	end
	local id = e:get("light_id").value
	local rings, outer = self:ring_mesh_values(e)
	self.mesh.rings:setVertex(id, rings)
	self.mesh.ring_outer:setVertex(id, { outer })
end

function DeferredLighting:begin_deferred_lighting(camera, canvas)
	GameLayout.apply_camera(camera)
	camera:attach()
	love.graphics.setCanvas(self.buffers[1].canvas, self.buffers[2].canvas)
	love.graphics.clear()
	love.graphics.setShader(self.geometry_pass)
	love.graphics.setColor(1, 1, 1)
	if self.ev_draw_main_id then
		self.world:emit(self.ev_draw_main_id)
	end
	love.graphics.setShader() --unset geometry_pass

	love.graphics.setCanvas(canvas.canvas)
	love.graphics.setShader(self.lighting_pass)
	self.lighting_pass:send("u_cb", self.buffers[1].canvas)

	love.graphics.clear()
	love.graphics.setBlendMode(Enums.blend_mode.add)
	self:cull_and_draw_lights(camera)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
	love.graphics.setShader()
	camera:detach()
	love.graphics.setBlendMode(Enums.blend_mode.add)
	self.world:emit("apply_ambiance")
	love.graphics.draw(self.buffers[1].canvas)

	camera:attach()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
	self.world:emit("draw_lighter_sparks")
	self.world:emit("draw_dust")
	self.world:emit("draw_atmospheric_specs")
	camera:detach()
end

function DeferredLighting:end_deferred_lighting()
	love.graphics.setBlendMode(Enums.blend_mode.alpha)
	self.world:emit("draw_clip")
	love.graphics.setCanvas() --unset canvas.canvas
end

function DeferredLighting:draw_lights()
	love.graphics.drawInstanced(self.mesh.light, #self.pool)
end

function DeferredLighting:cull_and_draw_lights(camera)
	local sw, sh = GameLayout.get_game_size()
	local cx, cy = sw * 0.5, sh * 0.5
	local cam_x, cam_y = camera:getPosition()
	local cam_z = camera._z or 0
	local _, _, _, vh = camera:getVisible()
	local hh = vh * 0.5

	local visible = {}
	for _, e in ipairs(self.pool) do
		if e:has("light_disabled") then
			goto continue
		end
		local pos = e:get("pos")
		local pl = e:get("point_light")
		local lx, ly, lz = pos.x, pos.y, pos.z
		local radius = pl.value
		local screen_x = cx + (lx - cam_x)
		local screen_y = cy + (ly - cam_y)
		local extent = radius * 2
		if screen_x + extent < 0 or screen_x - extent > sw then
			goto continue
		end
		if screen_y + extent < 0 or screen_y - extent > sh then
			goto continue
		end
		if lz < cam_z - hh - extent or lz > cam_z + hh + extent then
			goto continue
		end
		visible[#visible + 1] = e
		::continue::
	end

	if #visible == 0 then
		return
	end

	for i, e in ipairs(visible) do
		-- local id = e:get("light_id").value
		local pos = e:get("pos")
		local pl = e:get("point_light")
		local diff = e:get("diffuse")
		local ld = e:get("light_dir")
		self.mesh.pos:setVertex(i, { pos.x, pos.y, pos.z, pl.value })
		self.mesh.diffuse:setVertex(i, diff.value)
		self.mesh.dir:setVertex(i, ld and ld.value or OMNI_LIGHT_DIR)
		local rings, outer = self:ring_mesh_values(e)
		self.mesh.rings:setVertex(i, rings)
		self.mesh.ring_outer:setVertex(i, { outer })
	end

	love.graphics.drawInstanced(self.mesh.light, #visible)
end

function DeferredLighting:create_mesh_point()
	local v = { { 0, 0, 0, 0, 0, 0, 0, 1 }, { 0, 1, 0, 0, 1, 1, 1, 1 } }
	for _ = 1, 64 do
		local t = v[#v]
		v[#v + 1] = {
			t[1] * RA[1] - t[2] * RA[2],
			t[1] * RA[2] + t[2] * RA[1],
			0,
			0,
			1,
			1,
			1,
			1,
		}
	end
	local light = love.graphics.newMesh(v, nil, "static")
	local m_position = love.graphics.newMesh(lvfp, MAX_LIGHTS)
	local m_diffuse = love.graphics.newMesh(lvfd, MAX_LIGHTS)
	local m_direction = love.graphics.newMesh(lvft, MAX_LIGHTS)
	local m_rings = love.graphics.newMesh(lvfr, MAX_LIGHTS)
	local m_ring_outer = love.graphics.newMesh(lvfro, MAX_LIGHTS)
	light:attachAttribute("u_lpos", m_position, "perinstance")
	light:attachAttribute("u_diffuse", m_diffuse, "perinstance")
	light:attachAttribute("u_ldir", m_direction, "perinstance")
	light:attachAttribute("u_lrings", m_rings, "perinstance")
	light:attachAttribute("u_lring_outer", m_ring_outer, "perinstance")
	return {
		light = light,
		pos = m_position,
		diffuse = m_diffuse,
		dir = m_direction,
		rings = m_rings,
		ring_outer = m_ring_outer,
	}
end

function DeferredLighting:flicker_sync(main, others)
	assert(main.__isEntity, main)
	assert:type(others, T_TAB)
	local main_diff = main:get("diffuse").value
	local is_off = main_diff[1] == 0
	for _, e in ipairs(others) do
		local diffuse = e:get("diffuse")
		local diff = diffuse.value
		local orig = diffuse.orig_value
		local r, g, b
		if is_off then
			r, g, b = 0, 0, 0
		else
			r, g, b = unpack(orig)
		end
		diff[1], diff[2], diff[3] = r, g, b
		self.world:emit("update_light_diffuse", e)
	end
end

function DeferredLighting:cleanup()
	self.flicker_handles = {}
	self.timer:clear()
end

if DEV then
	local _
	local flags = {
		ambiance = true,
		group = true,
	}
	local cache = {}

	function DeferredLighting:dev_deffered_lighting_full_light()
		local ac = self.ambiance
		ac[1] = 1
		ac[2] = 1
		ac[3] = 1
		ac[4] = 1
	end

	function DeferredLighting:debug_on_toggle(event)
	assert:type(event, T_STR)
		if event ~= "deferred_lighting" then return end
		self.debug_show = not self.debug_show
		flags.ambiance = not self.debug_show
	end

	function DeferredLighting:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then return end
		self.debug_show = Slab.BeginWindow("deferred_lighting", {
			Title = "DeferredLighting",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		local ac = self.ambiance
		if Slab.Button("lighten") then
			ac[1] = 1
			ac[2] = 1
			ac[3] = 1
			ac[4] = 1
		end

		if Slab.CheckBox(flags.group, "group", { Id = "deferred_lighting.group" }) then
			flags.group = not flags.group
		end
		Slab.SameLine()

		if Slab.CheckBox(flags.ambiance, "ambiance", { Id = "deferred_lighting.ambiance" }) then
			flags.ambiance = not flags.ambiance
			if not flags.ambiance then
				self:set_ambiance({ 0, 0, 0, 0 })
			else
				self:set_ambiance(self.orig_ambiance or ac)
			end
		end
		local ar, ar_changed, _ = UIWrapper.edit_range("ar", ac[1], 0, 1)
		ac[1] = ar
		if ar_changed then
			Flux.remove_by_object(ac)
		end
		local ag, ag_changed, _ = UIWrapper.edit_range("ag", ac[2], 0, 1)
		ac[2] = ag
		if ag_changed then
			Flux.remove_by_object(ac)
		end
		local ab, ab_changed, _ = UIWrapper.edit_range("ab", ac[3], 0, 1)
		ac[3] = ab
		if ab_changed then
			Flux.remove_by_object(ac)
		end
		local aa, aa_changed, _ = UIWrapper.edit_range("aa", ac[4], 0, 1)
		ac[4] = aa
		if aa_changed then
			Flux.remove_by_object(ac)
		end

		if Slab.Button("Disable All") then
			for _, e in ipairs(self.pool) do
				e:give("light_disabled")
			end
		end

		if Slab.Button("Enable All") then
			for _, e in ipairs(self.pool) do
				e:remove("light_disabled")
			end
		end

		if flags.group then
			for k, v in pairs(self.groups) do
				if Slab.BeginTree(k, { Title = k }) then
					self:debug_edit(v, k)
					Slab.EndTree()
				end
			end
		else
			self:debug_edit(self.pool)
		end
		Slab.EndWindow()
	end

	function DeferredLighting:debug_edit(pool, group_id)
		assert:type_or_nil(group_id, T_STR)
		for i, e in ipairs(pool) do
			if group_id and i ~= 1 then
				return
			end

			local id = e:get("id").value
			if Slab.BeginTree(id, { Title = id }) then
				Slab.Indent()
				Slab.PushID(id)
				local ld = e:get("light_disabled")
				if Slab.CheckBox(ld, "Disabled", { Id = "disabled" }) then
					local is_d
					if ld then
						is_d = false
						self:set_light_enabled(e, true)
					else
						is_d = true
						self:set_light_enabled(e, false)
					end
					if group_id then
						self:light_group_set_disable(group_id, is_d, e)
					end
				end

				local flicker = e:get("d_light_flicker")
				if flicker then
					if not cache[id] then
						cache[id] = { flicker.during, flicker.on_chance, flicker.off_chance }
					end
					Slab.SameLine()
					if Slab.CheckBox(flicker, "Flicker", { Id = "flicker" }) then
						if flicker then
							e:remove("d_light_flicker")
						else
							e:give("d_light_flicker", unpack(cache[id]))
						end
					end
				end

				local pos = e:get("pos")
				local pl = e:get("point_light")
				local diffuse = e:get("diffuse").value
				local light_dir = e:get("light_dir")
				local dir
				if light_dir then
					dir = light_dir.value
				end
				local b_x, b_y, b_z, b_r, b_g, b_b, b_v, b_dx, b_dy, b_dz, b_da
				pos.x, b_x, _ = UIWrapper.edit_number("x", pos.x, true)
				pos.y, b_y, _ = UIWrapper.edit_number("y", pos.y, true)
				pos.z, b_z, _ = UIWrapper.edit_range("z", pos.z, 1, 256, true)
				pl.value, b_v, _ = UIWrapper.edit_range("s", pl.value, 0, 256, true)
				if dir then
					Slab.Separator()
					dir[1], b_dx, _ = UIWrapper.edit_range("dx", dir[1], -32, 32)
					dir[2], b_dy, _ = UIWrapper.edit_range("dy", dir[2], -32, 32)
					dir[3], b_dz, _ = UIWrapper.edit_range("dz", dir[3], -1, 1)
					dir[4], b_da, _ = UIWrapper.edit_range("angle", dir[4], -1, 1)
				end
				Slab.Separator()
				diffuse[1], b_r, _ = UIWrapper.edit_range("r", diffuse[1], 0, 100)
				diffuse[2], b_g, _ = UIWrapper.edit_range("g", diffuse[2], 0, 100)
				diffuse[3], b_b, _ = UIWrapper.edit_range("b", diffuse[3], 0, 100)

				if b_r or b_g or b_b then
					Flux.remove_by_object(diffuse)
				end

				if b_v then
					pl.orig_value = pl.value
				end

				Slab.Separator()
				local light_rings = e:get("light_rings")
				if light_rings then
					if Slab.Button("Remove rings", { Id = "rings_remove" }) then
						e:remove("light_rings")
						self:update_light_rings(e)
						light_rings = nil
					end
				else
					if Slab.Button("Add rings", { Id = "rings_add" }) then
						e:give("light_rings")
						self:update_light_rings(e)
						light_rings = e:get("light_rings")
					end
				end
				if light_rings then
					local b_rc, b_rs, b_rp, b_ri, b_ro
					light_rings.count, b_rc, _ = UIWrapper.edit_range("ring count", light_rings.count, 0, 12)
					light_rings.strength, b_rs, _ = UIWrapper.edit_range("ring strength", light_rings.strength, 0, 1)
					light_rings.power, b_rp, _ = UIWrapper.edit_range("ring power", light_rings.power, 0.25, 4)
					light_rings.inner, b_ri, _ = UIWrapper.edit_range("ring inner", light_rings.inner, 0, 0.5)
					light_rings.outer, b_ro, _ = UIWrapper.edit_range("ring outer", light_rings.outer, 0.5, 1)
					if b_rc or b_rs or b_rp or b_ri or b_ro then
						self:update_light_rings(e)
					end
				end

				if flags.group then
					local prop_pos = (b_x and "x") or (b_y and "y") or (b_z and "z")
					if prop_pos then
						self:update_light_pos_group(group_id, e, prop_pos)
					end
					if b_v then
						self:update_light_radius_group(group_id, e)
					end
					local prop_diff = (b_r and 1) or (b_g and 2) or (b_b and 3)
					if prop_diff then
						self:update_light_diff_group(group_id, e, prop_diff)
					end
				else
					if b_x or b_y or b_z or b_v then
						self:update_light_pos(e)
					end
					if b_dx or b_dy or b_dz or b_da then
						self:update_light_dir(e)
					end
					if b_r or b_g or b_b then
						self:update_light_diffuse(e)
					end
				end

				if Slab.Button("Print", { Id = "print" }) then
					print("id", id)
					print("x", pos.x)
					print("y", pos.y)
					print("z", pos.z)
					print("value", pl.value)
					if dir then
						print("dir x", dir[1])
						print("dir y", dir[2])
						print("dir z", dir[3])
						print("dir angle", dir[4])
					end
					print("r", diffuse[1])
					print("g", diffuse[2])
					print("b", diffuse[3])
				end

				Slab.PopID()
				Slab.EndTree()
				Slab.Unindent()
			end
		end
	end
end

return DeferredLighting
