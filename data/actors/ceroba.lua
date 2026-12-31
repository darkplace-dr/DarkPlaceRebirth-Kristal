local actor, super = Class(Actor, "ceroba")

function actor:init()
    super.init(self)

    self.name = "Ceroba"

    self.width = 27
    self.height = 53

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

    self.default_portrait_size = { 1, 1 }
    self.reaction_portrait_size = { 0.5, 0.5 }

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
        ["talk/down"] = { 0, 0 },
        ["talk/right"] = { -1, -1 },
        ["talk/left"] = { 3, -1 },
        ["talk/up"] = { 0, 0 },

        ["walk/down"] = { 0, 0 },
        ["walk/right"] = { -1, -2 },
        ["walk/left"] = { 3, -2 },
        ["walk/up"] = { 0, 0 },

        ["run/down"] = { 0, 2 },
        ["run/right"] = { -13, -6 },
        ["run/left"] = { -8, -6 },
        ["run/up"] = { 0, 3 },

        ["slide"] = { 0, 2 },

        -- Battle offsets
        ["battle/idle"] = { -5, -2 },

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
        ["battle/hurt"] = { -5, -2 },

        ["battle/intro"] = { -10, 0 },
        ["battle/victory"] = { -6, -3 },

        -- Cutscene offsets
        ["ball"] = { -1, 11 },

        ["cool"] = { 0, 0 },
        ["cool_alt"] = { 1, 1 },

        ["dance"] = { -4, 0 },

        ["fall"] = { -9, 7 },
        ["fall_alt"] = { -9, 7 },

        ["right_down"] = { 0, -1 },
        ["right_down_more"] = { 2, -1 },

        ["pose"] = { 0, 2 },

        ["shock_left"] = { 0, -8 },
        ["shock_left_alt"] = { 0, -8 },
        ["shock_right"] = { -24, -8 },
        ["shock_right_alt"] = { -24, -8 },

        ["surprised"] = { -9, 7 },
        ["surprised_angry"] = { -9, 7 },
        ["surprised_closed"] = { -9, 7 },

        ["the_roba"] = { 0, 0 },
    }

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
