local HorseApple4, super = Class(Bullet)

function HorseApple4:init(x, y, dir, speed)
    -- Last argument = sprite path
    super.init(self, x, y, "battle/bullets/horse/apple4")

    -- Move the bullet in dir radians (0 = right, pi = left, clockwise rotation)
    self.physics.direction = dir
    self.physics.speed = speed
    self.physics.friction = 1.5 / 15
    self.scale = 1
    self.physics.gravity = 0.3
    self.destroy_on_hit = false
    self.reserve = false
    self.speede = speed
    self.bspeed = bspeed
    self.explode = false

    
end

function HorseApple4:update()
    -- For more complicated bullet behaviours, code here gets called every update
if self.y >= SCREEN_HEIGHT then
        self:remove()
    end
    super.update(self)
end

return HorseApple4