local calc_e_controller_origin = Utils.math.calc_e_controller_origin

local Transform = Concord.system({
	pool = { "transform", "!auto_scale", "!rect" },
	pool_pos = { "pos", "!pos_vec2" },
	pool_pos_vec2 = { "pos", "pos_vec2" },
	pool_atlas = { "quad_transform", "atlas" },
	pool_anchor = { "pos", "anchor" },
	pool_camera = { "pos", "camera" },
	pool_attach = { "pos", "attach_to" },
	pool_auto_scale = { "transform", "auto_scale" },
	pool_spawn = { "pos", "attach_to_spawn_point" },
	pool_controller = { "pos", "controller_origin", "animation" },
})

function Transform:init(world)
	assert:world(world)
	self.world = world
	self.pool.onAdded = function(pool, e)
		if e:has("quad") and e:has("atlas") then
			local id = e:get("id").value
			Log.warn(id, "has quad but uses transform, maybe you want quad_transform?")
		end

		local t = e:get("transform")
		local w, h
		local sprite = e:get("sprite")
		local text = e:get("text")
		local textf = e:get("textf")
		local s_text = e:get("static_text")

		if sprite then
			w, h = sprite.iw, sprite.ih
		elseif textf then
			local font = e:get("font").value
			w = textf.limit
			h = font:getHeight(" ")
		elseif text then
			local font = e:get("font").value
			local target_text = e:get("target_text")
			if target_text then
				w = font:getWidth(target_text.value)
			else
				w = font:getWidth(text.value)
			end
			h = font:getHeight(" ")
		elseif s_text then
			assert(s_text, "renderer first before transform system")
			w, h = s_text.obj:getDimensions()
		end

		if t.ox == 0.5 then
			t.ox = w/2
		elseif t.ox == 1 then
			t.ox = w
		end

		if t.oy == 0.5 then
			t.oy = h/2
		elseif t.oy == 1 then
			t.oy = h
		end
	end

	self.pool_atlas.onAdded = function(pool, e)
		local frame = e:get("atlas").value
		local qt = e:get("quad_transform")
		if qt.ox == 0.5 then
			qt.ox = frame.w/2
		elseif qt.ox == 1 then
			qt.ox = frame.w
		end

		if qt.oy == 0.5 then
			qt.oy = frame.h/2
		elseif qt.oy == 1 then
			qt.oy = frame.h
		end
	end

	self.pool_anchor.onAdded = function(pool, e)
		self:update_anchor(e)
	end

	self.pool_pos_vec2.onAdded = function(pool, e)
		local pos = e:get("pos")
		e:get("pos_vec2").value = vec2(pos.x, pos.y)
	end

	self.pool_attach.onAdded = function(pool, e)
		local attach = e:get("attach_to")
		local target = self.world:getEntityByKey(attach.key)
		assert(target:has("pos"), "Target entity must have a pos component")
	end

	self.pool_auto_scale.onAdded = function(pool, e)
		local auto_scale = e:get("auto_scale")
		local transform = e:get("transform")
		local fw, fh = Helper.get_frame_size(e)
		local dsx, dsy = 1, 1

		if fw and fh then
			dsx = auto_scale.tw / fw
			dsy = auto_scale.th / fh
		end
		if auto_scale.is_proportion then
			local scale = math.min(dsx, dsy)
			transform.sx = transform.sx * scale
			transform.sy = transform.sy * scale
		else
			transform.sx = transform.sx * dsx
			transform.sy = transform.sy * dsy
		end
		if auto_scale.is_floored then
			transform.sx = math.floor(transform.sx)
			transform.sy = math.floor(transform.sy)
		end
	end
end

function Transform:update_anchor(e)
	local anchor = e:get("anchor")
	local e_target = self.world:getEntityByKey(anchor.key)
	assert(e_target, e_target)
	local target_pos = e_target:get("pos")
	local target_sprite = e_target:get("sprite")
	assert(target_sprite.image:type() == "Image")

	local sx, sy, ox, oy = 1, 1, 0, 0
	local target_transform = e_target:get("transform")
	if target_transform then
		sx = target_transform.sx or sx
		sy = target_transform.sy or sy
		ox = target_transform.ox or ox
		oy = target_transform.oy or oy
	end

	local target_qt = e_target:get("quad_transform")
	if target_qt then
		sx = target_qt.sx or sx
		sy = target_qt.sy or sy
		ox = target_qt.ox or ox
		oy = target_qt.oy or oy
	end

	local iw, ih = target_sprite.iw, target_sprite.ih
	local fw, fh = Helper.get_frame_size(e_target)
	if fw and fh then
		iw, ih = fw, fh
	end

	local w, h = iw * sx, ih * sy
	local x = target_pos.x - ox * sx
	local y = target_pos.y - oy * sy

	if anchor.anchor_x == Enums.anchor.center then
		x = x + w/2
	elseif anchor.anchor_y == Enums.anchor.right then
		x = x + w
	end

	if anchor.anchor_y == Enums.anchor.center then
		y = y + h/2
	elseif anchor.anchor_y == Enums.anchor.bottom then
		y = y + h
	end

	if anchor.padding_x then
		x = x + anchor.padding_x
	end
	if anchor.padding_y then
		y = y + anchor.padding_y
	end

	local pos = e:get("pos")
	pos.x = x
	pos.y = y
	pos.orig_x = pos.x
	pos.orig_y = pos.y
