T_NUM = "number"
T_STR = "string"
T_TAB = "table"
T_BOO = "boolean"
T_USR = "userdata"
T_FUN = "function"

GAME_SPEED_MULT = GAME_SPEED_MULT or 1
MAX_Z = 99
CAM_BAR_RATIO = 0.2

if DEV then
	love.filesystem.setRequirePath(love.filesystem.getRequirePath() .. ";modules/?.lua")
	local os = love.system.getOS()
	print("Loading luajit modules for ", os)
	if os == "Linux" then
		print("Loaded luajit modules for Linux")
	elseif os == "OS X" then
		require("jit_mac.p").start("lz")
	end
	print("Loaded luajit modules for ", os)
end

if PROF then
	PROF_CAPTURE = true
end
JPROF = require("modules.jprof.jprof")

UTF8 = require("utf8")
FFI = require("ffi")
Socket = require("socket")
Bit = require("bit")

Anim8 = require("modules.anim8.anim8")
Bitser = require("modules.bitser.bitser")
Bump = require("modules.bump.bump-niji")
Concord = require("modules.concord.concord")
Enum = require("modules.enum.enum")
Flux = require("flux_ext")
Gamera = require("modules.gamera.gamera")
Lily = require("modules.lily.lily")
if TEST.mode then
	local function noop() end
	Log = setmetatable({
		lovesave = false,
		quit = noop,
	}, {
		__index = function()
			return noop
		end,
	})
else
	Log = require("modules.log.log")
	if DEV then
		Log.level = "trace"
	else
		Log.level = "info"
	end
end
LoveInk = {
	Dialogue = require("modules.loveink.dialogue"),
	DialogueUI = require("modules.loveink.dialogue_ui"),
	Helpers = require("modules.loveink.story_helpers"),
}
LoveSplash = require("modules.splashes.o-ten-one")
Lume = require("modules.lume.lume")
ReflowPrint = require("modules.reflowprint.reflowprint")
Semver = require("modules.semver.semver")
Slab = require("modules.slab")
Splashes = require("modules.splashes.o-ten-one")
TLE = require("modules.tle.timeline")
Timer = require("modules.hump.timer")

class = require("modules.batteries.class")
functional = require("modules.batteries.functional")
intersect = require("modules.batteries.intersect")
mathx = require("modules.batteries.mathx")
pretty = require("modules.batteries.pretty")
sort = require("modules.batteries.sort")
stringx = require("modules.batteries.stringx")
tablex = require("modules.batteries.tablex")
timer = require("modules.batteries.timer")
vec2 = require("modules.batteries.vec2")
vec3 = require("modules.batteries.vec3")

require("modules.batteries"):export()

function assert:type_or_nil(a, t, msg, stack_level)
	if a ~= nil then
		assert:type(a, t, msg, (stack_level or 0) + 1)
	end
	return a
end

local function _extra(msg)
	if not msg then
		return ""
	end
	return "\n\n\t(note: " .. msg .. ")"
end

function assert:entity(e, msg, stack_level)
	if not e or not e.__isEntity then
		error(("assertion failed: not an entity %s"):format(_extra(msg)), 2 + (stack_level or 0))
	end
	return e
end

function assert:world(w, msg, stack_level)
	if not w or not w.__isWorld then
		error(("assertion failed: not a world %s"):format(_extra(msg)), 2 + (stack_level or 0))
	end
	return w
end

function assert:system(s, msg, stack_level)
	if not s or not s.__isSystem then
		error(("assertion failed: not a system %s"):format(_extra(msg)), 2 + (stack_level or 0))
	end
	return s
end

function assert:source(s, msg, stack_level)
	if type(s) ~= T_USR or s:type() ~= "Source" then
		error(("assertion failed: not a Source %s"):format(_extra(msg)), 2 + (stack_level or 0))
	end
	return s
end

function assert:ready(ready, msg, stack_level)
	if not ready then
		error(("assertion failed: not initialized %s"):format(_extra(msg)), 2 + (stack_level or 0))
	end
	return ready
end

if not DEV and not TEST.mode then
	assert:nop()
end

Enums = require("enums")
RoomMap = require("room_map")

Data = {
	AnimationData = require("data.animation_data"),
	AnimationSyncData = require("data.animation_sync_data"),
	Colliders = require("data.colliders"),
	Dialogues = require("data.dialogues"),
	Sounds = require("data.sounds"),
	Items = require("data.items"),
	Ref = require("data.ref"),
	RoomEntityFormat = require("data.room_entity_format"),
	RoomDocs = {
		Outside = require("data.rooms.outside"),
		Shed = require("data.rooms.shed"),
		StorageRoom = require("data.rooms.storage_room"),
		UtilityRoom = require("data.rooms.utility_room"),
		Kitchen = require("data.rooms.kitchen"),
		LivingRoom = require("data.rooms.living_room"),
		TotallyDarkRoom = require("data.rooms.living_room"),
		Office1 = require("data.rooms.office1"),
		Office2 = require("data.rooms.office2"),
	},
	RoomRegistry = require("data.room_registry"),
	Notes = require("data.notes"),
	Rooms = require("data.rooms"),
	SessionSchemas = require("data.session_schemas"),
	AtmosphericSpecs = require("data.atmospheric_specs"),
	Vignette = require("data.vignette"),
	Visibility = require("data.visibility"),
	BgAssets = require("data.bg_assets"),
}
Data.ResourcesList = require("data.resources_list")

