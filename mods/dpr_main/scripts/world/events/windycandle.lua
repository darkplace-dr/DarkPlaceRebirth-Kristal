local WindyCandle, super = Class(Event, "windycandle")

function WindyCandle:init(data)
    super.init(self, data)

    self:setOrigin(0.5, 1)

    self.solid = false
    local properties = data and data.properties or {}
	self.allowed_to_sound = properties["sound"] or true

	self:setSprite("world/events/churchcandle/lit")
    self.sprite:play(2/30)
end

function WindyCandle:blowOut()
	self:setSprite("world/events/churchcandle/blowout")
    self.sprite:play(2/30, false, function()
		self:setSprite("world/events/churchcandle/unlit")
		self.sprite:stop()
	end)
	if self.allowed_to_sound then
		Assets.playSound("wing")
		Assets.playSound("wing", 1, 0.5)
	end
    self.lit = true
end

return WindyCandle