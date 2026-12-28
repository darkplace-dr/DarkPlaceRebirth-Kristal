local ClearBulletsFX, super = Class(Sprite)

function ClearBulletsFX:init(x, y)
    super.init(self, "bubbles/fill", x, y)

    self:setScale(60, SCREEN_WIDTH + 8)
    self:setOrigin(0, 0)

    self.timer = 0
    self.con = 0
    self.count = 15
    self.alpha = 0.4
    self.y = -4
end

function ClearBulletsFX:drawSelf()
    Draw.setColor(1, 1, 1, self.alpha)
    Draw.draw(Assets.getTexture("bubbles/fill"), self.x, self.y, 0, self.scale_x, self.scale_y)

    local old_a = self.alpha
    self.alpha = MathUtils.approach(self.alpha, 0, 0.1 * DTMULT)

    if old_a > 0.3 and self.alpha <= 0.3 then
        self.count = self.count - 1
        
        if self.count > 0 then
            if self.con == 0 or self.con == 1 then
                local fx = self.parent:addChild(ClearBulletsFX(self.x + 60, self.y))
                fx:setLayer(self:getLayer())
                fx.count = self.count
                fx.con = 1
            end
            
            if self.con == 0 or self.con == -1 then
                local fx = self.parent:addChild(ClearBulletsFX(self.x - 60, self.y))
                fx:setLayer(self:getLayer())
                fx.count = self.count
                fx.con = -1
            end
        end
    end

    if self.alpha < 0.1 then
        self:remove()
    end
end

return ClearBulletsFX