local HorseApple2, super = Class(Bullet)

function HorseApple2:init(x, y, dir, speed)
    -- Last argument = sprite path
    super.init(self, x, y, "battle/bullets/horse/apple2")

    -- Move the bullet in dir radians (0 = right, pi = left, clockwise rotation)
    self.physics.direction = dir
    self.physics.speed = speed
    self.physics.gravity = 0.3
    self.scale = 1
    self.destroy_on_hit = false
    self.reserve = false
    self.speede = speed
    self.bspeed = bspeed
    self.explode = false

    
end

function HorseApple2:update()
    -- For more complicated bullet behaviours, code here gets called every update
    if self.reserve == true then
        if self.physics.speed <= 1 then
            self.physics.friction = 0
            self.physics.speed = self.physics.speed - 0.2
            if self.physics.speed <=-self.speede+self.speede/5 then
                self.scale = self:getScale()
                self:setScale(self.scale + (0.2 * DTMULT))
            end
        end
    else
        local xspd, yspd = self:getSpeedXY()
        if yspd >= 3 then
        self.scale = self:getScale()
        self:setScale(self.scale + (0.2 * DTMULT))
    end   
end
if self.scale >= 3 then
        self.wave:spawnBullet("horse/horseapple3", self.x, self.y, math.rad((-45)+(MathUtils.random(-7,7))), MathUtils.random(5,7))

        self.wave:spawnBullet("horse/horseapple6", self.x, self.y, math.rad((-45*3)+(MathUtils.random(-7,7))), MathUtils.random(5,7))
        self:remove()
    end
    super.update(self)
end

return HorseApple2