local item, super = Class(Item, "tensiontie")

function item:init()
    super.init(self)

    -- Display name
    self.name = "TensionTie"

    -- Item type (item, key, weapon, armor)
    self.type = "armor"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/armor"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Decreases the magic value even more.\nGain 15% more tension from grazing bullets"
	-- Fusion description
	self.fusion_description = "Graze TP++"

    -- Default shop price (sell price is halved)
    self.price = 600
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
        defense = 5,
        magic = -3,

        graze_tp = 0.15,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {}

    -- Character reactions
    self.reactions = {
        noel = "I feel tense. Good...",
        ceroba = "Feels more tense than usual.",
        jamm = "Tension's rising...",
        calypso = "It be gettin' pretty tense.",
        len = "...uh, tension much?",
    }
end

return item
