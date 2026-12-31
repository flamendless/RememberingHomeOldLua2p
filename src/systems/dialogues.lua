local DialogueHandlers = require("dialogue_handlers")

local DialoguesSystem = Concord.system()

local KNOT_ENTER_EMITS = {
	generator_start_fail = "ev_generator_start_fail",
	generator_start_success = "ev_generator_start_success",
	car_run_to_house = "ev_item_examine_lighter_guide",
}

local BG_PAD_X = 8
local BG_PAD_BOTTOM = 8
local BG_PAD_TOP = 8

local function is_light_switch_dialogue_knot(dialogue_key)
	return dialogue_key == Enums.dialogue_knot.__light_switch_on__
		or dialogue_key == Enums.dialogue_knot.__light_switch_off__
end

local function build_dialogue_cfg(cam)
	assert:type(cam, T_TAB)
	local font = Resources.data.fonts.dialogue
	local wl, wt, ww, wh = cam:getWindow()
	local barh = wh * CAM_BAR_RATIO
	local basey = wt + wh - barh + 12
	local offx = wl + 16

	return {
		textbox = {
			x = offx,
			y = basey,
			width = ww - 32,
			height = font:getHeight(),
			typewriter_speed = 40,
			font = font,
			padding = 0,
			background_color = Palette.colors.black,
			border_color = Palette.colors.black,
		},
		choicelist = {
			x = offx,
			y = basey,
			width = ww - 32,
			button_height = font:getHeight(),
			font = font,
			padding = 48,
			background_color = Palette.colors.black,
			border_color = Palette.colors.black,
		},
	}
end

local function create_choice_bloodbar_mid(cfg)
	Log.info("created new choice bloodbar mid")
	return {
		instance = BloodBar({
			speed = 8,
			opacity = 1,
			tint = 2,
			direction = {0, -1},
			enabled = true,
		}),
		x = cfg.choicelist.x + cfg.choicelist.width/2,
		y = cfg.choicelist.y + 36,
		w = 24,
		h = 60,
		tween = nil,
	}
end

function DialoguesSystem:init(world)
	assert:world(world)
	self.world = world
	self.typewriter_paused = false
	self.force_paused_keys = nil
end

function DialoguesSystem:clear_force_paused()
	if not self.force_paused_keys then
		return
	end
	for _, key in ipairs(self.force_paused_keys) do
		local e_to_unpause = self.world:getEntityByKey(key)
		if e_to_unpause then
			e_to_unpause:remove("paused")
		end
	end
	self.force_paused_keys = nil
end

function DialoguesSystem:setup_dialogue_ui(cam)
	assert:type(cam, T_TAB)

	self.cfg = build_dialogue_cfg(cam)

	self.blood_bar_mid = create_choice_bloodbar_mid(self.cfg)
	self.blood_bars = {
		BloodBar({speed = 1, opacity = 0, enabled = true}),
		BloodBar({speed = 1, opacity = 0, enabled = true}),
	}

	self.dialogue_bg = DialogueSmear({
		palette = "red",
		speed = 0.72,
		opacity = 0.61,
		enabled = true,
		fade_top = 0.01,
		intensity = 2,
		noise_intensity = 1,
		min_shade = 0.09,
		tint = 4,
		shade_strength = 0.36,
		highlight = 1.76,
		shadow = 0.4,
	})
	self.bg_pad_x = BG_PAD_X
	self.bg_pad_top = BG_PAD_TOP
	self.bg_pad_bottom = BG_PAD_BOTTOM
	if DEV then
		self.debug_preview_smear = false
		self.debug_show_smear_rect = false
	end

	self.ui = LoveInk.DialogueUI.new(self.cfg)
	self.ui.on_choice_made = function(index)
		self.knot_enter_emitted = nil
		self:show_dialogue_content(self.dialogue:choose(index))
	end

	if not self.e_simple_dialogue then
		self.e_simple_dialogue = Concord.entity(self.world):give("id", "simple_dialogue")
	end
end

