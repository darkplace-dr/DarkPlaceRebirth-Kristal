---@class Game : Game
local Game, super = HookSystem.hookScript(Game)

function Game:getConfig(key, merge, deep_merge)
    -- just for Dark Place
    if key == "overworldSpells" then
        return true
    end

    return super.getConfig(self, key, merge, deep_merge)
end

function Game:addFountainXP(xp)
    xp = MathUtils.clamp(xp, 0, 1)

    self.fountain_xp = self.fountain_xp + xp

    if self.fountain_xp >= 1 then
        self.fountain_xp = self.fountain_xp - 1
        self:fountainLevelUp()
    end
end

function Game:fountainLevelUp()
    self.level_up_count = 0

    Assets.playSound("fountain_level")

    self.fountain_level = self.fountain_level + 1

    for id, party in pairs(self.party_data) do
        party.stats = party:getFountainLevelStats(self.fountain_level)
        party.health = party:getStat("health")
        party.max_stats = party:getFountainLevelStats(self.fountain_level + 1)
        party:onFountainLevelUp(self.fountain_level)
    end
end

return Game
