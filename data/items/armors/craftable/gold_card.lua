local item, super = Class(Item, "gold_card")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Gold Card"

    -- Item type (item, key, weapon, armor)
    self.type = "armor"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/armor"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A golden charm that increases\ndropped money by 25%"
	-- Fusion description
	self.fusion_description = "$ Gained +25%"

    -- Default shop price (sell price is halved)
    self.price = 1000
    -- Whether the item can be sold
    self.can_sell = true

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
        defense = 4,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "$ +25%"
    self.bonus_icon = "ui/menu/icon/up"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {}

    -- Character reactions
    self.reactions = {
        susie = "I'M RICH!!",
        ralsei = "So shiny, haha!",
        noelle = "I think I had a few jewels like that?", -- maybe I'm overestimating the Holidays' riches but I mean if she get tired of eating CAVIAR... -- she also has hundreds of dollars at the festival, I think you predicted this well
        dess = "man i love debt",
        jamm = "I GUESS I could take another.",
        calypso = {
            calypso = "This be digital currency?",
            jamm = "Well, not exactly..."
        },
        noel = "I love gold. Wish I could see it for real.",
        ceroba = "Is that... Real gold?",
        len = "Riches! Riches! money and Riches!",
    }
end

function item:applyMoneyBonus(gold)
    return gold * 1.25
end

return item
