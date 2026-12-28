local actor, super = Class(Actor, "satan")

function actor:init()
    super.init(self)

    self.name = "satan"

    self.width = 23
    self.height = 46

    self.hitbox = {20, 110, 65, 25}

    self.color = {0, 1, 0}

    self.flip = nil

    self.path = "party/dess"
    self.default = "walk"

    self.voice = "dess"
    self.portrait_path = "face/dess"
    self.portrait_offset = {-12, -10}

    self.can_blush = false

    self.talk_sprites = {}

    self.animations = {}

    self.offsets = {
        ["walk/down"] = {-4, 0},
        ["walk/right"] = {-4, 0},
        ["walk/left"] = {-4, 0},
        ["walk/up"] = {-4, 0},

    }
end

function actor:onSpriteInit(sprite)
    sprite:setColor(COLORS.black)
end

return actor