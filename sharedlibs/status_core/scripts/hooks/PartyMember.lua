local PartyMember, super = HookSystem.hookScript(PartyMember)

function PartyMember:getStat(name, default, light)
	local value = super.getStat(self, name, default, light)
    if Game.battle then
        local battler = Game.battle:getPartyBattler(self.id)
		if battler then
			for id, status in pairs(battler.statuses) do
				---@cast status {statcon:StatusCondition}
				value = status.statcon:applyStatModifier(name, value)
			end
		end
    end
    return value
end

return PartyMember