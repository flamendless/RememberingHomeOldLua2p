local AnimationDataSync = {}

local X_IDLE_WALK = 0
local X_RUN = 0
local BY1 = -11
local BY2 = -12

AnimationDataSync.flashlight = {
	idle = {
		[1] = { x = X_IDLE_WALK, y = BY1, dy = 0 }, --38, 17
		[6] = { x = X_IDLE_WALK, y = BY2, dy = 0 }, --38, 16
	},
	walk = {
		[1] = { x = X_IDLE_WALK, y = BY1, dy = 0 },
		[2] = { x = X_IDLE_WALK, y = BY2, dy = 0 },
		[4] = { x = X_IDLE_WALK, y = BY1, dy = 0 },
		[6] = { x = X_IDLE_WALK, y = BY2, dy = 0 },
		[8] = { x = X_IDLE_WALK, y = BY1, dy = 0 },
	},
	run = {
		[1] = { x = X_RUN, y = -10, dy = 0 }, --40, 19
		[3] = { x = X_RUN, y = -9, dy = 0.1 }, --40, 20
		[6] = { x = X_RUN, y = -10, dy = 0 },
	},
}

return AnimationDataSync
