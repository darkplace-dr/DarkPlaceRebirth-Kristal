local EnemyBattler, super = HookSystem.hookScript(EnemyBattler)

function EnemyBattler:init(chara, x, y)
	super.init(self, chara, x, y)
	
	self.statuses = {}	-- status_id: {statcon: status, turn_count: number of turns}
end

function EnemyBattler:inflictStatus(status, turns, ...)
	if self.statuses[status] then
		self.statuses[status].turn_count = math.max(
			self.statuses[status].turn_count,
			(
				turns or self.statuses[status].statcon.default_turns
			)
		)
		self.statuses[status].statcon:onMerge(self, {...})
	elseif ((Kristal.getLibConfig("status_core", "max_effects") and Kristal.getLibConfig("status_core", "max_effects") > dictSize(self.statuses)) or (not Kristal.getLibConfig("status_core", "max_effects"))) then
		local effect = StatusCORELib:createEnemyStatus(status, ...)
		self.statuses[status] = {statcon = effect, turn_count = (turns or effect.default_turns)}
		self.statuses[status].statcon:onStatus(self)
	end
end

function EnemyBattler:cureStatus(status, reason)
	if self.statuses[status] then
		self.statuses[status].statcon:onCure(self, reason)
		self.statuses[status] = nil
	end
end

function EnemyBattler:hasStatus(status)
	return (self.statuses[status] ~= nil)
end

function EnemyBattler:update()
	super.update(self)
	for id, status in pairs(self.statuses) do
		status.statcon:onUpdate(self)
	end
end

function EnemyBattler:hurt(amount, party, on_defeat, color, show_status, attacked)
	local changed = false
	for id, status in pairs(self.statuses) do
		local old_amount = amount
		amount = status.statcon:onHurt(self, amount) or amount
		if amount ~= old_amount then
			changed = true
		end
	end
	if (amount > 0) or not changed then
		super.hurt(self, amount, party, on_defeat, color, show_status, attacked)
	end
	for _,battler in ipairs(Game.battle.enemies) do
		if battler ~= self then
			for id, status in pairs(battler.statuses) do
				status.statcon:onOtherHurt(battler, self, amount, party)
			end
		end
	end
end

function EnemyBattler:draw()
	local i = 0
	love.graphics.setFont(Assets.getFont("smallnumbers"))
	for k, status in pairs(self.statuses) do
		if not status.statcon.hidden then
			Draw.setColor(1, 1, 1, 1)
			love.graphics.draw(Assets.getTexture(status.statcon.icon), (self.width/2) + 4 + 10, (self.height/2) - 24 + (i * 24), 0, 0.5, 0.5)
			
			local width = Assets.getFont("smallnumbers"):getWidth(status.turn_count)
			Draw.setColor(0, 0, 0, 1)
			love.graphics.print(status.turn_count, (self.width/2) + 19 - width + 10, (self.height/2) - 16 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 19 - width + 10, (self.height/2) - 15 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 19 - width + 10, (self.height/2) - 17 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 20 - width + 10, (self.height/2) - 15 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 21 - width + 10, (self.height/2) - 16 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 21 - width + 10, (self.height/2) - 15 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 21 - width + 10, (self.height/2) - 17 + (i * 24), 0, 0.5, 0.5)
			love.graphics.print(status.turn_count, (self.width/2) + 20 - width + 10, (self.height/2) - 17 + (i * 24), 0, 0.5, 0.5)
			Draw.setColor(1, 1, 1, 1)
			love.graphics.print(status.turn_count, (self.width/2) + 20 - width + 10, (self.height/2) - 16 + (i * 24), 0, 0.5, 0.5)
			
			if status.statcon.amplifier and status.statcon.amplifier >= 1 then
				Draw.setColor(0, 0, 0, 1)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 1 + 10, (self.height/2) - 28 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 1 + 10, (self.height/2) - 27 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 1 + 10, (self.height/2) - 29 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 2 + 10, (self.height/2) - 27 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 3 + 10, (self.height/2) - 28 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 3 + 10, (self.height/2) - 27 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 3 + 10, (self.height/2) - 29 + (i * 24), 0, 0.5, 0.5)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 2 + 10, (self.height/2) - 29 + (i * 24), 0, 0.5, 0.5)
				Draw.setColor(1, 1, 1, 1)
				love.graphics.print(status.statcon.amplifier, (self.width/2) + 2 + 10, (self.height/2) - 28 + (i * 24), 0, 0.5, 0.5)
			end
		
			i = i + 1
		end
	end
	super.draw(self)
end

return EnemyBattler