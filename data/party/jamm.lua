local character, super = Class(PartyMember, "jamm")

function character:init()
    super.init(self)

    self.name = "Jamm"

    self:setActor("jamm")
    self:setLightActor("jamm_lw")
    self:setDarkTransitionActor("jamm_dark_transition")

    if Game:getFlag("marcy_joined") then
        self:setActor("jammarcy")
        self:setLightActor("jammarcy_light")
        self:setDarkTransitionActor("jammarcy_dark_transition")
    end

    self.level = 1
    self.title = "Slingshotter\nTakes aim, then\nfires"

    self.soul_priority = 1
    self.soul_color = { 1, 106 / 255, 0 }
    self.soul_facing = "up"

    self.has_act = false
    self.has_spells = true

    self.has_xact = true
    self.xact_name = "J-Action"

    self.lw_portrait = "face/jamm/neutral"

    self:addSpell("healsling")
    self:addSpell("darksling")
    self:addSpell("numbshot")

    self.health = 120
    self.mana = 15

    self.stats = {
        health = 120,
        attack = 10,
        defense = 2,
        magic = 3,
        mana = 30
    }

    self.weapon_icon = "ui/menu/equip/sling"

    self:setWeapon("basic_sling")

    self.lw_weapon_default = "light/rope_sling"
    self.lw_armor_default = "light/bandage"

    self.color = { 1, 0.625, 0.25 }
    self.dmg_color = ColorUtils.hexToRGB("#FFB366")
    self.attack_bar_color = ColorUtils.hexToRGB("#DB9F11")
    self.attack_box_color = { 0.5, 0.5, 0 }
    self.xact_color = ColorUtils.hexToRGB("#FFBF7F")

    -- highlight color A
    self.highlight_color = ColorUtils.hexToRGB("#DB9F11")
    -- highlight color B
    self.highlight_color_alt = ColorUtils.hexToRGB("#D6184D")

    self.menu_icon = "party/jamm/head"
    self.head_icons = "party/jamm/icon"
    self.name_sprite = "party/jamm/name"

    self.attack_sprite = "effects/attack/sling"
    self.attack_sound = "sling"
    self.attack_pitch = 1

    self.battle_offset = { 2, 1 }
    self.head_icon_offset = { 0, -3 }
    self.menu_icon_offset = nil

    -- Rhythm icon position offset (optional)
    self.rhythm_icon_offset = 21
    -- Note colors (optional)
	self.note_colors = {
		COLORS.olive,
		ColorUtils.hexToRGB("#DB9F11"),
        ColorUtils.hexToRGB("#FF9F40"),
        COLORS.olive,
        ColorUtils.hexToRGB("#DB9F11")
    }
	-- Rhythm Game instrument
	self.rhythm_instrument = "vocals"

    self.gameover_message = nil

    self.flee_text = {
        "[voice:jamm][facec:jamm/nervous]Nope! I'm out!"
    }

    self.graduate = true

    self.flags = {
        ["disarmed"] = false,
        ["serious"] = false
    }

    self.default_spell_resource = "tension"
    self.uses_mana = false

    if Game:getFlag("marcy_joined", false) then
        self.element = {
            "ELEC",
            "FIRE"
        }
    else
        self.element = {
            "ELEC"
        }
    end
end

function character:getFountainLevelStats(level)
    local stats = {
        health = 120,
        attack = 10,
        defense = 2,
        magic = 3
    }
    if level > 1 then
        stats = {
            health = 85 + (35 * level),
            attack = 10 + (2 * level),
            defense = 2,
            magic = 3
        }
    end
    stats.mana = 30
    return stats
end

function character:getStat(name, default, light)
    local dmg = super.getStat(self, name, default, light)

    if (Game.battle and Game.battle.headwind > 0) and name == "attack" then
        dmg = math.floor(dmg * 1.25)
    end

    return dmg
end

