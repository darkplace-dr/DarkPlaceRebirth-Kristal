local PartyBattler, super = HookSystem.hookScript(PartyBattler)

function PartyBattler:init(chara, x, y)
	super.init(self, chara, x, y)
	
	self.statuses = {}	-- status_id: {statcon: status, turn_count: number of turns}
end

function PartyBattler:inflictStatus(status, turns, ...)
	if self.statuses[status] then
		self.statuses[status].turn_count = math.max(
			self.statuses[status].turn_count,
			(
				turns or self.statuses[status].statcon.default_turns
			)
		)
		self.statuses[status].statcon:onMerge(self, {...})
	elseif ((Kristal.getLibConfig("status_core", "max_effects") and Kristal.getLibConfig("status_core", "max_effects") > dictSize(self.statuses)) or (not Kristal.getLibConfig("status_core", "max_effects"))) then
		local effect = StatusCORELib:createStatus(status, ...)
		self.statuses[status] = {statcon = effect, turn_count = (turns or effect.default_turns)}
		self.statuses[status].statcon:onStatus(self)
	end
end

function PartyBattler:cureStatus(status, reason)
	if self.statuses[status] then
		self.statuses[status].statcon:onCure(self, reason)
		self.statuses[status] = nil
	end
end

function PartyBattler:hasStatus(status)
	return (self.statuses[status] ~= nil)
end

function PartyBattler:update()
	super.update(self)
	for id, status in pairs(self.statuses) do
		status.statcon:onUpdate(self)
	end
end

function PartyBattler:hurt(amount, exact, color, options)
	for id, status in pairs(self.statuses) do
		amount = status.statcon:onHurt(self, amount) or amount
	end
	if amount > 0 then
		super.hurt(self, amount, exact, color, options)
	end
	for _,battler in ipairs(Game.battle.party) do
		if battler ~= self then
			for id, status in pairs(battler.statuses) do
				status.statcon:onOtherHurt(battler, self, amount)
			end
		end
	end
end

return PartyBattler