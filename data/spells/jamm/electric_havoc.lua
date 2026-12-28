local spell, super = Class(Spell, "electric_havoc")

function spell:init()
	super.init(self)

	-- Display name
	self.name = "Elec. Havoc"
	-- Name displayed when cast (optional)
    self.cast_name = "ELECTRIC HAVOC"

	-- Battle description
	self.effect = "Electric\nStorm"
	-- Menu description
	self.description = "Bolts an enemy 3 times. Extremely powerful."
	-- Check description
	self.check = "Bolts an enemy\n3 times.\n* Extremely powerful."

	-- Resource costs
	self.cost = 100
	self.mana_cost = 100

	-- Target mode (ally, party, enemy, enemies, or none)
	self.target = "enemy"

	-- Tags that apply to this spell
	self.tags = { "damage" }
end

function spell:getCastMessage(user, target)
	return "* " .. user.chara:getName() .. " used " .. self:getCastName() .. "!"
end

function spell:onCast(user, target)
	local function shock(count)
		Assets.playSound("a_lithit", 0.5)
		local frame = count % 2 == 0 and 2 or 1
		local x, y = target:getRelativePos(target.width / 2, target.height / 2)
		local bolt = Sprite("effects/spells/jamm/rainbowbolt_" .. frame, x, y)
		bolt:setOrigin(0.5, 1)
		bolt:setScale(2)
		bolt.layer = target.layer + 0.01
		user.parent:addChild(bolt)
		bolt:fadeOutAndRemove(0.5)
	end

	Game.battle.timer:script(function(wait)
        local total_bolts = 3

        for i = 1, total_bolts do
			wait(0.25)
            shock(i)
			target:hurt(self:getDamage(user, target), user)
            if target.health <= 0 then
				if #Game.battle:getActiveEnemies() == 0 then
                	break
				else
					target = Game.battle:getActiveEnemies()[1]
				end
            end
        end

        Game.battle:finishActionBy(user)
    end)

	return false
end

function spell:onLightCast(user, target)
	local function shock(count)
		Assets.playSound("a_lithit", 0.5)
		local frame = count % 2 == 0 and 2 or 1
		local x, y = target:getRelativePos(target.width / 2, target.height / 2)
		local bolt = Sprite("effects/spells/jamm/rainbowbolt_" .. frame, x, y)
		bolt:setOrigin(0.5, 1)
		bolt:setScale(2)
		bolt.layer = target.layer + 0.01
		user.parent:addChild(bolt)
		bolt:fadeOutAndRemove(0.5)
	end

	Game.battle.timer:script(function(wait)
        local total_bolts = 3

        for i = 1, total_bolts do
			wait(0.25)
            shock(i)
			target:hurt(self:getDamage(user, target), user)
            if target.health <= 0 then
				if #Game.battle:getActiveEnemies() == 0 then
                	break
				else
					target = Game.battle:getActiveEnemies()[1]
				end
            end
        end

        Game.battle:finishActionBy(user)
    end)

	return false
end

function spell:getDamage(user, target)
	if Game:isLight() then
		local damage = 50

		if target.defense >= 99 then
			damage = 0
		end

		damage = math.ceil(damage / target:getResistance("ELEC"))

		return damage
	else
		local _, yellowhat_count = user.chara:checkArmor("yellowhat")

		local damage = 200 + 200 * (0.2 * yellowhat_count)

		if target.defense >= 99 then
			damage = 0
		end

		damage = math.ceil(damage / target:getResistance("ELEC"))

		return damage
	end
end

return spell
