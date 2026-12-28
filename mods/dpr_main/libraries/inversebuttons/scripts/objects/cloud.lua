---@class cloud : Sprite
---@overload fun(...) : cloud
local Cloud, super = Class(Sprite)

function Cloud:init(x, y)
    super.init(self, "world/clouds/clouds", x, y)
    self:stop()
    self:setFrame(1 + MathUtils.randomInt(2+1))

    self:setScale(2)
    self:setOrigin(0.5)
    self:setLayer(WORLD_LAYERS["below_ui"])

    self.timer = 0
    self.siner = MathUtils.random(100)
end

function Cloud:update()
    self.siner = self.siner + DT

    self.alpha = 0.4 + math.sin(self.siner/3) / 6
    self.x = self.x + math.sin(self.siner/4) / 8
    self.y = self.y + math.sin(self.siner/5) / 10
    
    super.update(self)
end

return Cloud