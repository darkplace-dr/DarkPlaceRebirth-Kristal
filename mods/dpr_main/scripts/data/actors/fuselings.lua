local actor, super = Class(Actor, "fuselings")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Fuselings"

    -- Width and height for this actor, used to determine its center
    self.width = 50
    self.height = 30

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    --self.hitbox = {2, 26, 27, 10}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {1, 1, 0}

    -- Whether this actor flips horizontally (optional, values are "right" or "left", indicating the flip direction)
    self.flip = nil

    -- Path to this actor's sprites (defaults to "")
    self.path = "world/npcs"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    if Game:getFlag("fuseling", false) == false then
    self.default = "fuselings_1"
    else
    self.default = "fuselings_2"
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
    self.talk_sprites = {["fuselings_1"] = 0}

    -- Table of sprite animations
    self.animations = {["fuselings_2"]={"fuselings_2", 0, true},
                        ["fuselings_1"]={"fuselings_1",0,true}}

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {}
end

return actor