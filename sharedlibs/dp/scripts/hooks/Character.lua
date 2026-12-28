---@class Character : Character
local Character, super = HookSystem.hookScript(Character)

function Character:init(actor, x, y)
    super.init(self, actor, x, y)

    self.dancing = false
end

function Character:getDebugOptions(context)
    if (self.party or self.actor.id) == "noel" then
        context = Noel:getDebugOptions(context, self)
        return context
    end
    return super.getDebugOptions(self, context)
end

function Character:alert(duration, options)
    options = options or {}
    if self.actor:hasAnimatedAlertIcon() and not options["sprite"] then
        options["sprite"] = "effects/alert_yellow"
        local icon = super.alert(self, duration, options)
        icon:play(1 / 15, false)
        return icon
    else
        local icon = super.alert(self, duration, options)
		if options["animated"] then
			icon:play(options["anim_speed"] or 0, options["anim_loop"] or false, options["anim_callback"] or nil)
		end
		if options["bounce"] then
			icon.physics.speed_y = options["bounce_speed"] or -3
			icon.physics.gravity = options["bounce_grav"] or 0.7
			icon.y_start = icon.y
			HookSystem.hook(icon, "update", function(orig, self, ...)
				orig(self)
				if self.y >= self.y_start then
					self.y = self.y_start
				end
			end)
		end
        return icon
    end
end

function Character:getName()
    return self.actor:getName()
end

function Character:getFont()
    return self.actor:getFont()
end

function Character:update()
    if self:isDancing() then
        if (self:includes(Player) and self:isMoving()) or (self:includes(Follower) and Game.world.player and Game.world.player:isMoving()) then
            self:setDancing(false)
        end
    end

    super.update(self)
end

-- Dancing stuff

function Character:isDancing()
    return self.dancing
end

function Character:setDancing(bool)
    self.dancing = bool
    if self.dancing then
        self:setAnimation("dance")
    else
        self:resetSprite()
    end
end

return Character