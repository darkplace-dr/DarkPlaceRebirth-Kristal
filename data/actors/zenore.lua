local actor, super = Class(Actor, "zenore")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Zenore"

    -- Width and height for this actor, used to determine its center
    self.width = 19
    self.height = 37

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    self.hitbox = {0, 25, 19, 14}

    -- A table that defines where the Soul should be placed on this actor if they are a player.
    -- First value is x, second value is y.
    self.soul_offset = {10, 24}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {0, 1, 1}

    -- Path to this actor's sprites (defaults to "")
    self.path = "party/zenore/dark"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    self.default = "walk"

    -- Sound to play when this actor speaks (optional)
    self.voice = "zenore"
    -- Path to this actor's portrait for dialogue (optional)
    self.portrait_path = "face/zenore"
    -- Offset position for this actor's portrait (optional)
    self.portrait_offset = nil

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of sprite animations
    self.animations = {
        -- Movement animations
        ["slide"]               = {"slide", 4/30, true},

        -- Battle animations
        ["battle/idle"]         = {"battle/idle", 1/6, true},

        ["battle/attack"]       = {"battle/attack", 1/15, false},
        ["battle/act"]          = {"battle/act", 1/15, false},
        ["battle/spell"]        = {"battle/act", 1/15, false},
        ["battle/item"]         = {"battle/item", 1/12, false, next="battle/idle"},
        ["battle/spare"]        = {"battle/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] = {"battle/attackready", 0.2, true},
        ["battle/act_ready"]    = {"battle/actready", 0.2, true},
        ["battle/spell_ready"]  = {"battle/actready", 0.2, true},
        ["battle/ice_flame"]    = {"battle/ice_flame", 1/1,false},
        ["battle/flame_burst_cast"] = {"battle/flame_burst_cast", 1/7,false},
        ["battle/rude_buster"]  = {"battle/rudebuster", 1/15, false, next="battle/idle"},
        ["battle/item_ready"]   = {"battle/itemready", 0.2, true},
        ["battle/defend_ready"] = {"battle/defend", 1/15, false},

        ["battle/act_end"]      = {"battle/actend", 1/15, false, next="battle/idle"},

        ["battle/hurt"]         = {"battle/hurt", 1/15, false, temp=true, duration=0.5},
        ["battle/defeat"]       = {"battle/defeat", 1/15, false},
        ["battle/swooned"]      = {"battle/defeat", 1/15, false},

        ["battle/transition"]   = {"sword_jump_down", 0.2, true},
        ["battle/intro"]        = {"battle/attack", 1/15, false},
        ["battle/victory"]      = {"battle/victory", 1/10, false},

        ["jevdance"]            = {"jevdance", 1/15, true},

        -- Cutscene animations
        ["jump_fall"]           = {"fall", 1/5, true},
        ["jump_ball"]           = {"ball", 1/15, true},
    }
    if "sword" == true then
    -- Alternate animations to use for Noelle weird mode (false to disable the animation)
    self.animations_sword = {
        -- Battle animations
        ["battle/idle"]         = {"battle_sword/idle", 1/6, true},

        ["battle/attack"]       = {"battle_sword/attack", 1/15, false},
        ["battle/act"]          = {"battle_sword/act", 1/15, false},
        ["battle/spell"]        = {"battle_sword/act", 1/15, false},
        ["battle/item"]         = {"battle_sword/item", 1/12, false, next="battle/idle"},
        ["battle/spare"]        = {"battle_sword/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] = {"battle_sword/attackready", 0.2, true},
        ["battle/act_ready"]    = {"battle_sword/actready", 0.2, true},
        ["battle/spell_ready"]  = {"battle_sword/actready", 0.2, true},
        ["battle/ice_flame"]    = {"battle_sword/ice_flame", 1/1,false},
        ["battle/flame_burst_cast"] = {"battle_sword/flame_burst_cast", 1/7,false},
        ["battle/rude_buster"]  = {"battle_sword/rudebuster", 1/15, false, next="battle/idle"},
        ["battle/item_ready"]   = {"battle_sword/itemready", 0.2, true},
        ["battle/defend_ready"] = {"battle_sword/defend", 1/15, false},

        ["battle/act_end"]      = {"battle_sword/actend", 1/15, false, next="battle/idle"},

        ["battle/hurt"]         = {"battle_sword/hurt", 1/15, false, temp=true, duration=0.5},
        ["battle/defeat"]       = {"battle_sword/defeat", 1/15, false},
        ["battle/swooned"]      = {"battle_sword/defeat", 1/15, false},

        ["battle/transition"]   = {"sword_jump_down", 0.2, true},
        ["battle/intro"]        = {"battle_sword/attack", 1/15, false},
        ["battle/victory"]      = {"battle_sword/victory", 1/10, false},
    }

    -- Tables of sprites to change into in mirrors
    self.mirror_sprites = {
        ["walk/down"] = "walk/up",
        ["walk/up"] = "walk/down",
        ["walk/left"] = "walk/left",
        ["walk/right"] = "walk/right",
    }

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
        -- Movement offsets
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["walk/up"] = {0, 0},
        ["walk/down"] = {0, 0},

        ["walk_blush/down"] = {0, 0},

        ["slide"] = {0, 0},

        -- Battle offsets
        ["battle/idle"] = {-5, -1},

        ["battle/attack"] = {-6, -7},
        ["battle/attackready"] = {-6, -7},
        ["battle/act"] = {-11, -6},
        ["battle/actend"] = {-11, -6},
        ["battle/actready"] = {-11, -6},
        ["battle/item"] = {-11, -6},
        ["battle/itemready"] = {-11, -6},
        ["battle/defend"] = {-3, -11},

        ["battle/defeat"] = {-8, -5},
        ["battle/hurt"] = {-5, -6},

        ["battle/intro"] = {-8, -9},
        ["battle/victory"] = {-3, 0},

        -- Cutscene offsets
        ["pose"] = {-4, -2},

        ["fall"] = {-5, -6},
        ["ball"] = {1, 8},
        ["landed"] = {-4, -2},

        ["fell"] = {-14, 1},

        ["sword_jump_down"] = {-19, -5},
        ["sword_jump_settle"] = {-27, 4},
        ["sword_jump_up"] = {-17, 2},

        ["hug_left"] = {-4, -1},
        ["hug_right"] = {-2, -1},

        ["peace"] = {0, 0},
        ["rude_gesture"] = {0, 0},

        ["reach"] = {-3, -1},

        ["sit"] = {-3, 0},

        ["t_pose"] = {-4, 0},
    }
end
end

return actor
