local item, super = Class(HealItem, "dogsalad")

function item:init()
    super.init(self)

    -- Display name
    self.name = "DogSalad"
    -- Name displayed when used in battle (optional)
    self.use_name = nil

    -- Item type (item, key, weapon, armor)
    self.type = "item"
    -- Item icon (for equipment)
    self.icon = nil

    -- Battle description
    self.effect = "Heals\n???\nHP"
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Recovers HP. (Hit Poodles)"

    -- Default shop price (sell price is halved)
    self.price = 16
    -- Whether the item can be sold
    self.can_sell = true

    -- Consumable target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"
    -- Where this item can be used (world, battle, all, or none)
    self.usable_in = "all"
    -- Item this item will get turned into when consumed
    self.result_item = nil
    -- Will this item be instantly consumed in battles?
    self.instant = false

    -- Equip bonuses (for weapons and armor)
    self.bonuses = {}
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {}

    -- Character reactions
    self.reactions = {
        len = "CASH-ing.",
        jamm = "...Okay.",
        calypso = "...This be strange."
    }
end

function item:worldUseSound(target)
    Assets.stopAndPlaySound("dogsalad")
end

function item:onWorldUse(target)
    local dogsad = MathUtils.round(MathUtils.random(0, 3))
    
    local amount = 1

    if dogsad == 0 then
        amount = 30
    end
    if dogsad == 1 then
        amount = 10
    end
    if dogsad == 2 then
        amount = 2
    end
    if dogsad == 3 then
        amount = math.huge
    end
    
    local best_amount
    for _, member in ipairs(Game.party) do
        local equip_amount = 0
        for _, equip in ipairs(member:getEquipment()) do
            if equip.getHealBonus then
                equip_amount = equip_amount + equip:getHealBonus()
            end
        end
        if not best_amount or equip_amount > best_amount then
            best_amount = equip_amount
        end
    end
    amount = amount + best_amount

    if self.target == "ally" then
        self:worldUseSound(target)
        Game.world:heal(target, amount, self)
        return true
    elseif self.target == "party" then
        self:worldUseSound(target)
        for _, party_member in ipairs(target) do
            Game.world:heal(party_member, amount, text, self)
        end
        return true
    else
        return false
    end
end

function item:getBattleText(user, target)
    local message
    local dogsad = Game:getFlag("lastDogSaladValue", MathUtils.round(MathUtils.random(0, 3)))
	Game:setFlag("lastDogSaladValue", dogsad)
	
    if dogsad == 0 then
        message = "* Oh.[wait:10] Tastes yappy..."
    end
    if dogsad == 1 then
        message = "* Oh.[wait:10] Fried tennis ball..."
    end
    if dogsad == 2 then
        message = "* Oh.[wait:10] There are bones..."
    end
    if dogsad == 3 then
        message = "* It's literally garbage???"
    end
    
    return "* " .. user.chara:getName() .. " used the " .. self:getUseName() .. "![wait:10]\n" .. message
end

function item:onBattleUse(user, target)
    local dogsad = Game:getFlag("lastDogSaladValue", MathUtils.round(MathUtils.random(0, 3)))
	Game:setFlag("lastDogSaladValue", dogsad)

    local amount = 1

    if dogsad == 0 then
        amount = 30
    end
    if dogsad == 1 then
        amount = 10
    end
    if dogsad == 2 then
        amount = 2
    end
    if dogsad == 3 then
        amount = math.huge
    end
    
    for _, equip in ipairs(user.chara:getEquipment()) do
        if equip.getHealBonus then
            amount = amount + equip:getHealBonus()
        end
    end

    Assets.stopAndPlaySound("dogsalad")
    target:heal(amount, false)
	Game:setFlag("lastDogSaladValue", MathUtils.round(MathUtils.random(0, 3)))
end

return item
