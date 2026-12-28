local spell, super = Class(Spell, "persist_aid")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "Persist Aid"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    -- Battle description
    self.effect = "Heal\n65 HP"
    -- Menu description
    self.description = "The user takes a deep breath, and uses first aid.\nHeals 65 HP. Unaffected by stats."

    -- TP cost
    self.cost = 10

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"

    -- Tags that apply to this spell
    self.tags = {"heal"}
end

function spell:getCastMessage(user, target)
    return "* "..user.chara:getName().." used "..self:getCastName().."!"
end


function spell:onCast(user, target)
    target:heal(65)
end

return spell