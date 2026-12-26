local TestHooks = {}

function TestHooks.state_is(id)
	return GameStates.current_id == id and GameStates.is_ready
end

function TestHooks.get_menu()
	if GameStates.current_id ~= "Menu" or not GameStates.is_ready then
		return nil
	end
	return GameStates.world:getSystem(ECS.get_state_class("Menu"))
end

function TestHooks.get_list()
	if not GameStates.is_ready or not GameStates.world then
		return nil
	end
	return GameStates.world:getSystem(ECS.get_system_class("list"))
end

function TestHooks.menu_ready()
	local menu = TestHooks.get_menu()
	return menu ~= nil and not menu.is_transition
end

function TestHooks.menu_state_is(state_name)
	local menu = TestHooks.get_menu()
	if not menu or menu.is_transition then
		return false
	end
	return menu.current_state == Enums.menu_state[state_name]
end

function TestHooks.menu_mb_done()
	local menu = TestHooks.get_menu()
	return menu ~= nil and not menu.mb.flag_process
end

function TestHooks.menu_main_ready()
	return TestHooks.menu_state_is("menu") and TestHooks.menu_ready() and TestHooks.menu_mb_done()
end

function TestHooks.menu_sub_ready()
	return TestHooks.menu_state_is("sub_menu") and TestHooks.menu_ready()
end

function TestHooks.menu_settings_ready()
	return TestHooks.menu_state_is("settings") and TestHooks.menu_mb_done()
end

function TestHooks.menu_about_ready()
	return TestHooks.menu_state_is("about") and TestHooks.menu_mb_done()
end

function TestHooks.menu_list_cursor(expected)
	local list = TestHooks.get_list()
	if not list or not list.focused then
		return expected and false or nil
	end
	local group = list.groups[list.focused]
	if not group then
		return expected and false or nil
	end
	if expected then
		return group.cursor == expected
	end
	return group.cursor
end

function TestHooks.get_tutorial()
	if not (TestHooks.state_is("Outside") or TestHooks.state_is("Shed")) then
		return nil
	end
	return GameStates.world:getSystem(ECS.get_system_class("tutorial"))
end

function TestHooks.tutorial_beat_is(name)
	local tutorial = TestHooks.get_tutorial()
	if not tutorial or not tutorial.beat then
		return false
	end
	return tutorial.beat == Enums.tutorial_beat[name]
end

function TestHooks.tutorial_wait_is(kind)
	local tutorial = TestHooks.get_tutorial()
	if not tutorial then
		return false
	end
	return tutorial.wait_kind == kind
end

function TestHooks.tutorial_waiting_dialogue()
	local tutorial = TestHooks.get_tutorial()
	return tutorial ~= nil and tutorial.waiting_dialogue == true
end

function TestHooks.tutorial_step_is(name)
	return TestHooks.tutorial_beat_is(name) or TestHooks.tutorial_wait_is(name)
end

function TestHooks.get_dialogues()
	if not GameStates.is_ready or not GameStates.world then
		return nil
	end
	return GameStates.world:getSystem(ECS.get_system_class("dialogues"))
end

function TestHooks.dialogue_active()
	local dialogues = TestHooks.get_dialogues()
	return dialogues ~= nil and dialogues.current_content ~= nil
end

function TestHooks.dialogue_should_pump()
	local dialogues = TestHooks.get_dialogues()
	return dialogues ~= nil and dialogues.current_content ~= nil
end

function TestHooks.dialogue_is_choice()
	local dialogues = TestHooks.get_dialogues()
	if not dialogues or not dialogues.current_content then
		return false
	end
	return dialogues.current_content.type == "choice"
end

function TestHooks.get_player()
	if not GameStates.is_ready or not GameStates.world then
		return nil
	end
	return GameStates.world:getResource("e_player")
end

function TestHooks.player_can_move()
	local player = TestHooks.get_player()
	return player ~= nil and player.can_move ~= nil
end

function TestHooks.tutorial_explore_ready()
	return TestHooks.tutorial_beat_is("explore") and TestHooks.player_can_move()
end

function TestHooks.tutorial_window_scare_active()
	local world = GameStates.world
	if not world then
		return false
	end
	local e = world:getEntityByKey("tutorial_window_scratch")
	return e ~= nil and not e:has("hidden")
end