function DialoguesSystem:dialogue_bg_rect()
	local cam = self.world:getResource("camera")
	local wl, wt, ww, wh
	if cam then
		wl, wt, ww, wh = cam:getWindow()
	else
		wl, wt = 0, 0
		ww, wh = love.graphics.getDimensions()
	end
	local top_y = self.cfg and self.cfg.textbox.y or (wt + wh)
	if self.ui then
		for _, component in ipairs(self.ui.components) do
			if component.visible and (component.id == "textbox" or component.id == "choicelist") then
				top_y = math.min(top_y, component.y)
			end
		end
	end
	local pad_x = self.bg_pad_x or BG_PAD_X
	local pad_top = self.bg_pad_top or BG_PAD_TOP
	local pad_bottom = self.bg_pad_bottom or BG_PAD_BOTTOM
	top_y = top_y - pad_top
	local bottom = wt + wh
	local h = bottom - top_y - pad_bottom
	if h <= 0 then
		return wl + pad_x, top_y, ww - pad_x * 2, 0
	end
	return wl + pad_x, top_y, ww - pad_x * 2, h
end

function DialoguesSystem:draw_dialogue_smear()
	if not self.dialogue_bg then return end
	local x, y, w, h = self:dialogue_bg_rect()
	if h <= 0 then return end
	self.dialogue_bg:draw(x, y, w, h)
	if DEV and self.debug_show_smear_rect then
		love.graphics.setColor(0, 1, 0, 0.85)
		love.graphics.rectangle(Enums.mode.line, x, y, w, h)
		love.graphics.setColor(1, 1, 1, 1)
	end
end

function DialoguesSystem:state_setup()
	local current_id = string.lower(GameStates.current_id)
	Log.info("Loading dialogues data", current_id)

	local data = Data.Dialogues[current_id]
	if not data then
		Log.warn("No current id '%s' defined in Dialogues data", current_id)
		return
	end

	self.dialogue = LoveInk.Dialogue.new(data, Enums.dialogue_knot.start)
	self.choices_history = {}
	self.await_interact_release = false
	self.require_interact_release_before_use = false
	self.dialogue_advance_pending = false
end

function DialoguesSystem:ev_main_camera_setup(cam)
	assert:type(cam, T_TAB)
	self:setup_dialogue_ui(cam)
end

function DialoguesSystem:editor_viewport_changed()
	if self.dialogue then
		local cam = self.world:getResource("camera")
		if cam then
			self:setup_dialogue_ui(cam)
		end
	end
end

