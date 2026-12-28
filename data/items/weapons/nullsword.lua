local item, super = Class(Item, "nullsword")

function item:init()
    super.init(self)

    -- Display name
    self.name = "NullSword"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/sword"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A phantasm given form in a sharp vessel.\nSometimes visible, sometimes not."
	-- Fusion description
	self.fusion_description = "Corrupted"

    -- Default shop price (sell price is halved)
    self.price = 1555
    -- Whether the item can be sold
    self.can_sell = true
    self.sell_price = 155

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
        attack = 11,
        defense = 1,
        magic = 2,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "Corrupted"
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        kris = true,
        hero = true,
        len = true,
    }

    -- Character reactions
    self.reactions = {
        hero = "This is... weird.",
        susie = "Looks sick... but kinda broken.",
        ralsei = "It's unstable... are you sure?",
        noelle = "W-where is it??",
        dess = "am i blind or am i blind",
        brenda = "Does it say something?",
        noel = "no...",
		jamm = "You know corruption spreads, right?",
        calypso = "This feels wrong...",
        ceroba = "Don't ask me to equip that.",
        mario = "I'm fucking Mario.",
        len = "(*pat pat pat*)",
    }
end

return item
