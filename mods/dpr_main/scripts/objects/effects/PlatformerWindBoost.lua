local PlatformerWindBoost, super = Class(Object)

function PlatformerWindBoost:init(x, y)
    super.init(self, x, y)
	self:remove()
end

function PlatformerWindBoost:update()
    super.update(self)
end

function PlatformerWindBoost:draw()
	super.draw(self)
end

return PlatformerWindBoost