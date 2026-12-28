---@class Actor : Actor
local Actor, super = HookSystem.hookScript(Actor)

function Actor:init()
    super.init(self)

    -- Additional offset position for this actor's portrait if the textbox is in top position (optional)
    self.portrait_offset_top = nil
    -- Speed at which this actor's portrait will animate (optional)
    self.portrait_play_speed = nil

    -- Portrait size used for normal dialogue (optional)
    self.default_portrait_size = nil
    -- Portrait size used for reactions (optional)
    self.reaction_portrait_size = nil

    -- Table of sprites to be used as taunts for the Taunt/Parry mechanic.
    self.taunt_sprites = {}

    self.shiny_id = nil

    self.walk_path = "walk"
    self.run_path = "run"
    self.talk_path = "talk"

    self.running_sprites = false
    self.directional_talking = false

    self.animated_alert = false
end

function Actor:getPortraitOffsetTop() return unpack(self.portrait_offset_top or { 0, 0 }) end
function Actor:getPortraitPlaySpeed(portrait) return self.portrait_play_speed or (4 / 30) end

function Actor:getDefaultPortraitSize() return unpack(self.default_portrait_size or { 2, 2 }) end
function Actor:getReactionPortraitSize() return unpack(self.reaction_portrait_size or { 1, 1 }) end

function Actor:getShinyID() return self.shiny_id or self.id end

function Actor:getWalkSpritesPath() return self.walk_path end
function Actor:getRunSpritesPath() return self.run_path end
function Actor:getTalkSpritesPath() return self.talk_path end

function Actor:usesRunningSprites() return self.running_sprites end
function Actor:usesDirectionalTalking() return self.directional_talking end

function Actor:hasAnimatedAlertIcon() return self.animated_alert end

return Actor
