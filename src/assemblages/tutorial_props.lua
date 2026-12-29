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

return TutorialProps