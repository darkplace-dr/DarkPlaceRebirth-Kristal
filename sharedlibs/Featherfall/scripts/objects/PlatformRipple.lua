---@class PlatformRipple : Object
local PlatformRipple, super = Class(Object)

function PlatformRipple:init(x, y, options)
    super.init(self, x, y)
    options = options or {}

    self.life = options.life or 60
    self.lifemax = self.life
    self.rad = options.radstart or 1
    self.radstart = self.rad
    self.radmax = options.radmax or 160
    self.thickness = options.thickness or 15
    self.curve = options.curve or Featherfall.ripple_curve["norm"]
    self.yratio = options.yratio or 1
    self.blend = options.blend or 0
    self.banding = options.banding or 0
    self.fading = options.fading ~= false
    self.hsp = options.hsp or 0
    self.vsp = options.vsp or 0
    self.fric = options.fric or 0.1
	self.color = options.color
    self.layer = options.layer or WORLD_LAYERS["above_events"]
    self:setOrigin(0.5, 0.5)
    self.shader = Assets.getShader("ch5_ripple")
end

function PlatformRipple:evaluateCurve(curve, progress)
	if progress < 0 then
		progress = 0
	end
	if progress > 1 then
		progress = 1
	end
	local cmax = #curve
	local cstart = 0
	local cend = cmax  - 1
	local cmid = math.floor(cend / 2)
	while (cmid ~= cstart) do
		if curve[math.min(cmid + 1, #curve)].x > progress then
			cend = cmid
		else
			cstart = cmid
		end
		cmid = math.floor((cstart + cend) / 2)
	end
	local x1 = curve[math.min(cmid + 1, cmax)].x
	local x2 = curve[math.min(cmid + 2, cmax)].x
	
	if x1 == x2 then
		return curve[math.min(cmid + 1, cmax)].value
	end
	
	local val1 = curve[math.min(cmid + 1, cmax)].value
	local val2 = curve[math.min(cmid + 2, cmax)].value
	
	local ratio = (progress - x1) / (x2 - x1)
	local val = ((val2 - val1) * ratio) + val1
	
	return val
end

function PlatformRipple:update()
    super.update(self)
    if Featherfall and Featherfall.isPlatformPaused and Featherfall:isPlatformPaused() then
        return
    end

    self.life = MathUtils.approach(self.life, 0, DTMULT)
    self.x = self.x + (self.hsp * DTMULT)
    self.y = self.y + (self.vsp * DTMULT)
    self.hsp = MathUtils.approach(self.hsp, 0, self.fric * DTMULT)
    self.vsp = MathUtils.approach(self.vsp, 0, self.fric * DTMULT)

    if self.life <= 0 then
        self:remove()
    end
end

function PlatformRipple:getProgress()
    return self:evaluateCurve(self.curve, 1 - (self.life / math.max(self.lifemax, 1)))
end

function PlatformRipple:draw()
    super.draw(self)
	local cx, cy = Game.world.camera.x - SCREEN_WIDTH/2, Game.world.camera.y - SCREEN_HEIGHT/2
	local to_remove = {}
	local ripple_canvas = Draw.pushCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
	love.graphics.clear()
	love.graphics.setShader(self.shader)
	local xx = self.x - cx
	local yy = self.y - cy
	self.rad = MathUtils.lerp(self.radstart, self.radmax, self:getProgress())
	local thickness = MathUtils.lerp(self.thickness, 0, self:getProgress())
	if self.rad > 0 then
		love.graphics.setShader(self.shader)
		self.shader:send("rippleCenter", {xx, yy})
		self.shader:send("rippleBanding", self.banding)
		self.shader:send("rippleFading", self.fading)
		self.shader:send("rippleRad", {self.rad, self.radmax, thickness, self.yratio})
		Draw.setColor(self.color)
		love.graphics.rectangle("fill", xx - self.rad, yy - self.rad, self.rad*2, self.rad*2)
	end
	love.graphics.setShader()
	Draw.popCanvas()
	
	love.graphics.push()
	love.graphics.origin()
	Draw.setColor(1,1,1,1)
    local old_blend, old_alpha = love.graphics.getBlendMode()

    if self.blend == 1 then
        love.graphics.setBlendMode("add", "alphamultiply")
    end
	Draw.draw(ripple_canvas, 0, 0)
    love.graphics.setBlendMode(old_blend, old_alpha)
	love.graphics.pop()
end

return PlatformRipple
