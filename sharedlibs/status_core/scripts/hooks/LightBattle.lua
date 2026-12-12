if not Mod.libs["magical-glass"] then
    return {}
end

local LightBattle, super = HookSystem.hookScript(LightBattle)

function LightBattle:init(...)
	super.init(self, ...)
	if Kristal.getLibConfig("status_core", "status_menu") then
		local sv = StatusView()
		sv:setLayer(BATTLE_LAYERS["top"])
		self:addChild(sv)
	end
end

function LightBattle:nextTurn()
	super.nextTurn(self)
	
	for _, battler in ipairs(Game.battle.party) do
		for id, status in pairs(battler.statuses) do
			status.turn_count = status.turn_count - 1
			
			if status.turn_count == 0 then
				battler.statuses[id].statcon:onCure(battler)
				battler.statuses[id] = nil
			else
				battler.statuses[id].statcon:onTurnStart(battler)
			end
		end
	end
end

function LightBattle:onStateChange(old, new)
	super.onStateChange(self, old, new)
	
	if new == "ACTIONSDONE" then
		for _, battler in ipairs(Game.battle.party) do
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
	end
end

function LightBattle:draw()
	orig(self)
	
	for i, battler in ipairs(self.party) do
		Draw.setColor(1, 1, 1, (1 - self.fader.alpha))
		local head_icon = Assets.getTexture(battler.chara.head_icons .. "/head")
		love.graphics.draw(head_icon, 600, (i * 28) - 20)
		
		x = 566
		love.graphics.setFont(Assets.getFont("smallnumbers"))
		for k, status in pairs(battler.statuses) do
			if not status.statcon.hidden then
				Draw.setColor(1, 1, 1, (1 - self.fader.alpha))
				if Kristal.getLibConfig("status_core", "match_color") then
					Draw.setColor(battler.chara.color)
				end
				love.graphics.draw(Assets.getTexture(status.statcon.icon), x + 4, (i * 28) - 16)
				
				local width = Assets.getFont("smallnumbers"):getWidth(status.turn_count)
				Draw.setColor(0, 0, 0, (1 - self.fader.alpha))
				love.graphics.print(status.turn_count, x + 25 - width, (i * 28) - 4)
				love.graphics.print(status.turn_count, x + 25 - width, (i * 28) - 3)
				love.graphics.print(status.turn_count, x + 25 - width, (i * 28) - 5)
				love.graphics.print(status.turn_count, x + 26 - width, (i * 28) - 3)
				love.graphics.print(status.turn_count, x + 27 - width, (i * 28) - 4)
				love.graphics.print(status.turn_count, x + 27 - width, (i * 28) - 3)
				love.graphics.print(status.turn_count, x + 27 - width, (i * 28) - 5)
				love.graphics.print(status.turn_count, x + 26 - width, (i * 28) - 5)
				Draw.setColor(1, 1, 1, (1 - self.fader.alpha))
				love.graphics.print(status.turn_count, x + 26 - width, (i * 28) - 4)
				
				if status.statcon.amplifier and status.statcon.amplifier >= 1 then
					Draw.setColor(0, 0, 0, 1)
					love.graphics.print(status.statcon.amplifier, x + 3, (i * 28) - 20)
					love.graphics.print(status.statcon.amplifier, x + 3, (i * 28) - 19)
					love.graphics.print(status.statcon.amplifier, x + 3, (i * 28) - 21)
					love.graphics.print(status.statcon.amplifier, x + 4, (i * 28) - 19)
					love.graphics.print(status.statcon.amplifier, x + 5, (i * 28) - 20)
					love.graphics.print(status.statcon.amplifier, x + 5, (i * 28) - 19)
					love.graphics.print(status.statcon.amplifier, x + 5, (i * 28) - 21)
					love.graphics.print(status.statcon.amplifier, x + 4, (i * 28) - 21)
					Draw.setColor(1, 1, 1, 1)
					love.graphics.print(status.statcon.amplifier, x + 4, (i * 28) - 20)
				end
				
				x = x - 24
			end
		end
	end
end

return LightBattle