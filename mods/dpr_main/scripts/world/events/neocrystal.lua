local NeoCrystal, super = Class(Event)

function NeoCrystal:init(data)
    super.init(self, data)

    local properties = data.properties or {}

    self.width = 56
    self.height = 80

    self:setSprite("world/events/neocrystal/empty")
	self.solid = true
    self:setScale(1)

    self.char = properties["char"] or nil
    self.char_spr = properties["char_spr"] or "walk/down_1"
    self.char_type = properties["char_type"] or "dark"

    self.broken = properties["broken"] or false
    self.flag = properties["flag"] or nil
    self.cutscene = properties["cutscene"] or nil

    if self.char ~= nil and not self.broken then
        self.trapped_party_member = Sprite("party/"..self.char.."/"..self.char_type.."/"..self.char_spr, self.width / 2, self.height / 2)
        self.trapped_party_member:setOrigin(0.5, 0.5)
        self.trapped_party_member:setScale(2)
        self.trapped_party_member:addFX(ColorMaskFX({1, 1, 1}))
        self.trapped_party_member.alpha = 0.2
        self:addChild(self.trapped_party_member)
    end
end

function NeoCrystal:breakCrystal()
    self.broken = true

    Assets.playSound("glassbreak", 0.4, 0.6)
    Assets.playSound("sparkle_glock", 0.5, 0.8)
    Assets.playSound("sparkle_glock", 0.5, 0.71)

    for i = 0, 24-1 do
        local shard = Sprite("world/events/neocrystal/shard", self.width/2, self.height/2)
        shard.layer = 800
        shard:setFrame(TableUtils.pick{1, 2})
        shard.physics.direction = math.rad(MathUtils.random(360))
        shard:setScale(1)
        shard:setOrigin(0.5)

        shard.rotation = math.rad(MathUtils.random(360))
        shard.graphics.spin = 0.15
        shard.physics.speed = love.math.random(2, 4)
        shard.physics.gravity = 0.2
        shard.alpha = 4
        shard.graphics.fade_to = 0
        shard.graphics.fade_callback = function() shard:remove() end
        shard.graphics.fade = 0.1

        self:addChild(shard)
    end
end

function NeoCrystal:update()
    super.update(self)

    if Game:getFlag(self.flag) then
        self.broken = true
    end

    if self.broken then
        self:setSprite("world/events/neocrystal/broken")
    end
end

function NeoCrystal:onInteract()
    if Game:getFlag(self.flag) or self.broken then
        Game.world:startCutscene(function(cutscene)
            cutscene:text("* (It's broken.)")
        end)
    else
        if self.cutscene then
            Game.world:startCutscene(self.cutscene)
        else
            Game.world:startCutscene(function(cutscene)
                cutscene:text("* (A large crystal towers before you...)")
                cutscene:text("* (There's nothing inside it.)")
            end)
        end
    end
end

return NeoCrystal