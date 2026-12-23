local RopeLantern, super = Class(VerletRope, "ropelantern")

function RopeLantern:init(data)
    super.init(self, data)
	local properties = data and data.properties or {}
	self.windx = properties["windx"] or -1
	self.windy = properties["windy"] or -0.5
	self.lit = properties["lit"] ~= false
	self.prewind = properties["prewind"] or false
	self.windtimer = 12
	self.lantern_tex = Assets.getTexture("world/events/verlet_rope/towerlantern/" .. (self.lit and "lit" or "unlit"))
	self.lantern_glow_col = {ColorUtils.hexToRGB("#27a5ee"), ColorUtils.hexToRGB("#55e6ff")}
	self.lantern_glow_tex = Assets.getTexture("effects/circle_256_aa")
end

function RopeLantern:onLoad()
	if self.prewind and (self.windx ~= 0 or self.windy ~= 0) then
		self.rope_active = true
		for i = 0, 300 do
			self.windtimer = self.windtimer + 1
			if self.windtimer > 12 then
				self.windtimer = 0
				self:addForce(self.windx, self.windy)
			end
			self:simulateSegments()
		end
		self.prewind = false
	end
end

function RopeLantern:update()
	super.update(self)
	if self.is_culled then return end
	if self.windx ~= 0 or self.windy ~= 0 then
		self.windtimer = self.windtimer + DTMULT
		if self.windtimer > 12 then
			self.windtimer = 0
			self.rope_active = true
			self:addForce(self.windx, self.windy)
		end
	end
end

function RopeLantern:draw()
	if self.is_culled then return end
	super.draw(self)
	local angle = math.rad(-90) + MathUtils.angle(self.nodes[(self.nodecount * 4) - 9], self.nodes[(self.nodecount * 4) - 8], self.nodes[(self.nodecount * 4) - 5], self.nodes[(self.nodecount * 4) - 4])
	Draw.draw(self.lantern_tex, 0, 0, angle, 2, 2, 9, 0)
	if self.lit then
		local timespeed = math.floor((Kristal.getTime() * 1000) * 0.05) * 0.05
		local lantern_glow_canv = Draw.pushCanvas(200, 200)
		love.graphics.clear()
		Draw.setColor(self.lantern_glow_col[2], 0.5)
		Draw.draw(self.lantern_glow_tex, 50, 50, 0, 0.18 + (math.sin(timespeed * 1.1) * 0.02), 0.18 + (math.sin(timespeed * 1.1) * 0.02), 128, 128)
		Draw.setColor(self.lantern_glow_col[1], 0.4)
		Draw.draw(self.lantern_glow_tex, 50, 50, 0, 0.15 + (math.sin(timespeed * 0.95) * 0.015), 0.15 + (math.sin(timespeed * 0.95) * 0.015), 128, 128)
		Draw.popCanvas()
		love.graphics.setBlendMode("add")
		Draw.draw(lantern_glow_canv, -100, -100 + 26, 0, 2, 2)
		love.graphics.setBlendMode("alpha")
	end
	Draw.setColor(1, 1, 1, 1)
end

return RopeLantern