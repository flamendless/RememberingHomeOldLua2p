

Concord.component("can_move")
Concord.component("can_run")
Concord.component("can_open_door")
Concord.component("can_interact")
Concord.component("can_lighter")
Concord.component("block_lighter_close")

Concord.component("can_move_left_only")
Concord.component("can_move_right_only")

Concord.component("scripted_move_dir", function(c, dir)
	assert:type(dir, "number")
	assert(dir == -1 or dir == 1, dir)
	c.dir = dir
end)

Concord.component("is_running", function(c)
	c.value = false
end)

Concord.component("is_interacting", function(c)
	c.value = false
end)

Concord.component("body", function(c)
	c.dx = 0
	c.dir = 1
	c.vel_x = 0
	c.vel_y = 0
	c.vel = vec2()
end)

Concord.component("prev_can", function(c, e_player)
	assert:entity(e_player)
	c.value = {
		move = e_player:has("can_move"),
		run = e_player:has("can_run"),
		interact = e_player:has("can_interact"),
		open_door = e_player:has("can_open_door"),
		can_lighter = e_player:has("can_lighter"),
	}
end)
