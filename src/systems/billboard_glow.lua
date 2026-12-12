local BillboardGlow = Concord.system({
	pool = { "billboard_glow", "pos" },
	pool_pulse = { "glow_pulse", "billboard_glow", "pos" },
	pool_blocker_rect = { "glow_blocker", "pos", "rect" },
	pool_blocker_circle = { "glow_blocker", "pos", "circle" },
})

function BillboardGlow:init(world)
	assert:world(world)
	self.shader = love.graphics.newShader(Shaders.paths.billboard_glow)
	self.groups = {}

	self.world = world
	self.timer = Timer.new()
	local size = 8
	self.glow_texture = self:generate_glow_texture(size)
	self.batch = love.graphics.newSpriteBatch(self.glow_texture, 32, "stream")

	self.world:setResource("tex_glow", self.glow_texture)

	self.mask_canvas = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight())
	self.blocker_mask = nil

	self.pool.onAdded = function(pool, e)
		local g = e:get("glow_group")
		if not g then return end
		if not self.groups[g.id] then
			self.groups[g.id] = {}
		end
		table.insert(self.groups[g.id], e)
	end
end

function BillboardGlow:update(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool_pulse) do
		if not e:has("hidden") and not e:has("glow_disabled") then
			local pulse = e:get("glow_pulse")
			pulse.time = pulse.time + dt * pulse.speed

			local intensity = math.sin(pulse.time) * pulse.amplitude
			local glow = e:get("billboard_glow")
			glow.intensity = glow.orig_intensity + intensity
		end
	end
end

function BillboardGlow:generate_glow_texture(size)
	assert:type(size, T_NUM)
	Log.trace("generating billboard glow texture", size, "x", size)
	local data = love.image.newImageData(size, size)
	local cx, cy = size / 2, size / 2
	local max_dist = math.sqrt(cx * cx + cy * cy)

	data:mapPixel(function(x, y)
		local dx = x - cx
		local dy = y - cy
		local dist = math.sqrt(dx * dx + dy * dy)
		local normalized = dist / max_dist
		local intensity = math.exp(-(normalized * normalized) * 4)
		return intensity, intensity, intensity, 1
	end)

	local img = love.graphics.newImage(data)
	img:setFilter(Enums.texture_filter.linear, Enums.texture_filter.linear)
	return img
end

function BillboardGlow:create_blocker_mask(camera)
	local w = love.graphics.getWidth()
	local h = love.graphics.getHeight()

	if self.mask_canvas:getWidth() ~= w or self.mask_canvas:getHeight() ~= h then
		self.mask_canvas = love.graphics.newCanvas(w, h)
	end

	local prev_canvas = love.graphics.getCanvas()
	love.graphics.setCanvas(self.mask_canvas)
	love.graphics.clear(1, 1, 1, 1)

	love.graphics.setBlendMode(Enums.blend_mode.subtract)
	love.graphics.setColor(1, 1, 1, 1)

	for _, e in ipairs(self.pool_blocker_rect) do
		if not e:has("hidden") and not e:has("glow_blocker_disabled") then
			local pos = e:get("pos")
			local rect = e:get("rect")
			local sx, sy = camera:toScreen(pos.x, pos.y)
			local screen_half_w = rect.half_w * camera:getScale()
			local screen_half_h = rect.half_h * camera:getScale()
			local x = sx - screen_half_w
			local y = sy - screen_half_h
			local sw = screen_half_w * 2
			local sh = screen_half_h * 2
			love.graphics.rectangle(Enums.mode.fill, x, y, sw, sh)
		end
	end

	for _, e in ipairs(self.pool_blocker_circle) do
		if not e:has("hidden") then
			local pos = e:get("pos")
			local circle = e:get("circle")
			local sx, sy = camera:toScreen(pos.x, pos.y)
			local screen_radius = circle.radius * camera:getScale()
			local segments = 32
			if circle.segments then
				segments = circle.segments
			end
			love.graphics.circle(Enums.mode.fill, sx, sy, screen_radius, segments)
		end
	end

	love.graphics.setBlendMode(Enums.blend_mode.alpha)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setCanvas(prev_canvas)

	self.blocker_mask = self.mask_canvas
end