end

function Transform:canvas_resize(ww, wh, scale)
	for _, e in ipairs(self.pool) do
		local transform = e:get("transform")

		if transform then
			transform.sx = scale
			transform.sy = scale
		end
	end
end

function Transform:update_position(l, t)
	assert:type(t, T_NUM)
	for _, e in ipairs(self.pool_camera) do
		local pos = e:get("pos")
		pos.x = pos.x + l
		pos.y = pos.y + t
		pos.orig_x = pos.x
		pos.orig_y = pos.y
	end
end

function Transform:update_attachment(e)
	assert:entity(e)
	local attach = e:get("attach_to")
	local pos = e:get("pos")
	local offset = e:get("attach_to_offset")
	local target = self.world:getEntityByKey(attach.key)
	local target_pos = target:get("pos")
	local tx, ty = target_pos.x, target_pos.y

	if offset then
		tx = tx + offset.ox
		ty = ty + offset.oy
	end

	pos.x = tx
	pos.y = ty
end

function Transform:update(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool_pos_vec2) do
		local pv = e:get("pos_vec2").value
		local pos = e:get("pos")
		pv.x = pos.x
		pv.y = pos.y
	end

	for _, e in ipairs(self.pool_anchor) do
		self:update_anchor(e)
	end

	for _, e in ipairs(self.pool_attach) do
		self:update_attachment(e)
	end

	for _, e in ipairs(self.pool_spawn) do
		local pos = e:get("pos")
		local sp = e:get("attach_to_spawn_point").pos
		pos.x = sp.x
		pos.y = sp.y
	end

	for _, e in ipairs(self.pool_controller) do
		local x, y = calc_e_controller_origin(e)
		local controller_origin = e:get("controller_origin")
		controller_origin.x = x
		controller_origin.y = y
		controller_origin.vec2.x = x
		controller_origin.vec2.y = y
	end
end

function Transform:debug_update(dt)
	assert:type(dt, T_NUM)
	if not self.debug_show then
		return
	end
	self.debug_show = Slab.BeginWindow("transform", {
		Title = "Transform",
		IsOpen = self.debug_show,
		ConstrainPosition = GameLayout.active(),
	})
	for _, e in ipairs(self.pool_pos) do
		local id = e:get("id").value
		if Slab.BeginTree(id, { Title = id }) then
			Slab.Indent()
			Slab.PushID(id)
			local pos = e:get("pos")
			local t = e:get("transform")
			if not t then
				t = e:get("quad_transform")
			end
			local bx
			pos.x, bx, _ = UIWrapper.edit_number("x", pos.x, true)
			local cy
			pos.y, cy, _ = UIWrapper.edit_number("y", pos.y, true)
			local changed = bx or cy
			local z_index = e:get("z_index")
			if z_index and z_index.sortable then
				local cz
				z_index.value, cz, _ = UIWrapper.edit_number("z", z_index.value, true)
				changed = changed or cz
			end
			if t then
				local cr
				t.rotation, cr, _ = UIWrapper.edit_number("r", t.rotation)
				changed = changed or cr
				local csx
				t.sx, csx, _ = UIWrapper.edit_number("sx", t.sx)
				changed = changed or csx
				local csy
				t.sy, csy, _ = UIWrapper.edit_number("sy", t.sy)
				changed = changed or csy
				local cox
				t.ox, cox, _ = UIWrapper.edit_number("ox", t.ox)
				changed = changed or cox
				local coy
				t.oy, coy, _ = UIWrapper.edit_number("oy", t.oy)
				changed = changed or coy
				local ckx
				t.kx, ckx, _ = UIWrapper.edit_number("kx", t.kx)
				changed = changed or ckx
				local cky
				t.ky, cky, _ = UIWrapper.edit_number("ky", t.ky)
				changed = changed or cky
			end
			if changed and e:has("point_light") then
				self.world:emit("update_light_pos", e)
			end
			Slab.PopID()
			Slab.Unindent()
			Slab.EndTree()
		end
	end
	Slab.EndWindow()
end

return Transform
