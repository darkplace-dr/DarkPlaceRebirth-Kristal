---@class Spell : Soul
local Spell, super = HookSystem.hookScript(Spell)

function Spell:getBattleDescription()
    -- if chara.HATRED and self:hasTag("spare_tired") then
        -- return "HATRED\nBUILDS\nIN YOU\n\n"
    -- end

    return super.getBattleDescription(self)
end

function Spell:isUsable(chara)
    if chara.HATRED and self:hasTag("spare_tired") then
        return false
    end

    return super.isUsable(self, chara)
end

return Spell