function DialoguesSystem:start_dialogue(e, e_other, override_dialogue_key)
	assert:entity(e)
	assert:entity(e_other)
	assert:type_or_nil(override_dialogue_key, T_STR)
	assert(self.ui, "dialogue ui not ready")
	local dialogue_key = override_dialogue_key or e_other:get("dialogue_key").value
	assert:type(dialogue_key, T_STR)
	dialogue_key = DialogueHandlers.resolve_interact_dialogue_key(self.world, dialogue_key)

	if dialogue_key == Enums.dialogue_knot.__light_switch_on_min__
		or dialogue_key == Enums.dialogue_knot.__light_switch_off_min__ then
		self.world:emit("toggle_light_switch")
		self.await_interact_release = Inputs.down(Enums.input.interact)
		self.require_interact_release_before_use = true
		return
	end

	local restart = e_other == self.e_simple_dialogue
	if restart or self.dialogue:getCurrentKnot() ~= dialogue_key then
		if is_light_switch_dialogue_knot(dialogue_key) then
			self.world:emit("toggle_light_switch")
		end
		self.blood_bar_mid = create_choice_bloodbar_mid(self.cfg)

		self.e_dialogue = e_other
		self.knot_enter_emitted = nil
		self.dialogue:divertTo(dialogue_key)
		self:show_dialogue_content(self.dialogue:getNext())
		self.await_interact_release = Inputs.down(Enums.input.interact)
		if is_light_switch_dialogue_knot(dialogue_key) then
			self.require_interact_release_before_use = true
			self.world:emit("lock_player_capabilities")
			self.light_switch_movement_locked = true
		end
		self.dialogue_advance_pending = false
		self.typewriter_paused = false

		self:clear_force_paused()
		if e_other:has("dialogue_force_pause") then
			self.force_paused_keys = {}
			for _, key in ipairs(e_other:get("dialogue_force_pause").values) do
				local e_to_pause = self.world:getEntityByKey(key)
				if e_to_pause then
					e_to_pause:give("paused")
					self.force_paused_keys[#self.force_paused_keys + 1] = key
				else
					Log.warning("Key was referenced in dialogue_force_pause but does not exist in world", key)
				end
			end
		end
	end
end

function DialoguesSystem:start_dialogue_simple(dialogue_key)
	assert:type(dialogue_key, T_STR)
	assert(self.e_simple_dialogue, "simple dialogue entity not ready")
	local e_player = self.world:getResource("e_player")
	assert(e_player ~= nil, "player entity must be alive at this point")
	self:start_dialogue(e_player, self.e_simple_dialogue, dialogue_key)
end

function DialoguesSystem:force_end_dialogue()
	self.dialogue:divertTo(Enums.dialogue_knot.fin)
	self:check_if_fin()
end

function DialoguesSystem:emit_knot_enter_events()
	local knot = self.dialogue:getCurrentKnot()
	if knot == self.knot_enter_emitted then
		return
	end
	local emit_name = KNOT_ENTER_EMITS[knot]
	if not emit_name then
		return
	end
	self.knot_enter_emitted = knot
	self.world:emit(emit_name, self.world:getResource("e_player"), self.e_dialogue)
end

function DialoguesSystem:show_dialogue_content(content)
	self:emit_knot_enter_events()
	self.current_content = content
	if content then
		self.ui:showContent(content)
	end
	self:check_if_fin()
end

function DialoguesSystem:check_if_fin()
	if self.dialogue:getCurrentKnot() == Enums.dialogue_knot.fin then
		if self.light_switch_movement_locked then
			self.world:emit("unlock_player_capabilities")
			self.light_switch_movement_locked = false
		end
		self:clear_force_paused()
		self.typewriter_paused = false
		self.world:emit("ev_dialogue_fin")
		self.current_content = nil
		self.e_dialogue = nil
		self.ui:showContent({ type = "end" })
	end
end

function DialoguesSystem:ev_advance()
	if self.current_content then
		if self.current_content.type == "text" then
			self.typewriter_paused = false
			if self.ui:isTextComplete() then
				self:show_dialogue_content(self.dialogue:getNext())
			else
				self.ui:skipTypewriter()
			end
		elseif self.current_content.type == "choice" then
			self.blood_bar_mid = create_choice_bloodbar_mid(self.cfg)
		end

		self:check_if_fin()
	end
end

local function dialogue_blocked_by_item_examine(world)
	local sys = world:getSystem(ECS.get_system_class("item_examine"))
	return sys and sys.is_open
end

function DialoguesSystem:state_update(dt)
	assert:type(dt, T_NUM)
	if not self.dialogue then return end
	if dialogue_blocked_by_item_examine(self.world) then
		return
	end

	-- if self.dialogue:getCurrentKnot() == Enums.dialogue_knot.fin then
	-- 	self.current_content = nil
	-- end

	if self.await_interact_release then
		if not Inputs.down(Enums.input.interact) then
			self.await_interact_release = false
		end
	elseif self.require_interact_release_before_use then
		if not Inputs.down(Enums.input.interact) then
			self.require_interact_release_before_use = false
		end
	elseif self.current_content and self.current_content.type == "text" then
		if not self.ui:isTextComplete() and Inputs.pressed(Enums.input.cancel) then
			self.typewriter_paused = not self.typewriter_paused
		elseif Inputs.pressed(Enums.input.interact) then
			self.dialogue_advance_pending = true
		elseif self.dialogue_advance_pending and Inputs.released(Enums.input.interact) then
			self.dialogue_advance_pending = false
			self:ev_advance()
		end
	end

	local hovered_index
	local is_repeat_choice
	for _, component in ipairs(self.ui.components) do
		if component.enabled then
			if component.id == "textbox" then
				local tw_dt = self.typewriter_paused and 0 or dt
				component:update(tw_dt)

			elseif component.id == "choicelist" then
				local has_choices = self.current_content
					and self.current_content.type == "choice"
					and #component.choices > 0

				hovered_index = component.hovered_index
				if hovered_index and has_choices then
					if self.choices_history[component] then
						is_repeat_choice = true
					else
						self.choices_history[component] = true
					end
				end

				if not has_choices then
					component.hovered_index = nil
					hovered_index = nil
				elseif Inputs.released(Enums.input.left) then
					component.hovered_index = 1
					hovered_index = 1
					self.blood_bars[hovered_index].data.opacity = 1
				elseif Inputs.released(Enums.input.right) then
					component.hovered_index = 2
					hovered_index = 2
					self.blood_bars[hovered_index].data.opacity = 1
				elseif Inputs.released(Enums.input.interact) then
					if component.hovered_index and component.on_choice then
						component.on_choice(component.hovered_index)
					end
				end
			end
		end
	end

	if not self.blood_bar_mid.tween and hovered_index and not is_repeat_choice then
		self.blood_bar_mid.tween = Flux.to(
			self.blood_bar_mid.instance.data,
			1,
			{ opacity = 0 }
		):onupdate(function()
			self.blood_bar_mid.instance:update(dt)
		end)

		local bb = self.blood_bars[hovered_index]
		Flux.to(bb.data, 0.5, {opacity = 1}):onupdate(function() bb:update(dt) end)
	end

	self.blood_bar_mid.instance:update(dt)

	for i, bb in ipairs(self.blood_bars) do
		local hovered = (i == hovered_index)
		bb.data.speed = hovered and 1.2 or 0.6
		bb.data.tint = hovered and 2 or 1
		bb.data.opacity = hovered and 1.0 or 0
		bb:update(dt)
	end

	local smear_active = self.dialogue_bg
		and (self.current_content or (DEV and self.debug_preview_smear))
	if smear_active then
		self.dialogue_bg:update(dt)
	end
end

function DialoguesSystem:state_draw()
end

function DialoguesSystem:draw_ui()
	if not self.dialogue then return end
	if dialogue_blocked_by_item_examine(self.world) then
		return
	end
	if DEV and self.debug_preview_smear and not self.current_content then
		self:draw_dialogue_smear()
	end
	if self.current_content and not self.dialogue:hasEnded() then
		local f = love.graphics.getFont()
		self:custom_dialogue_ui_draw()
		-- self.ui:draw() -- original
		love.graphics.setFont(f)
	end
end

function DialoguesSystem:custom_textbox_ui_draw(component)
	assert:type(component, T_TAB)
	if not component.visible then return end
	local fh = component.font:getHeight()
	local text_y = component.y + component.padding

	love.graphics.setColor(component.text_color)
	if self.current_content.tags then
		for _, tag in ipairs(self.current_content.tags) do
			if tag == Enums.dialogue_tags.important then
				love.graphics.setColor(Palette.colors.dialogue_important)
				break
			end
			if DEV then Log.warn("unhandled dialogue tag", tag) end
		end
	end
	love.graphics.setFont(component.font)

	local max_width = component.width - (component.padding * 2)
	local _, wrapped_text = component.font:getWrap(component.display_text, max_width)

	for _, line in ipairs(wrapped_text) do
		-- love.graphics.print(line, component.x + component.padding, text_y)
		love.graphics.printf(line, component.x + component.padding, text_y, component.width, Enums.align_mode.center)
		text_y = text_y + fh
	end

	if component.is_complete then
		love.graphics.setColor(1, 1, 1, 0.5 + 0.5 * math.sin(love.timer.getTime() * 4))
		local indicator = Inputs.rev_map.interact
		local indicator_width = component.font:getWidth(indicator)
		love.graphics.print(indicator,
			component.x + component.width - component.padding - indicator_width,
			component.y + component.height - component.padding - fh)
	end
end

function DialoguesSystem:custom_choicelist_ui_draw(component)
	assert:type(component, T_TAB)
	if not component.visible or #component.choices == 0 then return end
	local fh = component.font:getHeight()
	local draw_y = component.y

	if component.prompt then
		love.graphics.setColor(component.text_color)
		love.graphics.setFont(component.font)
		love.graphics.printf(component.prompt, component.x, draw_y, component.width, Enums.align_mode.center)
		draw_y = draw_y + fh + component.spacing
	end

	local max_tw = 0
	for _, choice in ipairs(component.choices) do
		local choice_text = type(choice) == T_STR and choice or choice[1]
		max_tw = math.max(max_tw, component.font:getWidth(choice_text))
	end

	local centerx = component.x + component.width / 2

	self.blood_bar_mid.instance:draw(
		self.blood_bar_mid.x - self.blood_bar_mid.w / 2,
		self.blood_bar_mid.y,
		self.blood_bar_mid.w,
		self.blood_bar_mid.h
	)

	for i, choice in ipairs(component.choices) do
		local choice_text = type(choice) == T_STR and choice or choice[1]

		local rw = max_tw + component.padding * 2
		local rh = fh + component.padding/3
		local by = draw_y - rh/6
		local bx = 0

		if i == 1 then
			bx = component.x + component.width / 4 - rw/2
		elseif i == 2 then
			bx = component.x + component.width * 0.75 - rw/2
		end

		local bb = self.blood_bars[i]
		bb:draw(bx, by, rw, rh)

		love.graphics.setColor(component.text_color)
		love.graphics.setFont(component.font)

		local limit = component.width/2
		if i == 1 then
			love.graphics.printf(choice_text, component.x, draw_y, limit, Enums.align_mode.center)
		elseif i == 2 then
			love.graphics.printf(choice_text, centerx, draw_y, limit, Enums.align_mode.center)
		end
	end
end

local mapping = {
	textbox = DialoguesSystem.custom_textbox_ui_draw,
	choicelist = DialoguesSystem.custom_choicelist_ui_draw,
}

function DialoguesSystem:custom_dialogue_ui_draw()
	self:draw_dialogue_smear()
	for _, component in ipairs(self.ui.components) do
		local fn = mapping[component.id]
		if DEV then
			assert(fn ~= nil, "unimplemented custom renderer for component " .. component.id)
		end
		fn(self, component)
	end
end

if DEV then
	local function sorted_story_knot_names(dialogue)
		local names = {}
		for knot_name in pairs(dialogue.story_data) do
			names[#names + 1] = knot_name
		end
		table.sort(names)
		return names
	end

	function DialoguesSystem:debug_update(dt)
	assert:type(dt, T_NUM)
		if not self.debug_show then return end

		self.debug_show = Slab.BeginWindow("dialogues", {
			Title = "Dialogues",
			IsOpen = self.debug_show,
			ConstrainPosition = GameLayout.active(),
		})
		Slab.Text("ID: " .. GameStates.current_id)

		local start_disabled = self.current_content ~= nil
		if Slab.Button("start", { Disabled = start_disabled }) then
			if self.dialogue:getCurrentKnot() == Enums.dialogue_knot.fin then
				self.dialogue:divertTo("start")
			end
			self.current_content = self.dialogue:getNext()
			self.ui:showContent(self.current_content)
		end

		Slab.Text("Dialogue:")
		Slab.Indent()
		if self.e_dialogue then
			Slab.Text("Dialogue Entity ID: " .. self.e_dialogue:get("id").value)
		end
		if self.dialogue then
			local current_knot = self.dialogue:getCurrentKnot()
			Slab.Text("Current Knot: " .. current_knot)
			if Slab.BeginTree("dialogues.knot_visits", { Label = "Knot visit counts" }) then
				for _, knot_name in ipairs(sorted_story_knot_names(self.dialogue)) do
					local count = self.dialogue:getKnotVisitCount(knot_name)
					local line = knot_name .. ": " .. count
					if knot_name == current_knot then
						line = line .. " (current)"
					end
					Slab.Text(line)
				end
				Slab.EndTree()
			end
		end
		Slab.Unindent()

		local _ = Slab.CheckBox(self.ui:isTextComplete(), "Is Text Complete")
		if self.current_content then
			Slab.Text("Current Content:")
			Slab.Indent()
			Slab.Text("Type: " .. self.current_content.type)
			Slab.Text("Content: " .. (self.current_content.content or ""))
			Slab.Text("Speaker: " .. (self.current_content.speaker or ""))
			Slab.Unindent()
		end

		if self.dialogue_bg then
			Slab.Separator()
			Slab.Text("Dialogue smear")
			Slab.Indent()
			local bg = self.dialogue_bg
			local d = bg.data
			local _
			if Slab.CheckBox(self.debug_preview_smear, "Preview without dialogue") then
				self.debug_preview_smear = not self.debug_preview_smear
			end
			if Slab.CheckBox(self.debug_show_smear_rect, "Show layout rect") then
				self.debug_show_smear_rect = not self.debug_show_smear_rect
			end
			if Slab.CheckBox(bg.enabled, "Enabled") then
				bg.enabled = not bg.enabled
			end
			if Slab.CheckBox(d.palette >= 0.5, "Black palette") then
				if d.palette >= 0.5 then
					d.palette = 0
				else
					d.palette = 1
				end
			end
			d.opacity, _, _ = UIWrapper.edit_range("opacity", d.opacity, 0, 1, false)
			d.speed, _, _ = UIWrapper.edit_range("speed", d.speed, 0, 4, false)
			d.fade_top, _, _ = UIWrapper.edit_range("fade_top", d.fade_top, 0.01, 0.8, false)
			d.intensity, _, _ = UIWrapper.edit_range("intensity", d.intensity, 0, 2, false)
			d.noise_intensity, _, _ = UIWrapper.edit_range("noise_intensity", d.noise_intensity, 0, 1, false)
			d.min_shade, _, _ = UIWrapper.edit_range("min_shade", d.min_shade, 0, 1, false)
			d.tint, _, _ = UIWrapper.edit_range("tint", d.tint, 0.25, 4, false)
			d.shade_strength, _, _ = UIWrapper.edit_range("shade_strength", d.shade_strength, 0, 1.5, false)
			d.highlight, _, _ = UIWrapper.edit_range("highlight", d.highlight, 0, 3, false)
			d.shadow, _, _ = UIWrapper.edit_range("shadow", d.shadow, 0, 2, false)
			self.bg_pad_x, _, _ = UIWrapper.edit_range("pad_x", self.bg_pad_x, 0, 120, true)
			self.bg_pad_top, _, _ = UIWrapper.edit_range("pad_top", self.bg_pad_top, 0, 120, true)
			self.bg_pad_bottom, _, _ = UIWrapper.edit_range("pad_bottom", self.bg_pad_bottom, 0, 120, true)
			Slab.Text("Time: " .. string.format("%.2f", d.time))
			local x, y, w, h = self:dialogue_bg_rect()
			Slab.Text(string.format("Rect: %.0f, %.0f  %.0fx%.0f", x, y, w, h))
			if Slab.Button("Print smear") then
				print("dialogue_smear opacity", d.opacity)
				print("dialogue_smear speed", d.speed)
				print("dialogue_smear fade_top", d.fade_top)
				print("dialogue_smear intensity", d.intensity)
				print("dialogue_smear noise_intensity", d.noise_intensity)
				print("dialogue_smear min_shade", d.min_shade)
				print("dialogue_smear tint", d.tint)
				print("dialogue_smear shade_strength", d.shade_strength)
				print("dialogue_smear highlight", d.highlight)
				print("dialogue_smear shadow", d.shadow)
				print("dialogue_smear palette", d.palette)
				print("dialogue_smear pad", self.bg_pad_x, self.bg_pad_top, self.bg_pad_bottom)
			end
			Slab.Unindent()
		end
		Slab.EndWindow()
	end
end

return DialoguesSystem
