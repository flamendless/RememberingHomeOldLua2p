local TutorialProps = {}

function TutorialProps.outside(world)
	assert:world(world)
	if world:getEntityByKey("tutorial_window_scratch") then
		return
	end
	local clip = Animation.get("tutorial_window_scratch")
	Concord.entity(world)
		:give("key", "tutorial_window_scratch")
		:give("id", "tutorial_window_scratch")
		:give("pos", 207, 223)
		:give("animation", Animation.new_single(clip, true))
		:give("z_index", 3, false)
		:give("hidden")
end

function TutorialProps.shed_lighter_hint(world, x, y)
	assert:world(world)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	Concord.entity(world)
		:give("key", "tutorial_shed_lighter_hint")
		:give("id", "tutorial_shed_lighter_hint")
		:give("sprite", "shed_lighter_hint", "images")
		:give("pos", x, y)
		:give("z_index", 5, false)
		:give("hidden")
end

return TutorialProps