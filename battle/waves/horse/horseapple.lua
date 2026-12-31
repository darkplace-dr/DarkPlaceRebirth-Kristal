local Aiming, super = Class(Wave)
function Aiming:onStart()
    self.time = 10
    self.count = 0
    -- Every 0.5 seconds...
    self.timer:every(1/1, function()
        -- Get all enemies that selected this wave as their attack
        local attackers = self:getAttackers()

        -- Loop through all attackers
        for _, attacker in ipairs(attackers) do

            -- Get the attacker's center position
            local arena = Game.battle.arena


            local x, y = arena.x, arena.y

            -- Get the angle between the bullet position and the soul's position
            local angle = Utils.angle(x, SCREEN_HEIGHT, Game.battle.soul.x, Game.battle.soul.y)
            self.count = (self.count + 1)%3
            -- Spawn smallbullet angled towards the player with speed 8 (see scripts/battle/bullets/smallbullet.lua)
            self:spawnBullet("horse/horseapple1", arena.x+((self.count-1)*60), SCREEN_HEIGHT, angle, (MathUtils.dist(arena.x,SCREEN_HEIGHT,Game.battle.soul.x,Game.battle.soul.y)/47) + 8)
            
        end
    end)
end

function Aiming:update()
    -- Code here gets called every frame

    super.update(self)
end

return Aiming