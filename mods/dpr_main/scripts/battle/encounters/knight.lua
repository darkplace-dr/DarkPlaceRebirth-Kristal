local Knight, super = Class(Encounter)

function Knight:init()
    super.init(self)

    self.text = "* The Roaring Knight appeared."

    self.background = false

    self.music = "knightboss_a"

    self:addEnemy("knight", 480, 180)
end

function Knight:getPartyPosition(index)
    local x, y = 0, 0
    if index == 1 then
        x, y = 190 - 30, 170 - 80
    elseif index == 2 then
        x, y = 160 - 30, 210 - 80
    elseif index == 3 then
        x, y = 200 - 30, 250 - 80
    end

    local battler = Game.battle.party[index]
    local ox, oy = battler.chara:getBattleOffset()
    x = x + (battler.actor:getWidth() / 2 + ox) * 2
    y = y + (battler.actor:getHeight() + oy) * 2
    return x, y
end

function Knight:update()
    super.update(self)

    for i, v in ipairs(Game.battle.party) do
        v.sprite.y = math.sin((Game.world.map.siner - (2.5 * DTMULT))/30) * 4
    end
end

return Knight