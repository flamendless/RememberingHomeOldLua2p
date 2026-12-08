local Shaders = {}

Shaders.paths = {
	billboard_glow = "shaders/billboard_glow.glsl",
	blur = "shaders/blur.glsl",
	cell_grid = "shaders/cell_grid.glsl",
	dissolve = "shaders/dissolve.glsl",
	dither_gradient = "shaders/dither_gradient.glsl",
	motion_blur = "shaders/motion_blur.glsl",
	film_grain = "shaders/film_grain.glsl",
	fog = "shaders/fog.glsl",
	glitch = "shaders/glitch.glsl",
	vignette_ex = "shaders/vignette_ex.glsl",
	hand = "shaders/hand.glsl",
	blood_bar = "shaders/blood_bar.glsl",
	dialogue_smear = "shaders/dialogue_smear.glsl",
	interactive_blood = "shaders/interactive_blood.glsl",

	ngrading = true,
	ngrading_old = "shaders/ngrading_old.glsl",
	ngrading_volume = "shaders/ngrading_volume.glsl",
	ngrading_volume_multi = "shaders/ngrading_volume_multi.glsl",
	ngrading_effect = [[
	vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc)
	{
		return ngrading(tex, tc) * color;
	}
	]],

	df_lighting = "shaders/lighting_pass_basic.glsl",
}

function Shaders.init()
	local is_mobile = false
	Log.debug("Validating shaders... GL ES:", is_mobile)
	for k, path in pairs(Shaders.paths) do
		if type(path) == "string" and not stringx.starts_with(k, "ngrading_") then
			Log.debug("checking:", path)
			local status, message = love.graphics.validateShader(is_mobile, path)
			assert(status, path .. "- error with validateShader: " .. (message or ""))
			local shader = love.graphics.newShader(path)
			assert(shader, path .. "- error with newShader: " .. (message or ""))
		end
	end
end

function Shaders.load_shaders()
	local base = "shaders."
	for k in pairs(Shaders.paths) do
		local path = base .. k
		local exists = love.filesystem.getInfo("shaders/" .. k .. ".lua")
		if exists then
			local shader = require(path)
			Shaders[shader.__type] = shader
		end
	end
end

return Shaders