function BillboardGlow:draw_billboard_glow(camera)
	if #self.pool == 0 and #self.pool_blocker_rect == 0 and #self.pool_blocker_circle == 0 then
		return
	end

	GameLayout.apply_camera(camera)
	self:create_blocker_mask(camera)

	local prev_blend = love.graphics.getBlendMode()
	local prev_shader = love.graphics.getShader()
	love.graphics.setBlendMode(Enums.blend_mode.add)
	love.graphics.setShader(self.shader)
	self.shader:send("u_blocker_mask", self.blocker_mask)
	self.shader:send("u_screen_size", {love.graphics.getWidth(), love.graphics.getHeight()})

	camera:attach()
	self.batch:clear()
	for _, e in ipairs(self.pool) do
		if not e:has("hidden") and not e:has("glow_disabled") then
			self:add_to_batch(e)
		end
	end
	love.graphics.draw(self.batch)
	camera:detach()
	love.graphics.setBlendMode(prev_blend)
	love.graphics.setShader(prev_shader)

	if DEV then
		self:debug_draw_outlines(camera)
	end
end

function BillboardGlow:add_to_batch(e)
	assert:entity(e)
	local pos = e:get("pos")
	local glow = e:get("billboard_glow")
	local size = glow.size
	local intensity = glow.intensity
	local color = e:get("color").value

	local tex = self.glow_texture
	local sx = tex:getWidth() / size
	local sy = tex:getHeight() / size
	local ox = tex:getWidth() / 2
	local oy = tex:getHeight() / 2

	local r = color[1] * intensity
	local g = color[2] * intensity
	local b = color[3] * intensity

	self.batch:setColor(r, g, b, 1)
	self.batch:add(pos.x, pos.y, 0, sx, sy, ox, oy)
end

function BillboardGlow:cleanup()
	self.timer:clear()
end

