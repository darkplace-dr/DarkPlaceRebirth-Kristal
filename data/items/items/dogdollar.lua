local item, super = Class(Item, "dogdollar")

function item:init()
    super.init(self)

    -- Display name
    self.name = "DogDollar"
    -- Name displayed when used in battle (optional)
    self.use_name = nil

    -- Item type (item, key, weapon, armor)
    self.type = "item"
    -- Item icon (for equipment)
    self.icon = nil

    -- Battle description
    self.effect = "Not\nso\nuseful"
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A dollar with a certain dog on it.\nIts value decreases every time you level up."

    -- Default shop price (sell price is halved)
    self.price = 200
	self.residue_price = TableUtils.pick({6, 4, 8, 2, 8, 6})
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
    self.bonuses = {}
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {}

    -- Character reactions
    self.reactions = {
        len = "CASH-ing.",
    }
end

function item:getPrice()
	return Game.fountain_level and Game.fountain_level > 0 and (math.floor(200 / Game.fountain_level) <= 0 and self.residue_price or math.floor(200 / Game.fountain_level)) or 200
end

function item:getName()
	if Game.fountain_level and Game.fountain_level > 0 and math.floor(200 / Game.fountain_level) <= 0 then
		return "DogResidue"
	end
	return self.name
end

function item:getDescription()
	if Game.fountain_level and Game.fountain_level > 0 and math.floor(200 / Game.fountain_level) <= 0 then
		return "Through dedication, the worthless DogDollar\nhas become something else."
	end
	return self.description
end

function item:getBattleDescription()
	if Game.fountain_level and Game.fountain_level > 0 and math.floor(200 / Game.fountain_level) <= 0 then
		return "Dog-\nlike\neffect"
	end
	return self.effect
end

function item:onWorldUse(target)
	if Game.fountain_level and Game.fountain_level > 0 and math.floor(200 / Game.fountain_level) <= 0 then
		Game.world.timer:script(function(wait)
			Assets.stopAndPlaySound("item")
			wait(0.4)
			Assets.stopAndPlaySound("dogresidue")
		end)
		if #Game.inventory:getStorage("items") + 1 < Game.inventory:getStorage("items").max then
			Game.world:showText("* You used the Dog Residue.[wait:5]\n* The rest of the inventory fills with Dog Residue.")
		else
			Game.world:showText("* You used the Dog Residue.[wait:5]\n* An uneasy atmosphere fills the room.")
		end
		while #Game.inventory:getStorage("items") < Game.inventory:getStorage("items").max do
			local items = {
				"dogsalad",
				"dogdollar",
				"dogdollar",
				"dogdollar",
				"dogdollar",
				"dogdollar",
				"dogdollar",
			}
			Game.inventory:addItem(TableUtils.pick(items))
		end
	end
    return false
end

function item:onBattleSelect(user, target)
    -- Do not consume (valuable currency)
    return false
end

function item:onBattleUse(user, target)
	if Game.fountain_level and Game.fountain_level > 0 and math.floor(200 / Game.fountain_level) <= 0 then
		Assets.playSound("dogresidue")
		while #Game.inventory:getStorage("items") < Game.inventory:getStorage("items").max do
			local items = {
				"dogsalad",
				"dogdollar",
				"dogdollar",
				"dogdollar",
				"dogdollar",
				"dogdollar",
				"dogdollar",
			}
			Game.inventory:addItem(TableUtils.pick(items))
		end
	end
end

function item:getBattleText(user, target)
	if Game.fountain_level and Game.fountain_level > 0 and math.floor(200 / Game.fountain_level) <= 0 then
		if #Game.inventory:getStorage("items") + 1 < Game.inventory:getStorage("items").max then
			 return "* "..user.chara:getName().." used the "..self:getUseName().."!\n* The rest of the inventory fills with "..self:getUseName().."."
		else
			return "* "..user.chara:getName().." used the "..self:getUseName().."!\n* An uneasy atmosphere fills the battle."
		end
	end
    return "* "..user.chara:getName().." admired "..self:getUseName().."!"
end

return item