function character:getElements()
    local e = { "ELEC" }
    if Game:getFlag("marcy_joined") then
        table.insert(e, "FIRE")
    end
    return e
end

function character:usesMana()
    if Game:getFlag("jamm_skill_16") then -- for testing purposes
        return true
    end
    return false
end

function character:getDefaultSpellResourceType()
    if Game:getFlag("jamm_skill_16") then
        return "mana"
    end
    return "tension"
end

function character:getName()
    if Game:getFlag("marcy_joined", false) then
        return "J&M"
    end
    return self.name
end

function character:hasAct()
    if Game:getFlag("jamm_canact", false) then
        return true
    end
    return self.has_act
end

function character:getMenuIcon()
    if Game:getFlag("marcy_joined", false) then
        return "party/jamm/withmarcy/head"
    end
    return self.menu_icon
end

function character:getHeadIcons()
    if Game:getFlag("marcy_joined", false) then
        return "party/jamm/withmarcy/icon"
    end
    return self.head_icons
end

function character:getNameSprite()
    if Game:getFlag("marcy_joined", false) then
        return "party/jamm/withmarcy/name"
    end
    return self.name_sprite
end

function character:getStarmanTheme() return "jamm" end

function character:onTurnStart(battler)
    super.onTurnStart(self, battler)
    if self.stun then
        Game.battle:pushForcedAction(battler, "SKIP")
    end
end

function character:onLevelUp(level)
    self:increaseStat("health", 2)
    if level % 10 == 0 then
        self:increaseStat("attack", 1)
    end
end

function character:onLevelUpLVLib(level)
    self:increaseStat("health", 5)
    self:increaseStat("attack", 1)
    if level % 2 == 0 then
        self:increaseStat("defense", 1)
        self:increaseStat("magic", 1)
    end
end

function character:drawPowerStat(index, x, y, menu)
    if index == 1 then
        local icon = Assets.getTexture("ui/menu/icon/demon")
        love.graphics.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Skills", x, y, 0, 0.7, 1)
        love.graphics.print("Yes", x + 130, y)
        return true
    elseif index == 2 then
        local icon = Assets.getTexture("ui/menu/icon/magic")
        love.graphics.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Father", x, y)
        love.graphics.print("Yes", x + 130, y, 0)
        return true
    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        love.graphics.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)

        love.graphics.draw(icon, x + 90, y + 6, 0, 2, 2)
        love.graphics.print("x", x + 111, y)
        love.graphics.print("∞", x + 122, y + 3)

        return true
    end
end

function character:getFleeText()
    if Game:getFlag("marcy_joined") then
        if Game:getFlag("marcy_pirate") then
            return {
                "[voice:jamm][facec:jamm/nervous]Nope! I'm out!",
                "[voice:marcy][facec:marcy/frown_open_patch]Marcy thinks we should go!"
            }
        end
        return {
            "[voice:jamm][facec:jamm/nervous]Nope! I'm out!",
            "[voice:marcy][facec:marcy/frown_open]Marcy thinks we should go!"
        }
    end
    return self.flee_text
end

function character:getAssistID()
    if Game:getFlag("marcy_joined") then
        return "marcy"
    end
    return super.getAssistID(self)
end

function character:getAssistColor()
    if Game:getFlag("marcy_joined") then
        return ColorUtils.unpackColor({ 0, 1, 1 })
    end
    return super.getAssistColor(self)
end

function character:getGameOverMessage(main)
    return {
        "Hey, I believe we\ncan do this.",
        main:getName() .. ",[wait:5]\nlet's try again!"
    }
end

function character:getTVName()
    if Game:getFlag("marcy_joined") then return "J+M" end
    return "JAM"
end

function character:canAutohealSwoon()
    return Game:getFlag("marcy_joined", false)
end

function character:autoHealSwoonAmount()
    return 1
    -- If needed, I'll safeguard this, but I don't see that as necessary.
end

return character
