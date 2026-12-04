local item, super = Class(Item, "powerbitter")

function item:init()
    super.init(self)

    -- Display name
    self.name = "PowerBitter"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/axe"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A plastic scythe flickering green and yellow.\nRecovers 15% max HP after attacking an enemy."
	-- Fusion description
	self.fusion_description = "Attack Heal+"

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
        attack = -1,
        magic = 5,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "AttackHeal"
    self.bonus_icon = "ui/menu/icon/sword"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        susie = true,
        hero = true,
        len = true,
    }

    -- Character reactions
    self.reactions = {
        susie = "There goes my lightsaber! *nom*",
        ceroba = "I'm... Not a farmer. AND it's plastic.",
        dess = "i hate stardew valley",
        noel = "Insufficent.",
        hero = "This thing is BUSTED!",
        jamm = "I don't have a green thumb.",
        calypso = "Ye want me to farm for you?",
        len = "Good combo.",
    }
end

function item:onAttackHit(battler, enemy, damage)
    local heal_amount = math.ceil(battler.chara:getStat("health") * 0.15)

    battler:heal(heal_amount)
end

return item