if DEV then
	local flags = {
		group = true,
		blockers = true,
		outline = true,
	}

	function BillboardGlow:debug_on_toggle(event)
	assert:type(event, T_STR)
		if event ~= "billboard_glow" then return end
		self.debug_show = not self.debug_show
	end

	function BillboardGlow:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then return end
		self.debug_show = Slab.BeginWindow("billboard_glow", {
			Title = "BillboardGlow",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		if Slab.CheckBox(flags.group, "group", { Id = "billboard_glow.group" }) then
			flags.group = not flags.group
		end
		Slab.SameLine()
		if Slab.CheckBox(flags.blockers, "blockers", { Id = "billboard_glow.blockers" }) then
			flags.blockers = not flags.blockers
		end
		Slab.SameLine()
		if Slab.CheckBox(flags.outline, "outline", { Id = "billboard_glow.outline" }) then
			flags.outline = not flags.outline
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

		if flags.blockers then
			self:debug_edit_blockers()
		end

		Slab.EndWindow()
	end

	function BillboardGlow:debug_edit(pool, group_id)
		assert:type_or_nil(group_id, T_STR)
		for i, e in ipairs(pool) do
			if group_id and i ~= 1 then
				return
			end

			local id = e:get("id").value
			if Slab.BeginTree(id, { Title = id }) then
				Slab.Indent()
				Slab.PushID(id)
				local gd = e:get("glow_disabled")
				if Slab.CheckBox(gd, "Disabled", { Id = "disabled" }) then
					local is_d
					if gd then
						e:remove("glow_disabled")
						is_d = false
					else
						e:give("glow_disabled")
						is_d = true
					end
					if group_id then
						self:glow_group_set_disable(group_id, is_d, e)
					end
				end

				local pos = e:get("pos")
				local nx, _, dx = UIWrapper.edit_number("x", pos.x, true)
				local ny, _, dy = UIWrapper.edit_number("y", pos.y, true)
				local nz, _, dz = UIWrapper.edit_range("z", pos.z, 1, 256, true)

				local g = e:get("billboard_glow")
				local ns, _, _ = UIWrapper.edit_range("size", g.size, 0, 16, false)
				local intensity, _, _ = UIWrapper.edit_range("intensity", g.intensity, 0, 5, false)

				local pulse = e:get("glow_pulse")
				if pulse then
					local speed, _, _ = UIWrapper.edit_range("speed", pulse.speed, 0, 10, true)
					local amp, _, _ = UIWrapper.edit_range("amplitude", pulse.amplitude, 0, 10, false)
					pulse.speed = speed
					pulse.amplitude = amp
				end

				local color = e:get("color").value
				local nr, _, _ = UIWrapper.edit_range("r", color[1], 0, 1)
				local ng, _, _ = UIWrapper.edit_range("g", color[2], 0, 1)
				local nb, _, _ = UIWrapper.edit_range("b", color[3], 0, 1)

				if group_id then
					for _, e2 in ipairs(self.groups[group_id]) do
						local pos2 = e2:get("pos")
						pos2.x = pos2.x - dx
						pos2.y = pos2.y - dy
						pos2.z = pos2.z - dz
						local glow2 = e2:get("billboard_glow")
						glow2.size = ns
						glow2.intensity = intensity
						local color2 = e2:get("color").value
						color2[1] = nr
						color2[2] = ng
						color2[3] = nb
					end
				else
					pos.x = nx
					pos.y = ny
					pos.z = nz
					g.size = ns
					g.intensity = intensity
					color[1] = nr
					color[2] = ng
					color[3] = nb
				end

				Slab.PopID()
				Slab.Unindent()
				Slab.EndTree()
			end
		end
	end

	function BillboardGlow:debug_edit_blockers()
		for ri, e in ipairs(self.pool_blocker_rect) do
			local id_comp = e:get("id")
			local id
			if id_comp then
				id = id_comp.value
			else
				id = "rect_blocker"
			end
			local tree_id = id .. ".rect." .. ri
			if Slab.BeginTree(tree_id, { Title = id }) then
				Slab.Indent()
				Slab.PushID(tree_id)
				local gd = e:get("glow_blocker_disabled")
				if Slab.CheckBox(gd, "Disabled", { Id = "disabled" }) then
					if gd then
						e:remove("glow_blocker_disabled")
					else
						e:give("glow_blocker_disabled")
					end
				end

				local pos = e:get("pos")
				local nx, _, _ = UIWrapper.edit_number("x", pos.x, true)
				local ny, _, _ = UIWrapper.edit_number("y", pos.y, true)
				local nz, _, _ = UIWrapper.edit_range("z", pos.z, 1, 256, true)

				local rect = e:get("rect")
				local nw, _, _ = UIWrapper.edit_range("w", rect.w, 1, 512, true)
				local nh, _, _ = UIWrapper.edit_range("h", rect.h, 1, 512, true)

				pos.x = nx
				pos.y = ny
				pos.z = nz
				rect.w = nw
				rect.h = nh
				rect.half_w = rect.w / 2
				rect.half_h = rect.h / 2

				Slab.PopID()
				Slab.Unindent()
				Slab.EndTree()
			end
		end

		for ci, e in ipairs(self.pool_blocker_circle) do
			local id_comp = e:get("id")
			local id
			if id_comp then
				id = id_comp.value
			else
				id = "circle_blocker"
			end
			local tree_id = id .. ".circle." .. ci
			if Slab.BeginTree(tree_id, { Title = id }) then
				Slab.Indent()
				Slab.PushID(tree_id)
				local pos = e:get("pos")
				local nx, _, _ = UIWrapper.edit_number("x", pos.x, true)
				local ny, _, _ = UIWrapper.edit_number("y", pos.y, true)
				local nz, _, _ = UIWrapper.edit_range("z", pos.z, 1, 256, true)

				local circle = e:get("circle")
				local nr, _, _ = UIWrapper.edit_range("radius", circle.radius, 1, 512, true)

				pos.x = nx
				pos.y = ny
				pos.z = nz
				circle.radius = nr
				circle.segments = circle.radius

				Slab.PopID()
				Slab.Unindent()
				Slab.EndTree()
			end
		end
	end

	function BillboardGlow:debug_draw_outlines(camera)
		if not self.debug_show then return end
		if not flags.outline then return end

		local orig_lw = love.graphics.getLineWidth()
		love.graphics.setLineWidth(1)
		love.graphics.setColor(1, 0, 0, 1)
		camera:attach()

		for _, e in ipairs(self.pool_blocker_rect) do
			local pos = e:get("pos")
			local rect = e:get("rect")
			local x = pos.x - rect.half_w
			local y = pos.y - rect.half_h
			love.graphics.rectangle(Enums.mode.line, x, y, rect.w, rect.h)
		end

		for _, e in ipairs(self.pool_blocker_circle) do
			local pos = e:get("pos")
			local circle = e:get("circle")
			love.graphics.circle(Enums.mode.line, pos.x, pos.y, circle.radius, circle.segments)
		end

		local tex = self.glow_texture
		local w, h = tex:getDimensions()
		for _, e in ipairs(self.pool) do
			local pos = e:get("pos")
			local g = e:get("billboard_glow")
			love.graphics.circle(Enums.mode.line, pos.x + w/2, pos.y + h/2, w/g.size, 32)
		end

		camera:detach()
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setLineWidth(orig_lw)
	end

	function BillboardGlow:glow_group_set_disable(group_id, is_d, e)
		assert(Enums.glow_group[group_id], group_id)
		for _, other in ipairs(self.groups[group_id]) do
			if e ~= other then
				if is_d then
					other:give("glow_disabled")
				else
					other:remove("glow_disabled")
				end
			end
		end
	end
end

return BillboardGlow