Renderers = {
	BB = require("renderers.bounding_box"),
	Circle = require("renderers.circle"),
	Point = require("renderers.point"),
	Rect = require("renderers.rect"),
	Sprite = require("renderers.sprite"),
	Text = require("renderers.text"),
	UI = require("renderers.ui"),
	Decals = require("renderers.decals"),
}

ParticleSystems = {
	RainIntro = require("particle_systems.rain_intro"),
	RainOutside = require("particle_systems.rain_outside"),
	LighterSpark = require("particle_systems.lighter_spark"),
	Dust = require("particle_systems.dust"),
	AtmosphericSpecs = require("particle_systems.atmospheric_specs"),
}

Atlases = {
	AtlasIntro = require("atlases.atlas_intro"),
	AtlasKeys = require("atlases.atlas_keys"),
}

Ctor = {
	BumpStorage = require("ctor.bump_storage"),
	CustomList = require("ctor.custom_list"),
	ListByID = require("ctor.list_by_id"),
	SortedTable = require("ctor.sorted_table"),
}

Beehive = {
	Fail = require("modules.beehive.beehive.fail"),
	Invert = require("modules.beehive.beehive.invert"),
	Repeat = require("modules.beehive.beehive.repeat"),
	Selector = require("modules.beehive.beehive.selector"),
	Sequence = require("modules.beehive.beehive.sequence"),
}

Behaviors = {
	Enemy = require("behaviors.enemy"),
}

Animation = require("animation")
Audio = require("audio")
Sfx = require("sfx")
Cache = require("cache")
Canvas = require("canvas")
Config = require("config")
Dialogues = require("dialogues")
DevTools = require("devtools")
GameLayout = require("game_layout")
ErrorHandler = require("error_handler")
Fade = require("fade")
Generator = require("generator")
Helper = require("helper")
BloodBar = require("blood_bar")
DialogueSmear = require("dialogue_smear")
Image = require("image")
Info = require("info")
Inputs = require("inputs")
Items = require("items")
LoadingScreen = require("loading_screen")
Notes = require("notes")
BloodHighlight = require("blood_highlight")
Palette = require("palette")
Data.RoomRegistry.build()
Preloader = require("preloader")
Resources = require("resources")
Save = require("save")
Screenshot = require("screenshot")
Session = require("session")
Settings = require("settings")
Shaders = require("shaders")
UIWrapper = require("ui_wrapper")
Utils = require("utils")
WindowMode = require("window_mode")

if DEV then
	BgAssetProcessor = require("bg_asset_processor")
end

Assemblages = {
	Common = require("assemblages.common"),
	Enemy = require("assemblages.enemy"),
	Intro = require("assemblages.intro"),
	Inventory = require("assemblages.inventory"),
	ItemExamine = require("assemblages.item_examine"),
	Items = require("assemblages.items"),
	Kitchen = require("assemblages.kitchen"),
	Light = require("assemblages.light"),
	Lighter = require("assemblages.lighter"),
	Candle = require("assemblages.candle"),
	Dust = require("assemblages.dust"),
	LivingRoom = require("assemblages.living_room"),
	Menu = require("assemblages.menu"),
	Notes = require("assemblages.notes"),
	Office1 = require("assemblages.office1"),
	Office2 = require("assemblages.office2"),
	Outside = require("assemblages.outside"),
	Pause = require("assemblages.pause"),
	Player = require("assemblages.player"),
	Room = require("assemblages.room"),
	StorageRoom = require("assemblages.storage_room"),
	Shed = require("assemblages.shed"),
	UI = require("assemblages.ui"),
	UtilityRoom = require("assemblages.utility_room"),
	BillboardGlow = require("assemblages.billboard_glow"),
	HandDecal = require("assemblages.hand_decal"),
	TutorialProps = require("assemblages.tutorial_props"),
}

SceneBootstrap = require("scene_bootstrap")
ECS = require("ecs")
GameStates = require("gamestates")

if TEST.mode then
	TestHooks = require("test.hooks")
	TestRunner = require("test.runner")
end

if DEV then
	local old_give = Concord.entity.give
	function Concord.entity:give(...)
		local t = { ... }
		if not DevTools.metrics.give[t[1]] then
			DevTools.metrics.give[t[1]] = 0
		end
		DevTools.metrics.give[t[1]] = DevTools.metrics.give[t[1]] + 1

		return old_give(self, ...)
	end

	local old_remove = Concord.entity.remove
	function Concord.entity:remove(...)
		local t = { ... }
		if not DevTools.metrics.remove[t[1]] then
			DevTools.metrics.remove[t[1]] = 0
		end
		DevTools.metrics.remove[t[1]] = DevTools.metrics.remove[t[1]] + 1

		return old_remove(self, ...)
	end
end

function NOOP() end
if DEV or TEST.mode then
	function TODO(msg)
		msg = msg or "(flam)"
		print("TODO", msg)
	end
else
	TODO = NOOP
end

require("modules.strict")
