---@class PlatformWardrobe : PlatformActionTarget
local PlatformActionTarget = libRequire("featherfall", "scripts.world.events.platform.action_target")
local PlatformWardrobe, super = Class(PlatformActionTarget)

function PlatformWardrobe:init(data)
    super.init(self, data)

    self.properties = data.properties or {}
    self.yorigin_id = self.properties["yorigin_id"] or self.properties["anchor_id"]
    self.y_ow = self.properties["y_ow"] or (self.y + self.height)
    self.y_plat = self.properties["y_plat"]
    self.y_plat_offset = self.properties["y_plat_offset"] or 0
    self.type = self.properties["type"] or "menu"
    self.solid = false
    self.platform_action_target_event = true
	self.visible = true
    self.opens_menu = true
	self.menu_opened = false
    self.base_action_kind = "soul"
    self.action_kind = self.base_action_kind
    self.menu_margin = 36
	if self.type == "menu" then
		self.objectname = "Menu"
		self.description = "Look at and access your menu."
	elseif self.type == "party" then
		self.objectname = "Party"
		self.description = "Change your current party."
	end
    self.base_objectname = self.objectname
    self.base_description = self.description
	self.frame = 1
    self.wardrobe_sprite = self.properties["sprite"] or self.type
end

function PlatformWardrobe:isMenuTargetAvailable()
	return false
end

function PlatformWardrobe:getLinkedFloortex()
    if self.yorigin_id then
        local floor = Featherfall:findFloortexFloorForAttachment(self)
        if floor then
            return floor
        end
    end
    return Featherfall:findFloortexFloorAt(self.x + (self.width / 2), self.y_ow)
end

function PlatformWardrobe:resolvePlatformTransform()
    if self.properties["y_plat"] ~= nil then
        self.y_plat = self.properties["y_plat"]
        return
    end

    local floortex = self:getLinkedFloortex()
    if floortex then
        local floor_y_plat = floortex.y_plat or floortex.y
        self.y_plat = floor_y_plat - 3 + self.y_plat_offset
    else
        self.y_plat = self.y_ow + self.y_plat_offset
    end
end

function PlatformWardrobe:updatePlatformTransform()
    self:resolvePlatformTransform()

    local progress = Featherfall:getTransitionLerpProgress()
    local anchor_y = MathUtils.lerp(self.y_ow, self.y_plat or self.y_ow, progress)
    if not self.base_layer then
        self.base_layer = self.layer
    end
    if Featherfall:isPlatformModeActive() or Featherfall:isTransitioning() then
		Featherfall:performLayerCast(self)
        self:setLayer(self.layer - 0.001)
    else
        self:setLayer(self.base_layer)
    end

    local new_y = anchor_y - self.height
    if self.y ~= new_y then
        self.y = new_y
        Object.uncache(self)
    end
end

function PlatformWardrobe:update()
    super.update(self)
    self:updatePlatformTransform()
	if self.opens_menu and self.menu_opened and Game.world and not Game.world.menu then
		self.menu_opened = false
		self.frame = 1
		Assets.playSound("doorclose")
		Input.clear("confirm", true)
		Input.clear("cancel", true)
		Input.clear("menu", true)
	end
end

function PlatformWardrobe:select(follower_state, action_data)
    self.selected_timer = 8
    if self.opens_menu and not self.menu_opened and Game.world and Game.world.openMenu then
		if self.type == "menu" then
			Game.world:openMenu(nil, WORLD_LAYERS["ui"] + 1)
		elseif self.type == "party" then
			-- TODO: lots of issues to fix with this...
			-- Hopefully someone smarter than me can figure out how to fix those problems LOL
			Game.world:openMenu(DarkCharacterMenu(), WORLD_LAYERS["ui"] + 1)
		end
		self.menu_opened = true
        self.selected_timer = 0
		self.frame = 2
		Assets.playSound("dooropen")
        return true
    end
    if self.onPlatformSelect then
        return self:onPlatformSelect(follower_state, action_data)
    end
    return true
end

function PlatformWardrobe:drawWardrobeSprite(path, frame, x, y)
    local texture = nil
    local frames = Assets.getFrames(path)
    if frames then
        texture = frames[math.max(1, math.min(#frames, frame or 1))]
    else
        texture = Assets.getTexture(path)
    end
    if not texture then
        return
    end
    Draw.draw(texture, 0, 0, 0, 2, 2)
end

function PlatformWardrobe:draw()
    local ys = Featherfall:getFloortexTransition()
	self:drawWardrobeSprite("world/platform/wardrobe/" .. self.wardrobe_sprite, self.frame + MathUtils.clamp(math.floor(MathUtils.lerp(0, 2.9, ys)) * 2, 0, 4))

    super.draw(self)
end

return PlatformWardrobe
