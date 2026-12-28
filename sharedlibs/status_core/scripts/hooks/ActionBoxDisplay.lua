local ActionBoxDisplay, super = HookSystem.hookScript(ActionBoxDisplay)

function ActionBoxDisplay:draw()
	local i = 0
	love.graphics.setFont(Assets.getFont("smallnumbers"))
	for k, status in pairs(self.actbox.battler.statuses) do
		if not status.statcon.hidden then
			Draw.setColor(1, 1, 1, 1)
			if Kristal.getLibConfig("status_core", "match_color") then
				Draw.setColor(self.actbox.battler.chara.color)
			end
			love.graphics.draw(Assets.getTexture(status.statcon.icon), (i * 24) + 4, -24)
			
			local width = Assets.getFont("smallnumbers"):getWidth(status.turn_count)
			Draw.setColor(0, 0, 0, 1)
			love.graphics.print(status.turn_count, (i * 24) + 25 - width, -12)
			love.graphics.print(status.turn_count, (i * 24) + 25 - width, -11)
			love.graphics.print(status.turn_count, (i * 24) + 25 - width, -13)
			love.graphics.print(status.turn_count, (i * 24) + 26 - width, -11)
			love.graphics.print(status.turn_count, (i * 24) + 27 - width, -12)
			love.graphics.print(status.turn_count, (i * 24) + 27 - width, -11)
			love.graphics.print(status.turn_count, (i * 24) + 27 - width, -13)
			love.graphics.print(status.turn_count, (i * 24) + 26 - width, -13)
			Draw.setColor(1, 1, 1, 1)
			love.graphics.print(status.turn_count, (i * 24) + 26 - width, -12)
			
			if status.statcon.amplifier and status.statcon.amplifier >= 1 then
				Draw.setColor(0, 0, 0, 1)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 3, -28)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 3, -27)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 3, -29)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 4, -27)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 5, -28)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 5, -27)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 5, -29)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 4, -29)
				Draw.setColor(1, 1, 1, 1)
				love.graphics.print(status.statcon.amplifier, (i * 24) + 4, -28)
			end
		
			i = i + 1
		end
	end
	super.draw(self)
end

return ActionBoxDisplay