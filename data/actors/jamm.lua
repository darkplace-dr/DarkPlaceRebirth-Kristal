local actor, super = Class(Actor, "jamm")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Jamm"

    -- Width and height for this actor, used to determine its center
    self.width = 21
    self.height = 39

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    self.hitbox = {4, 28, 13, 10}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {0, 1, 1}

    -- Path to this actor's sprites (defaults to "")
    self.path = "party/jamm/dark"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    self.default = "walk"

    -- Sound to play when this actor speaks (optional)
    self.voice = "jamm"
    -- Path to this actor's portrait for dialogue (optional)
    self.portrait_path = "face/jamm"
    -- Offset position for this actor's portrait (optional)
    self.portrait_offset = {-19, -3}

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of sprite animations
    self.animations = {
        -- Movement animations
        ["slide"]               		= {"slide", 4/30, true},

        -- Battle animations
        ["battle/idle"]         		= {"battle/idle", 0.2, true},

        ["battle/attack"]       		= {"battle/attack", 1/15, false},
        ["battle/act"]          		= {"battle/act", 1/15, false},
        ["battle/spell"]        		= {"battle/act", 1/15, false}, -- no spell animation
        ["battle/item"]         		= {"battle/item", 1/15, false, next="battle/idle"},
        ["battle/spare"]        		= {"battle/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] 		= {"battle/attackready", 0.2, true},
        ["battle/act_ready"]    		= {"battle/actready", 0.2, true},
        ["battle/spell_ready"]  		= {"battle/actready", 0.2, true},
        ["battle/item_ready"]   		= {"battle/itemready", 0.2, true},
        ["battle/defend_ready"] 		= {"battle/defend", 1/15, false},

        ["battle/act_end"]      		= {"battle/actend", 1/15, false, next="battle/idle"},

        ["battle/hurt"]         		= {"battle/hurt", 1/15, false, temp=true, duration=0.5},
        ["battle/defeat"]       		= {"battle/defeat", 0.5, true},
        ["battle/swooned"]              = {"battle/swooned", 1/15, false},
        ["battle/succumbed"]            = {"battle/swooned", 1/15, false},

        ["battle/transition"]   		= {"battle/transition_out", 0.2, true},
        ["battle/intro"]        		= {"battle/intro", 1/15, true},
        ["battle/victory"]      		= {"battle/victory", 1/10, false},

        ["battle/tactic_freeze"] 		= {"battle/tactic_freeze", 1/15, false},
        ["battle/tactic_freeze_shiny"] 	= {"battle/tactic_freeze_shiny", 1/15, false},

		["battle/transition_out"]       = {"battle/transition_out", 1/15, false},

        ["battle/charge"]               = {"battle/charge", 1/6, true}, -- doesn't exist?

		-- Cutscene animations
        ["jump_ball"]           = {"ball", 1/15, true},
		["sit"]               	= {"sit", 4/30, true},

		["dance"]               = {"dance", 1/10, true},

        ["pirouette"]           = {"pirouette", 4/30, true},
        
        -- Rhythm Game
        ["rhythm_game/idle"]         = {"rhythm_game/idle", 0, false},
        ["rhythm_game/ready"]        = {"rhythm_game/sing_polite_closed", 0, false},
        ["rhythm_game/ready_lc"]     = {"rhythm_game/sing_polite_closed_lc", 0, false},
        ["rhythm_game/play"]         = {"rhythm_game/sing_polite", 0, false},
        ["rhythm_game/play_lc"]      = {"rhythm_game/sing_polite_lc", 0, false},
        ["rhythm_game/play_rude"]    = {"rhythm_game/sing_rude", 0, false},
        ["rhythm_game/play_rude_lc"] = {"rhythm_game/sing_rude_lc", 0, false},
        ["rhythm_game/clap"]         = {"rhythm_game/clap", 0, false},
        ["rhythm_game/clap_lc"]      = {"rhythm_game/clap_lc", 0, false},
        ["rhythm_game/clap_wait"]    = {"rhythm_game/clap_wait", 0, false},
        ["rhythm_game/clap_wait_lc"] = {"rhythm_game/clap_wait_lc", 0, false},
        ["rhythm_game/cuss"]         = {"rhythm_game/cuss", 0, false},
        ["rhythm_game/cuss_lc"]      = {"rhythm_game/cuss_lc", 0, false},
        ["rhythm_game/shock"]        = {"rhythm_game/shock", 0, false},
        ["rhythm_game/shock_lc"]     = {"rhythm_game/shock_lc", 0, false},
    }

    self.animations_serious = {
        -- Battle animations
        ["battle/idle"]         		= {"battle_serious/idle", 0.2, true},

        ["battle/attack"]       		= {"battle_serious/attack", 1/15, false},
        ["battle/act"]          		= {"battle_serious/act", 1/15, false},
        ["battle/spell"]        		= {"battle_serious/act", 1/15, false}, -- no spell animation
        ["battle/item"]         		= {"battle_serious/item", 1/15, false, next="battle/idle"},
        ["battle/spare"]        		= {"battle_serious/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] 		= {"battle_serious/attackready", 0.2, true},
        ["battle/act_ready"]    		= {"battle_serious/actready", 0.2, true},
        ["battle/spell_ready"]  		= {"battle_serious/actready", 0.2, true},
        ["battle/item_ready"]   		= {"battle_serious/itemready", 0.2, true},
        ["battle/defend_ready"] 		= {"battle_serious/defend", 1/15, false},

        ["battle/act_end"]      		= {"battle_serious/actend", 1/15, false, next="battle/idle"},

        ["battle/hurt"]         		= {"battle_serious/hurt", 1/15, false, temp=true, duration=0.5},

        ["battle/intro"]        		= {"battle_serious/intro", 1/15, true},
        ["battle/victory"]      		= {"battle_serious/victory", 1/10, false},
    }

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
        -- Movement offsets
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["walk/up"] = {0, 0},
        ["walk/down"] = {0, 0},

        ["walk_serious/left"] = {0, 0},
        ["walk_serious/right"] = {0, 0},
        ["walk_serious/up"] = {0, 0},
        ["walk_serious/down"] = {0, 0},

        ["walk_shadowed/left"] = {0, 0},
        ["walk_shadowed/right"] = {0, 0},
        ["walk_shadowed/up"] = {0, 0},
        ["walk_shadowed/down"] = {0, 0},

        ["slide"] = {0, 0},
        ["slide_hurt"] = {0, 0},

        -- Battle offsets
        ["battle/idle"] = {-5, 0},

        ["battle/attack"] = {-5, 1},
        ["battle/attackready"] = {-5, 0},
        ["battle/act"] = {-4, 0},
        ["battle/actend"] = {-4, 0},
        ["battle/actready"] = {-4, 0},
        ["battle/item"] = {-4, 0},
        ["battle/itemready"] = {-4, 0},
        ["battle/defend"] = {-4, 0},
        ["battle/swooned"] = {0, 0},

        ["battle/defeat"] = {-3, 4},
        ["battle/hurt"] = {-5, 0},

        ["battle/transition"] = {-9, 0},
        ["battle/intro"] = {-9, 0},
        ["battle/victory"] = {-10, 0},
        ["battle/transition_out"] = {-10, 0},

        ["battle/tactic_freeze"] = {-5, 0},
        ["battle/tactic_freeze_shiny"] = {-5, 0},

        ["battle/charge"] = {-9, -3},

        -- Battle offsets (serious)
        ["battle_serious/idle"] = {-5, 0},

        ["battle_serious/attack"] = {-5, 1},
        ["battle_serious/attackready"] = {-5, 0},
        ["battle_serious/act"] = {-4, 0},
        ["battle_serious/actend"] = {-4, 0},
        ["battle_serious/actready"] = {-4, 0},
        ["battle_serious/item"] = {-4, 0},
        ["battle_serious/itemready"] = {-4, 0},
        ["battle_serious/defend"] = {-4, 0},

        ["battle_serious/hurt"] = {-5, 0},

        ["battle_serious/intro"] = {-9, 0},
        ["battle_serious/victory"] = {-10, 0},

		["ball"] = {0, 18},

        ["talk_to_marcy"] = {0, 13},
        ["talk_to_marcy_reach"] = {-7, 13},
        ["talk_to_marcy_relate"] = {-7, 13},

        ["dance"] = {-4, 0},

        ["pirouette"] = {-4, 0},

        ["sneak/left"] = {-6, 3},
        ["sneak/right"] = {2, 3},

        --- Climbing offsets
        ["climb/climbing"] = {-5, -15},
        ["climb/fall"] = {-3, -14},
        ["climb/charge"] = {-4, -12},
        ["climb/charge_right"] = {-4, -12},
        ["climb/charge_left"] = {-4, -12},
        ["climb/slip_right"] = {-3, -13},
        ["climb/slip_left"] = {-2, -13},
        ["climb/jump_up"] = {-4, -13},
        ["climb/land_right"] = {-4, -13},
        ["climb/land_left"] = {-4, -13},
        --[[["climb/climb"] = {-4, 8},
        ["climb/charge"] = {-4, 11},
        ["climb/slip_left"] = {-4, 8},
        ["climb/slip_right"] = {-4, 8},
        ["climb/land_left"] = {-4, 8},
        ["climb/land_right"] = {-4, 8},
        ["climb/jump_up"] = {-4, 8},
        ["climb/jump_left"] = {-4, 8},
        ["climb/jump_right"] = {-4, 8},]]
        
        -- Rhythm Game
        ["rhythm_game/idle"]         = {0, 0},
        ["rhythm_game/ready"]        = {-5, 1},
        ["rhythm_game/ready_lc"]     = {-5, 1},
        ["rhythm_game/play"]         = {-5, 1},
        ["rhythm_game/play_lc"]      = {-5, 1},
        ["rhythm_game/play_rude"]    = {-5, 1},
        ["rhythm_game/play_rude_lc"] = {-5, 1},
        ["rhythm_game/clap"]         = {-5, 1},
        ["rhythm_game/clap_lc"]      = {-5, 1},
        ["rhythm_game/clap_wait"]    = {-5, 1},
        ["rhythm_game/clap_wait_lc"] = {-5, 1},
        ["rhythm_game/cuss"]         = {-5, 1},
        ["rhythm_game/cuss_lc"]      = {-5, 1},
        ["rhythm_game/shock"]        = {-5, 1},
    }

    self.mirror_sprites = {
        ["walk/down"] = "walk_shadowed/up",
        ["walk/up"] = "walk_shadowed/down",
        ["walk/left"] = "walk_shadowed/left",
        ["walk/right"] = "walk_shadowed/right",

        ["walk_serious/down"] = "walk_shadowed/up",
        ["walk_serious/up"] = "walk_shadowed/down",
        ["walk_serious/left"] = "walk_shadowed/left",
        ["walk_serious/right"] = "walk_shadowed/right",

        ["walk_shadowed/down"] = "walk_shadowed/up",
        ["walk_shadowed/up"] = "walk_shadowed/down",
        ["walk_shadowed/left"] = "walk_shadowed/left",
        ["walk_shadowed/right"] = "walk_shadowed/right",
    }

    self.taunt_sprites = {"box", "bs_win", "maid", "bt"}
    if Game:getFlag("jamm_closure") then
		self.taunt_sprites = {"box", "ghost_bs", "maid", "bt"}
	end

    self.menu_anim = "bs_win"
    if Game:getFlag("jamm_closure") then
		self.menu_anim = "ghost_bs"
	end

	self.shiny_id = "jamm"
end

function actor:getAnimation(anim)
	if Game:getPartyMember("jamm"):getFlag("serious", false) and self.animations_serious[anim] ~= nil then
        return self.animations_serious[anim] or nil
    else
        return super.getAnimation(self, anim)
    end
end

return actor
