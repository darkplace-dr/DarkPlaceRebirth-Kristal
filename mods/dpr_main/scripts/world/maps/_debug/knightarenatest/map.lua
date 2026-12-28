local KnightArenaTest, super = Class(Map)

function KnightArenaTest:onEnter()
    super.onEnter(self)

    self.platform_arena = self:getEvent(2)
    self.platform_exparty = self:getEvent(3)
    self.platform_small = self:getEvent(4)
    self.platform_large = self:getEvent(5)

    self.siner = 0
end

function KnightArenaTest:update()
    super.update(self)

    self.siner = self.siner + 1 * DTMULT

    self.platform_arena.y = 390 + math.sin(self.siner/30) * 8
    self.platform_exparty.y = 300 + math.sin(self.siner/20) * 6
    self.platform_small.y = 230 + math.sin(self.siner/15) * 4
    self.platform_large.y = 310 + math.sin(self.siner/25) * 7
end

return KnightArenaTest