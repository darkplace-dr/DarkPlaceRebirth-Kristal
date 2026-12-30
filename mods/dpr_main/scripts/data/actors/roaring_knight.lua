local actor, super = Class(Actor, "roaring_knight")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Knight"

    -- Width and height for this actor, used to determine its center
    self.width = 52
    self.height = 65

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    --self.hitbox = {0, 0, 16, 16}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {1, 1, 1}

    -- Whether this actor flips horizontally (optional, values are "right" or "left", indicating the flip direction)
    self.flip = nil

    -- Path to this actor's sprites (defaults to "")
    self.path = "world/npcs/roaringknight"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    self.default = "idle_overworld"

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of sprite animations
    self.animations = {
        ["laughing_anim"] = {"laugh_body", 1, true},
        ["ball_transition_pose"] = {"ball_transition_pose", 1/30, false},
        ["looking"] = function(sprite, wait)
            --[[if not sprite.look_timer then
                sprite.look_timer = 0
            end]]

            sprite:setFrames(sprite:getPath("looking"), true)

            while true do
                --[[sprite.look_timer = sprite.look_timer + DTMULT
                local timer = sprite.look_timer
                local new_sprite

                if timer >= 93 then
                    sprite.look_timer = 0
                elseif timer >= 47 then
                    new_sprite = "looking_3"
                elseif timer >= 53 then
                    new_sprite = "looking_4"
                elseif timer >= 5 then
                    new_sprite = "looking_2"
                else
                    new_sprite = "looking_1"
                end

                if sprite.sprite ~= new_sprite then
                    sprite:setSprite(new_sprite)
                end

                print("[LOOKING ANIM]", timer)
                wait()]]

                sprite:setFrame(1)
                wait(4/30)
                sprite:setFrame(2)
                wait(1.4)
                sprite:setFrame(3)
                wait(0.2)
                sprite:setFrame(4)
                wait(4/3)
            end
        end
    }

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
        ["ball_transition_1"] = {16, 31.5},
        ["ball_transition_2"] = {16, 31.5},
        ["ball_transition_3"] = {16, 31.5},
        ["ball_transition_4"] = {16, 31.5},
        ["ball_transition_5"] = {16, 31.5},
        ["ball_transition_6"] = {13, 32.5},
        ["ball_transition_7"] = {4, 25},

        ["ball_transition_down_1"] = {13, 32.5},
        ["ball_transition_down_2"] = {4, 25},

        ["ball_transition_pose_1"] = {13, 32.5},
        ["ball_transition_pose_2"] = {4, 25},

        ["ball_transition_reverse"] = {20, 28.5},
        ["ball_fly"] = {20, 28.5},

        ["idle_overworld_sword"] = {-16, 0}
    }
end

-- Function overrides go here

function actor:createSprite()
    if Game.state ~= "BATTLE" then
        return KnightActor(self)
    else
        return ActorSprite(self)
    end
end

return actor