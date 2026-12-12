local ID = Concord.system({
	pool = { "id" },

	pool_dev = { "id", "sprite", "pos" },
})

function ID:init(world)
	assert:world(world)
	self.world = world
	self.ref_id = {}

	self.pool.onAdded = function(pool, e)
		local id = e:get("id")
		if not e:has("preserve_id") then
			local ref_id = self.ref_id[id.value]
			if ref_id then
				self.ref_id[id.value] = self.ref_id[id.value] + 1
				id.value = id.value .. "_" .. self.ref_id[id.value]
			else
				self.ref_id[id.value] = 1
			end
		end

		self.world:emit("on_add_entity", e)

		Log.info("Added entity:", id.value)
	end

	self.pool.onRemoved = function(pool, e)
		local id
		if e:has("id") then
			id = e:get("id").value
		end
		if id then
			self.ref_id[e:get("id").value] = nil
		else
			for i = #pool, 1, -1 do
				if e == pool[i] then
					table.remove(self.ref_id, i)
				end
			end
		end

		self.world:emit("on_remove_entity", e)

		Log.info("Removed entity:", id or tostring(e))
	end
end

if DEV then
	local flags = {
		right_clicked = false,
	}
	local e_right_clicked
	local fnt = love.graphics.newFont(8)
	fnt:setFilter(Enums.texture_filter.nearest, Enums.texture_filter.nearest)

	function ID:debug_e_right_clicked(e)
	assert:entity(e)
		e_right_clicked = e
		flags.right_clicked = true
	end

	function ID:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then
			return
		end
		if e_right_clicked then
			flags.right_clicked = Slab.BeginWindow("id_components", {
				Title = "Components",
				IsOpen = flags.right_clicked,
				ConstrainPosition = GameLayout.active(),
			})
			for _, c in pairs(e_right_clicked) do
				if type(c) == T_TAB and c.__isComponent then
					Slab.Text(c.__name)
				end
			end
			Slab.EndWindow()

			if not flags.right_clicked then
				e_right_clicked = nil
			end
		end
	end

	function ID:debug_draw()
		if not self.debug_show then
			return
		end
		local camera = self.world:getResource("camera")
		if not camera then
			return
		end
		local mx, my = love.mouse.getPosition()
		mx, my = GameLayout.camera_to_world(camera, mx, my)
		local v = vec2(mx, my)
		local r, g, b, a = love.graphics.getColor()
		love.graphics.push()
		love.graphics.setColor(1, 0, 0, 0.75)
		love.graphics.setFont(fnt)

		for _, e in ipairs(self.pool_dev) do
			local id = e:get("id").value
			local px, py, iw, ih = Helper.get_ltwh(e)
			local iw2, ih2 = iw / 2, ih / 2
			local av = vec2(px + iw2, py + ih2)
			local hs = vec2(iw2, ih2)
			local hovered = intersect.aabb_point_overlap(av, hs, v)
			if hovered then
				love.graphics.print(id, px, py)
			end
		end
		love.graphics.setColor(r, g, b, a)
		love.graphics.pop()
	end
end

return ID
