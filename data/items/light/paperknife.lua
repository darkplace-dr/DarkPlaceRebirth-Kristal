local item, super = Class(LightEquipItem, "light/paperknife")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Paper knife"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Whether this item is for the light world
    self.light = true

    -- Item description text (unused by light items outside of debug menu)
    self.description = "A knife drawn on paper. Might give you a papercut!"

    -- Light world check text
    self.check = "1 AT\n* A knife drawn on paper. Might give you a papercut!"

    -- Where this item can be used (world, battle, all, or none)
    self.usable_in = "all"
    -- Item this item will get turned into when consumed
    self.result_item = nil

    -- Equip bonuses (for weapons and armor)
    self.bonuses = {
        attack = 1,
        defense = 0
    }

    -- Default dark item conversion for this item
    self.dark_item = "charaknife"
end

function item:onCheck()
    Game.world:showText("* \"Paper knife\" - " .. self:getCheck())
end

return item
