local actor, super = Class(Actor, "ceroba")

function actor:init()
    super.init(self)

    self.name = "Ceroba"

    self.width = 25
    self.height = 52

    self.hitbox = { 3, 40, 18, 14 }

    self.soul_offset = { 12.5, 28 }

    self.color = { 253 / 255, 0, 85 / 255 }

    self.path = "party/ceroba/dark"
    self.default = "walk"

    self.voice = "ceroba"
    self.portrait_path = "face/ceroba"
    self.portrait_offset = { -19, -9 }
    self.portrait_offset_top = { 0, -4 }
    self.portrait_play_speed = 1 / 6

    self.can_blush = false

    self.talk_sprites = {
        ["talk/down"] = 1 / 6,
        ["talk/right"] = 1 / 6,
        ["talk/left"] = 1 / 6,
        ["talk/up"] = 1 / 6
    }

    self.animations = {
        ["slide"]               = { "slide", 4 / 30, true },

        ["battle/idle"]         = { "battle/idle", 1 / 6, true },

        ["battle/attack"]       = { "battle/attack", 1 / 15, false },
        ["battle/act"]          = { "battle/act", 1 / 15, false },
        ["battle/spell"]        = { "battle/spell", 1 / 15, false, next = "battle/idle" },
        ["battle/item"]         = { "battle/item", 1 / 12, false, next = "battle/idle" },
        ["battle/spare"]        = { "battle/act", 1 / 15, false, next = "battle/idle" },

        ["battle/attack_ready"] = { "battle/attackready", 1 / 8, false },
        ["battle/act_ready"]    = { "battle/actready", 1 / 15, false },
        ["battle/spell_ready"]  = { "battle/spellready", 0.2, true },
        ["battle/item_ready"]   = { "battle/itemready", 0.2, true },
        ["battle/spare_ready"]  = { "battle/actready", 1 / 15, false },
        ["battle/defend_ready"] = { "battle/defend", 1 / 15, false },

        ["battle/attack_end"]   = { "battle/attackend", 1 / 15, false, next = "battle/idle" },
        ["battle/act_end"]      = { "battle/actend", 1 / 15, false, next = "battle/idle" },

        ["battle/hurt"]         = { "battle/hurt", 1 / 15, false, temp = true, duration = 0.5 },
        ["battle/defeat"]       = { "battle/defeat", 1 / 15, false },
        ["battle/swooned"]      = { "battle/defeat", 1 / 15, false },
        ["battle/succumbed"]    = { "battle/defeat", 1 / 15, false },

        ["battle/transition"]   = { "battle/intro", 1 / 15, false },
        ["battle/victory"]      = { "battle/victory", 1 / 10, false },

        ["jump_ball"]           = { "ball", 1 / 15, true },

        ["dance"]               = { "dance", 1 / 10, true },
    }

    self.offsets = {
        -- Movement offsets
        ["talk/down"] = { -1, -1 },
        ["talk/right"] = { -2, -2 },
        ["talk/left"] = { 2, -2 },
        ["talk/up"] = { -1, -1 },

        ["walk/down"] = { -1, -1 },
        ["walk/right"] = { -2, -3 },
        ["walk/left"] = { 2, -3 },
        ["walk/up"] = { -1, -1 },

        ["run/down"] = { -1, 1 },
        ["run/right"] = { -14, -7 },
        ["run/left"] = { -9, -7 },
        ["run/up"] = { -1, 2 },

        ["slide"] = { -1, 1 },

        -- Battle offsets
        ["battle/idle"] = { -12, 1 },

        ["battle/attack"] = { -6, -4 },
        ["battle/attackready"] = { -6, -7 },
        ["battle/attackend"] = { -6, -2 },
        ["battle/act"] = { -3, -4 },
        ["battle/actend"] = { -9, -1 },
        ["battle/actready"] = { -3, -4 },
        ["battle/spell"] = { -3, -7 },
        ["battle/spellready"] = { -3, -7 },
        ["battle/item"] = { -14, 0 },
        ["battle/itemready"] = { -14, 0 },
        ["battle/defend"] = { 2, 4 },

        ["battle/defeat"] = { -4, 6 },
        ["battle/hurt"] = { -12, 1 },

        ["battle/intro"] = { -10, 0 },
        ["battle/victory"] = { -8, 0 },

        -- Cutscene offsets
        ["ball"] = { -2, 10 },

        ["cool"] = { -1, -1 },
        ["cool_alt"] = { 0, 0 },

        ["dance"] = { -5, -1 },

        ["fall"] = { -10, 6 },
        ["fall_alt"] = { -10, 6 },

        ["right_down"] = { -1, -2 },
        ["right_down_more"] = { 1, -2 },

        ["pose"] = { -1, 1 },

        ["shock_left"] = { 0, -9 },
        ["shock_left_alt"] = { 0, -9 },
        ["shock_right"] = { -25, -9 },
        ["shock_right_alt"] = { -25, -9 },

        ["surprised"] = { -10, 6 },
        ["surprised_angry"] = { -10, 6 },
        ["surprised_closed"] = { -10, 6 },

        ["the_roba"] = { -1, -1 },
    }

    self.default_portrait_size = { 1, 1 }
    self.reaction_portrait_size = { 0.5, 0.5 }

    self.taunt_sprites = { "cool", "the_roba" }

    self.shiny_id = "ceroba"

    self.menu_anim = "cool"

    self.running_sprites = true
    self.directional_talking = true

    self.animated_alert = true
end

function actor:getPortraitOffset()
    if Game.battle ~= nil and Game.battle.light then
        return -9, -2
    end
    return unpack(self.portrait_offset)
end

function actor:onTextSound()
    Assets.stopAndPlaySound("voice/ceroba")
    return true
end

return actor
