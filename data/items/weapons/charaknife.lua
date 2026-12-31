local item, super = Class(Item, "charaknife")

function item:init()
    super.init(self)

    -- Display name
    self.name = "CharaKnife"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/knife"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Chara's sick-ass knife.\nUse it to stab people."

    -- Default shop price (sell price is halved)
    self.price = 0
    -- Whether the item can be sold
    self.can_sell = false

    -- Consumable target mode (ally, party, enemy, enemies, or none)
    self.target = "none"
    -- Where this item can be used (world, battle, all, or none)
    self.usable_in = "all"
    -- Item this item will get turned into when consumed
    self.result_item = nil
    -- Will this item be instantly consumed in battles?
    self.instant = false

    -- Equip bonuses (for weapons and armor)
    self.bonuses = {
        attack = 10,
    }
    -- Bonus name and icon (displayed in equip menu)
        self.bonus_name = "Cool knife"
        self.bonus_icon = "ui/menu/icon/up"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        kris = true,
        hero = true,
        calypso = true,
        len = true,
        ceroba = true,
    }

    -- Character reactions
    self.reactions = {
        susie = "...I don't use knifes.",
        ralsei = "I use scarves!",
        jamm = "...Not a slingshot.",
        calypso = "Sure matey.",
        ceroba = "I mean it's a bit short...",
        len = "Woahhh chara knife.",
        dess = "god no i'm too evil for that.",

    }
end


function item:convertToLightEquip(chara)
    return "light/paperknife"
end

function item:convertToLight(inventory)
    return "light/paperknife"
end

function item:getAttackSprite(battler, enemy, points)
    return "effects/attack/chara"
end

return item
