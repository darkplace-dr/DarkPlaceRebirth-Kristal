local character, super = Class(PartyMember, "ceroba")

function character:init()
    super.init(self)

    self.name = "Ceroba"

    self:setActor("ceroba")
    self:setLightActor("ceroba_lw")
    self:setDarkTransitionActor("ceroba_dark_transition")

    self.level = 1
    self.title = "Ketsukane\nA legacy not to\nbe forgotten."

    self.title_extended = "* Level " .. self.level .. " Ketsukane\n* A legacy not to be forgotten.\n\nStarts every battle with [color:yellow]D. Guard[color:reset]\nautomatically activated."

    self.soul_priority = 1
    self.soul_color = { 1, 1, 1 }
    self.soul_facing = "down"

    self.has_act = false
    self.has_spells = true

    self.has_xact = true
    self.xact_name = "C-Action"

    self.lw_portrait = "face/ceroba/neutral_1"

    self:addSpell("diamond_guard")
    self:addSpell("flower_barrage")
    self:addSpell("flowershot")

    self.health = 180

    self.stats = {
        health = 180,
        attack = 12,
        defense = 2,
        magic = 16
    }

    self.max_stats = {
        health = 220
    }

    self.lw_health = 40

    self.lw_stats = {
        health = 40,
        attack = 14,
        defense = 10,
        magic = 5
    }

    self.weapon_icon = "ui/menu/equip/katana"

    self:setWeapon("k_blade")
    self:setArmor(1, "flowerclip")

    self.lw_weapon_default = "light/cerobas_staff"
    self.lw_armor_default = "light/old_clip"

    self.color = { 253 / 255, 0, 85 / 255 }
    self.dmg_color = { 229 / 255, 0, 95 / 255 }
    self.attack_bar_color = { 253 / 255, 0, 85 / 255 }
    self.attack_box_color = { 183 / 255, 0, 76 / 255 }
    self.xact_color = { 253 / 255, 0, 85 / 255 }

    self.light_color = { 237 / 255, 140 / 255, 36 / 255 }
    self.light_xact_color = { 237 / 255, 140 / 255, 36 / 255 }

    -- highlight color A
    self.highlight_color = ColorUtils.hexToRGB("#AD3049")
    -- highlight color B
    self.highlight_color_alt = COLORS.maroon

    self.icon_color = { 253 / 255, 0, 85 / 255 }

    self.menu_icon = "party/ceroba/head"
    self.head_icons = "party/ceroba/icon"
    self.name_sprite = "party/ceroba/name"

    self.attack_sprite = "effects/attack/cut_ceroba"
    self.attack_sound = "laz_c"
    self.attack_pitch = 1

    self.battle_offset = { 0, 0 }
    self.head_icon_offset = nil
    self.menu_icon_offset = nil

    -- Rhythm icon position offset (optional)
	self.rhythm_icon_offset = 30
	-- Note colors (optional)
	self.note_colors = {
		ColorUtils.hexToRGB("#B7004C"),
		ColorUtils.hexToRGB("#FD0055"),
        ColorUtils.hexToRGB("#FD0055"),
        ColorUtils.hexToRGB("#B7004C"),
        ColorUtils.hexToRGB("#FD0055")
    }
	-- Rhythm Game instrument
	self.rhythm_instrument = "vocals"

    self.gameover_message = {
        "Hey,[wait:5] get up,[wait:5]\nyou hear me?!",
        "I can't lose\nanother one..."
    }

    self.element = {
        "FLOWER",
        "FIRE"
    }
end

function character:onLevelUp(level)
    self:increaseStat("health", 2)
    if level % 10 == 0 then
        self:increaseStat("attack", 1)
        self:increaseStat("magic", 1)
    end
end

function character:onLevelUpLVLib(level)
    self:increaseStat("health", 5)
    self:increaseStat("magic", 1)
    if level % 2 == 0 then
        self:increaseStat("attack", 1)
        self:increaseStat("defense", 1)
    end
end

function character:lightLVStats()
    return {
        health = self:getLightLV() <= 20 and math.min(35 + self:getLightLV() * 5) or 25 + self:getLightLV() * 5,
        attack = 9 + self:getLightLV() + math.floor(self:getLightLV() / 3),
        defense = 9 + math.ceil(self:getLightLV() / 4),
        magic = 4 + self:getLightLV()
    }
end

function character:drawPowerStat(index, x, y, menu)
    if index == 1 then
        local icon = Assets.getTexture("ui/menu/icon/staff_c")
        Draw.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Legacy", x, y)
        love.graphics.print("Yes", x + 130, y)
        return true
    elseif index == 2 then
        local icon = Assets.getTexture("ui/menu/icon/katana")
        Draw.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Blade skill", x, y, 0, 0.8, 1)
        love.graphics.print(81, x + 130, y)
        return true
    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        Draw.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)

        Draw.draw(icon, x + 90, y + 6, 0, 2, 2)
        Draw.draw(icon, x + 110, y + 6, 0, 2, 2)
        Draw.draw(icon, x + 130, y + 6, 0, 2, 2)
        Draw.draw(icon, x + 150, y + 6, 0, 2, 2)
        return true
    end
end

return character
