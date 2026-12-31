local actor, super = Class(Actor, "appedestal")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "appedestal"

    --Meant to be C-r-trash or crt trash but I suck at making names lol

    -- Width and height for this actor, used to determine its center
    self.width = 20
    self.height = 25

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    self.hitbox = {0, 16, 20, 9}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {1, 0, 0}

    -- Whether this actor flips horizontally (optional, values are "right" or "left", indicating the flip direction)
    self.flip = nil

    -- Path to this actor's sprites (defaults to "")
    self.path = "world/npcs/apple"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    if Game:getFlag("dirtquest", 0) == 3 then
    self.default = "appedestal_6"
    else
    if Game:getFlag("FUN", 0) < 50 then
        self.default = "appedestal_red"
    else
        self.default = "appedestal_green"
    end
    end

    -- Sound to play when this actor speaks (optional)
    self.voice = nil
    -- Path to this actor's portrait for dialogue (optional)
    self.portrait_path = nil
    -- Offset position for this actor's portrait (optional)
    self.portrait_offset = nil

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of talk sprites and their talk speeds (default 0.25)
    self.talk_sprites = {
    }

    -- Table of sprite animations
    self.animations = {
        ["grey"] = {"appedestal", 0.15, false},
}

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
    }
end

return actor