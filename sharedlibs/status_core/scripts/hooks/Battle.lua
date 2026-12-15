local Battle, super = HookSystem.hookScript(Battle)

function Battle:init()
	super.init(self)
	if Kristal.getLibConfig("status_core", "status_menu") then
		local sv = StatusView()
		sv:setLayer(BATTLE_LAYERS["top"])
		self:addChild(sv)
	end
end

function Battle:nextTurn()
	super.nextTurn(self)
		
	for _, battler in ipairs(Game.battle.party) do
		for id, status in pairs(battler.statuses) do
			status.statcon:nextTurn(battler)
		end
	end
	
	for _, battler in ipairs(Game.battle.enemies) do
		for id, status in pairs(battler.statuses) do
			status.statcon:nextTurn(battler)
		end
	end
end

function Battle:onStateChange(old, new)
	super.onStateChange(self, old, new)
	
	if new == "ACTIONSDONE" then
		for _, battler in ipairs(Game.battle.party) do
			for id, status in pairs(battler.statuses) do
				status.statcon:onActionsEnd(battler)
			end
		end
		for _, battler in ipairs(Game.battle.enemies) do
			for id, status in pairs(battler.statuses) do
				status.statcon:onActionsEnd(battler)
			end
		end
	elseif new == "DEFENDINGBEGIN" then
		for _, battler in ipairs(Game.battle.party) do
			for id, status in pairs(battler.statuses) do
				status.statcon:onDefenseStart(battler)
			end
		end
		for _, battler in ipairs(Game.battle.enemies) do
			for id, status in pairs(battler.statuses) do
				status.statcon:onDefenseStart(battler)
			end
		end
	end
end

return Battle