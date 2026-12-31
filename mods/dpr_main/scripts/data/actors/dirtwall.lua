local actor, super = Class(Actor, "dirtwall")

function actor:init()
    super.init(self)

    self.name = "dirtwall"

    self.width = 60
    self.height = 80
    self.hitbox = {0, 0, self.width, self.height}

    self.color = {1, 0, 0}

    self.flip = "right"

    self.path = "world/npcs"
    self.default = "dirtwall"

    self.voice = nil
    self.portrait_path = nil
    self.portrait_offset = nil

    self.can_blush = false

    self.talk_sprites = {}

    self.animations = {
        ["idle"] = {"dirtwall", 0.1, true},
    }

    self.offsets = {
        ["idle"] = {0, 0},
    }
    if Game:getFlag("dirtquest", 0) > 1 then
            self.hitbox = {0, 0, 0, 0}
            self.default = "dirtwall_2"
    end
end

return actor