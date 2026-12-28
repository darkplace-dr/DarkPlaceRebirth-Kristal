local badge, super = Class(Badge, "tension_health")

function badge:init()
    super.init(self)

    -- Display name
    self.name = "TP-Health"

    self.type = "badge"

    -- Menu description
    self.description = "Converts tension into HP."
    self.shop = "Turns tension\ninto HP"
    -- The cost of putting it on
    self.badge_points = 4

    -- Default shop price (sell price is halved)
    self.price = 830
end

function badge:update(equipped)
    if equipped and Game.tension >= 1 and not (Game.battle) then
        Game.tension = Game.tension - 1
        local party = TableUtils.pick(Game.party)
        party:setHealth(math.min(party:getHealth() + 1, party:getStat("health")))
    end
    if equipped and Game.battle and Game.tension >= 1 then
        local state = Game.battle.state
        if state == "DEFENDING" or state == "DEFENDINGBEGIN" or state == "ENEMYDIALOGUE" or state == "DEFENDINGEND" then
            Game.tension = Game.tension - 1
            local battler = TableUtils.pick(Game.battle.party)
            local last_health = battler.chara:getHealth()
            battler.chara:setHealth(math.min(battler.chara:getHealth() + 1, battler.chara:getStat("health")))
            if last_health <= 0 and battler.chara:getHealth() > 0 then
                battler:checkHealth(false)
                battler:statusMessage("msg", "up", COLORS.lime, nil, 1)
            end
        end
    end
end

return badge
