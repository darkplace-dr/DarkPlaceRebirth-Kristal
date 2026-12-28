local Knight, super = Class(EnemyBattler)

function Knight:init()
    super.init(self)

    -- Enemy name
    self.name = "Roaring Knight"
    -- Sets the actor, which handles the enemy's sprites (see scripts/data/actors/dummy.lua)
    self:setActor("roaring_knight")
    self:setSprite("idle_overworld_sword")

    -- Enemy health
    self.max_health = 7300
    self.health = 7300
    -- Enemy attack (determines bullet damage)
    self.attack = 40
    -- Enemy defense (usually 0)
    self.defense = 0
    -- Enemy reward
    self.money = 0

    self.experience = 0

    -- Mercy given when sparing this enemy before its spareable (20% for basic enemies)
    self.spare_points = 0

    -- List of possible wave ids, randomly picked each turn
    self.waves = {
    }

    -- Dialogue randomly displayed in the enemy's speech bubble
    self.dialogue = {
    }

    -- Check text (automatically has "ENEMY NAME - " at the start)
    self.check = "AT ??? DF ???\n* Weilder of the Blackened Knife.\n* Dueling the heroes strife by strife."

    -- Text randomly displayed at the bottom of the screen each turn
    self.text = {
        "",
    }
    -- Text displayed at the bottom of the screen when the enemy has low health
    self.low_health_text = ""

    self.resistances = {
    }
end

function Knight:onAct(battler, name)
    if name == "Standard" then --X-Action
       return "* "
    end

    -- If the act is none of the above, run the base onAct function
    -- (this handles the Check act)
    return super.onAct(self, battler, name)
end

return Knight