function TestHooks.door_is_locked(key)
	if not GameStates.is_ready or not GameStates.world then
		return false
	end
	local e = GameStates.world:getEntityByKey(key)
	return e ~= nil and e:has("is_door_ev")
end

function TestHooks.door_is_open(key)
	if not GameStates.is_ready or not GameStates.world then
		return false
	end
	local e = GameStates.world:getEntityByKey(key)
	return e ~= nil and e:has("is_door")
end

function TestHooks.player_near_x(x, tolerance)
	local player = TestHooks.get_player()
	if not player then
		return false
	end
	tolerance = tolerance or 24
	return math.abs(player:get("pos").x - x) <= tolerance
end

function TestHooks.get_entity_by_key(key)
	local world = GameStates.world
	if not world then
		return nil
	end
	local e = world:getEntityByKey(key)
	if e then
		return e
	end
	local room = world:getSystem(ECS.get_system_class("room"))
	if not room or not room.pool then
		return nil
	end
	for _, ent in ipairs(room.pool) do
		if ent:has("id") and ent:get("id").value == key then
			return ent
		end
	end
	return nil
end

function TestHooks.player_ready_to_interact_key(key)
	if not GameStates.is_ready or not GameStates.world then
		return false
	end
	local player = TestHooks.get_player()
	if not player then
		return false
	end
	local target = TestHooks.get_entity_by_key(key)
	if not target then
		return false
	end
	local px, py, pw, ph = Helper.get_collider_rect(player)
	local tx, ty, tw, th = Helper.get_collider_rect(target)
	if not Helper.is_in_interact_range(px, py, pw, ph, tx, ty, tw, th) then
		return false
	end
	return Helper.can_proceed_interact(player, target)
end

function TestHooks.player_ready_to_interact_door(key)
	if not TestHooks.state_is("Outside") then
		return false
	end
	return TestHooks.player_ready_to_interact_key(key)
end

function TestHooks.shed_room_lights_on()
	if not TestHooks.state_is("Shed") then
		return false
	end
	local world = GameStates.world
	if not world then
		return false
	end
	local ls = world:getSystem(ECS.get_system_class("light_switch"))
	if not ls or not ls.pool_lights then
		return false
	end
	for _, e in ipairs(ls.pool_lights) do
		if e:has("light_switch_id") and e:get("light_switch_id").value == "room" then
			return not e:has("light_disabled")
		end
	end
	return false
end

function TestHooks.player_ready_to_interact_shed()
	if not TestHooks.state_is("Outside") then
		return false
	end
	local player = TestHooks.get_player()
	local world = GameStates.world
	if not player or not world then
		return false
	end
	local shed = world:getEntityByKey("shed")
	if not shed then
		return false
	end
	local px, py, pw, ph = Helper.get_collider_rect(player)
	local sx, sy, sw, sh = Helper.get_collider_rect(shed)
	if not Helper.is_in_interact_range(px, py, pw, ph, sx, sy, sw, sh) then
		return false
	end
	return Helper.can_proceed_interact(player, shed)
end

function TestHooks.player_east_of_key(key)
	local player = TestHooks.get_player()
	if not player then
		return false
	end
	local target = TestHooks.get_entity_by_key(key)
	if not target then
		return false
	end
	local px, _, pw, _ = Helper.get_collider_rect(player)
	local tx, _, tw, _ = Helper.get_collider_rect(target)
	local player_cx = px + pw * 0.5
	local target_cx = tx + tw * 0.5
	return player_cx > target_cx
end

function TestHooks.player_west_of_key(key)
	local player = TestHooks.get_player()
	if not player then
		return false
	end
	local target = TestHooks.get_entity_by_key(key)
	if not target then
		return false
	end
	local px, _, pw, _ = Helper.get_collider_rect(player)
	local tx, _, tw, _ = Helper.get_collider_rect(target)
	local player_cx = px + pw * 0.5
	local target_cx = tx + tw * 0.5
	return player_cx < target_cx
end

function TestHooks.player_west_of_shed_door()
	return TestHooks.player_west_of_key("shed")
end

function TestHooks.player_in_shed_interact_range()
	return TestHooks.player_ready_to_interact_shed()
end

function TestHooks.player_faces_dir(dir)
	local player = TestHooks.get_player()
	if not player then
		return false
	end
	return player:get("body").dir == dir
end

return TestHooks
