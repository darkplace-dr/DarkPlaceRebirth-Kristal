local HealthBar, super = HookSystem.hookScript(HealthBar)

function HealthBar:update()
    self.animation_timer = self.animation_timer + DTMULT
    self.auto_hide_timer = self.auto_hide_timer + DTMULT
    if Game.world.menu or Game.world:inBattle() or (Game.world.player ~= nil and Game.world.player.state == "CLIMB")
	or (Featherfall and Featherfall.isPlatformModeActive and Featherfall:isPlatformModeActive()) then
        -- If we're in an overworld battle, or the menu is open, we don't want the health bar to disappear
        self.auto_hide_timer = 0
    end

    if self.auto_hide_timer > 60 then -- After two seconds outside of a battle, we hide the health bar
        self:transitionOut()
    end

    local max_time = self.animate_out and 3 or 8

	if Game.world and not Game.world.menu then
		self.animation_extra_y = -20
	elseif #Game.party == 4 then
		self.animation_extra_y = 14
	else
		self.animation_extra_y = 0
	end
    if self.animation_timer > max_time + 1 then
        self.animation_done = true
        self.animation_timer = max_time + 1
        if self.animate_out then
            Game.world.healthbar = nil
            self:remove()
            return
        end
    end

    if not self.animate_out then
        if self.animation_y < 0 then
            if self.animation_y > -40 then
                self.animation_y = self.animation_y + math.ceil(-self.animation_y / 2.5) * DTMULT
            else
                self.animation_y = self.animation_y + 30 * DTMULT
            end
        else
            self.animation_y = 0
        end
    else
        if self.animation_y > -63 - self.animation_extra_y then
            if self.animation_y > 0 then
                self.animation_y = self.animation_y - math.floor(self.animation_y / 2.5) * DTMULT
            else
                self.animation_y = self.animation_y - 30 * DTMULT
            end
        else
            self.animation_y = -63 - self.animation_extra_y
        end
    end

    self.y = 480 - (self.animation_y + 63 + self.animation_extra_y)

    super.super.update(self)
end

return HealthBar