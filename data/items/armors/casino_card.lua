local item, super = Class(Item, "casino_card")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Casino Card"

    -- Item type (item, key, weapon, armor)
    self.type = "armor"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/armor"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = "Gamble\nafter battle"
    -- Menu description
    self.description = "A unique casino-styled card.\nTurns every battle into a gamble."
	-- Fusion description
	self.fusion_description = "$ Gained +/-???%"

    -- Default shop price (sell price is halved)
    self.price = 100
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
        defense = 1,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "$ +/-???%"
    self.bonus_icon = "ui/menu/icon/dice"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {}

    -- Character reactions
    self.reactions = {
        hero = "Time to gamble!",
        susie = "HELL YEAH!",
        ralsei = "That's might not end well...",
        noelle = "Y-yeah! Gambling!...",
        dess = "aw dang it",
        jamm = "No stranger to this.",
        ["jamm+marcy"] = "I gamble in moderation, Marcy.",
        calypso = "I take risks in me life anyway.",
        ceroba = "Gambling is bad, children.", -- but she'll do it anyway lol
        len = "Lets go gambling!",
    }
end

function item:applyMoneyBonus(gold)
    -- return -30
    ---@type {snd:string, n:number}[]
    local options = {
        {n = gold/6,   snd = "error"},
        {n = gold/4,   snd = "awkward"},
        {n = gold/3,   snd = "boowomp"},
        {n = gold/2,   snd = "boowomp"},
        {n = gold,   snd = "bump"},
        {n = gold*.25, snd = "boost"},
        {n = gold*.75, snd = "boost"},
        {n = gold*1.25, snd = "boost"},
        {n = gold*1.75, snd = "great_shine"},
        {n = gold*2.25, snd = "great_shine"},
    }
    local choice = TableUtils.pick(options)
    Assets.playSound(choice.snd)
    return choice.n
end

return item
