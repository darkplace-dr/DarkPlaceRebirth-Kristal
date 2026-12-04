local item, super = Class(Item, "chosen_ax")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Chosen Ax"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/axe"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Axe of the novice hero.\nEquippable by both sword and axe wielders."
	-- Fusion description
	self.fusion_description = "Sword/Axe"

    -- Default shop price (sell price is halved)
    self.price = nil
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
        attack = 1,
        magic = 2,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        kris = true,
        hero = true,
        susie = true,
        len = true,
    }

    -- Character reactions
    self.reactions = {
        hero = "That's pretty cool, actually.",
        susie = "Now we're talking!",
        ralsei = "Ummm... it's a bit big.",
        noelle = "It's... pretty heroic...",
	    dess = "Too too heavy",
        brenda = "I can't carry THAT.",
	    jamm = "I mean, I'm not THAT strong...",
        calypso = "...Not fer me.",
        noel = "Now, I'm gonna pull a [Red Buster]!",
        ceroba = "Definitely not my type of weapon.",
        len = "Good for starters like me.",
    }

    self.len_axe_progress_flag = "len_axe_handling"
end

function item:getReaction(user_id, reactor_id, miniparty)
    if reactor_id == "len" then
        local len_axe_progress = Game:getFlag(self.len_axe_progress_flag, 0)
        if len_axe_progress > 50 then
            return "The chosen one."
        elseif len_axe_progress > 20 then
            return "Getting the hang of it.."
        elseif len_axe_progress > 1 then
            return "Will be hard to get used to..."
        end
    end
    return super.getReaction(self, user_id, reactor_id, miniparty)
end

function item:onAttackHit(battler, enemy, damage)
    if battler.chara.id == "len" then
        local len_axe_progress = Game:getFlag(self.len_axe_progress_flag, 0)
        local backslash = 5 / (1 + len_axe_progress / 20)
        if backslash > 0 then
            battler:hurt(backslash, true)
        end
        Game:addFlag(len_axe_progress, 1)
    end
end

return item