local SpriteAfterImage, super = Class(Sprite)

function SpriteAfterImage:init(texture, x, y, alpha, fade_speed)
    super.init(self, texture, x, y)

    self.alpha = alpha or 1
    self:fadeOutSpeedAndRemove(fade_speed or  0.04)

    self.debug_select = false
end

function SpriteAfterImage:getSortPosition()
    return 0, 0
end

return SpriteAfterImage