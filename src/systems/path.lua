local Path = Concord.system({
	pool = { "path", "pos" },
	pool_move = { "path", "pos", "path_move", "path_speed" },
})

function Path:init(world)
	assert:world(world)
	self.world = world
end

function Path:get_points(e)
	assert:entity(e)
	local path = e:get("path")
	local has_bezier = e:has("apply_bezier_curve")
	local low = path.current_point
	local high = low + path.max

	if high > path.n_points then
		high = path.n_points
	end

	local points = {}
	for i = low, high do
		local p = path.points[i]
		if has_bezier then
			table.insert(points, p.x)
			table.insert(points, p.y)
		else
			table.insert(points, { x = p.x, y = p.y })
		end
	end

	if has_bezier then
		if #points < 4 then
			return nil, high
		end
		points = love.math.newBezierCurve(unpack(points))
	end

	return points, high
end

function Path:move_linear(dt, e, points)
	assert:type(dt, T_NUM)
	assert:entity(e)
	local pos = e:get("pos")
	local speed = e:get("path_speed").value

	local target = points[1]
	if not target then return false end

	local dx = target.x - pos.x
	local dy = target.y - pos.y
	local dist = math.sqrt(dx * dx + dy * dy)

	if dist == 0 then
		return true
	end

	local step = speed * dt
	if step >= dist then
		pos.x, pos.y = target.x, target.y
		return true
	end

	pos.x = pos.x + dx / dist * step
	pos.y = pos.y + dy / dist * step

	return false
end

function Path:move_curve(dt, e, points)
	assert:type(dt, T_NUM)
	assert:entity(e)
	local pos = e:get("pos")
	local speed = e:get("path_speed").value
	local bz = e:get("apply_bezier_curve")

	bz.t = (bz.t or 0) + dt / speed
	if bz.t > 1 then
		bz.t = 1
	end

	local x, y = points:evaluate(bz.t)
	pos.x, pos.y = x, y

	local reached = bz.t >= 1
	if reached then
		bz.t = 0
	end
	return reached
end

function Path:update(dt)
	assert:type(dt, T_NUM)
	for _, e in ipairs(self.pool_move) do
		local path = e:get("path")
		local points, high = self:get_points(e)

		local reached
		if e:has("apply_bezier_curve") then
			if not points then
				path.current_point = math.min(path.current_point + 1, path.n_points)
				if path.current_point >= path.n_points then
					path.current_point = 1
					if e:has("path_loop") then
						local p = path.points[1]
						local pos = e:get("pos")
						pos.x, pos.y = p.x, p.y
					end
				end
				reached = false
			else
				reached = self:move_curve(dt, e, points)
			end
		else
			reached = self:move_linear(dt, e, points)
		end

		if reached then
			if not e:has("apply_bezier_curve") then
				high = path.current_point + 1
			end
			path.current_point = high

			if path.current_point >= path.n_points then
				path.current_point = 1

				if e:has("path_repeat") or e:has("path_loop") then
					local p = path.points[1]
					local pos = e:get("pos")
					pos.x, pos.y = p.x, p.y
				end

				if e:has("on_path_reached_end") then
					local on_path_reached_end = e:get("on_path_reached_end")
					self.world:emit(
						on_path_reached_end.signal,
						unpack(on_path_reached_end.args)
					)
				end
			end
		end
	end
end

if DEV then
	local _
	local flags = {
		path = true,
		bezier = false,
	}
	local component_filter = "path"
	local alpha = 0.01

	function Path:debug_toggle_path(bool, filter)
		assert:type(bool, T_BOO)
		assert:type_or_nil(filter, T_STR)
		self.debug_show = bool
		flags.path = bool
		component_filter = filter
	end

	function Path:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end
		self.debug_show = Slab.BeginWindow("Path", {
			Title = "Path",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})

		if Slab.CheckBox(flags.path, "Path", { Id = "path.path" }) then
			flags.path = not flags.path
		end

		if Slab.CheckBox(flags.bezier, "Bezier", { Id = "path.bezier" }) then
			flags.bezier = not flags.bezier
		end

		alpha, _, _ = UIWrapper.edit_range("path_alpha", alpha, 0, 1, false)

		Slab.EndWindow()
	end

	function Path:debug_draw()
		if not self.debug_show then
			return
		end
		if flags.path then
			local scale = 1
			local camera = self.world:getResource("camera")
			if camera then
				scale = 1 / camera:getScale()
			end
			love.graphics.setLineWidth(scale/2)
			for _, e in ipairs(self.pool) do
				if component_filter and e:has(component_filter) then
					local path = e:get("path")
					if not flags.bezier then
						for i = 1, path.n_points - 1 do
							local a = path.points[i]
							local b = path.points[i + 1]
							if i < path.current_point then
								love.graphics.setColor(1, 0, 0, alpha)
							else
								love.graphics.setColor(1, 1, 0, alpha)
							end
							love.graphics.line(a.x, a.y, b.x, b.y)
						end
					else
						for i = 1, path.n_points - 2, 2 do
							local a = path.points[i]
							local b = path.points[i + 1]
							local c = path.points[i + 2]
							local bc = love.math.newBezierCurve({
								a.x,
								a.y,
								b.x,
								b.y,
								c.x,
								c.y,
							})
							if i < path.current_point then
								love.graphics.setColor(1, 0, 0, alpha)
							else
								love.graphics.setColor(1, 1, 0, alpha)
							end
							love.graphics.line(bc:render())
						end
					end
				end
			end
		end
	end
end

return Path
