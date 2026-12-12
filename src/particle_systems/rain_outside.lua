local lg = love.graphics

local RainOutsideParticles = class({
	name = "PSRainOutside",
})

function RainOutsideParticles:new(image, buffer, w)
	assert(image:type() == "Image", image)
	assert:type(buffer, T_NUM)
	assert:type(w, T_NUM)
	local ps = lg.newParticleSystem(image, buffer)

	ps:setColors(1, 1, 1, 0.60000002384186)
	ps:setDirection(1.5707963705063)
	ps:setEmissionArea(Enums.particle_emission_shape.borderrectangle, w, 8, 0, false)
	ps:setEmissionRate(500)
	ps:setEmitterLifetime(-1)
	ps:setInsertMode(Enums.particle_insert_mode.random)
	ps:setLinearAcceleration(0, 0, 0, 0)
	ps:setLinearDamping(0, 0)
	ps:setOffset(16, 0)
	ps:setParticleLifetime(0.5, 1)
	ps:setRadialAcceleration(0, 0)
	ps:setRelativeRotation(false)
	ps:setRotation(0, 0)
	ps:setSizes(1.5, 2)
	ps:setSizeVariation(0.5)
	ps:setSpeed(708, 1012)
	ps:setSpin(0, 0)
	ps:setSpinVariation(0)
	ps:setSpread(0)
	ps:setTangentialAcceleration(0, 0)
	ps:setQuads(lg.newQuad(0, 0, 32, 32, 96, 32), lg.newQuad(32, 0, 32, 32, 96, 32), lg.newQuad(64, 0, 32, 32, 96, 32))

	self.system = ps
	self.blend_mode = Enums.blend_mode.alpha
end

function RainOutsideParticles:update(dt)
	assert:type(dt, T_NUM)
	self.system:update(dt)
end

function RainOutsideParticles:draw(x, y)
	assert:type(x, T_NUM)
	assert:type(y, T_NUM)
	lg.setBlendMode(self.blend_mode)
	lg.draw(self.system, x, y)
end

return RainOutsideParticles
