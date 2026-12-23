local PinkTreeTall, super = Class(Event)

function PinkTreeTall:init(data)
    super.init(self, data)

    self.properties = data and data.properties or {}
    self:setSprite(self.properties["sprite"] or "world/events/pinktree_tall")
	self:setOrigin(0.5, 1)
	self.sprite.flip_x = self.properties["flip"] or false
	if self.sprite.flip_x then
		self.sprite.x = self.sprite.x + self.sprite.width
	end
	
    self.platformer_mode = self.properties["plat"] or false
    self.yorigin_id = self.properties["yorigin_id"] or self.properties["anchor_id"]
    self.y_ow = self.properties["y_ow"] or self.y
    self.y_plat = self.properties["y_plat"]
    self.y_plat_offset = self.properties["y_plat_offset"] or 0
    self.layer_offset = self.properties["layer_offset"] or -0.001
    self.plat_bg = self.properties["bg"] or false
	self.base_layer = nil
end

function PinkTreeTall:update()
	super.update(self)
	if self.platformer_mode then
		self:updatePlatformTransform()
	end
end

function PinkTreeTall:getLinkedFloortex()
    if self.yorigin_id then
        local floor = Featherfall:findFloortexFloorForAttachment(self)
        if floor then
            return floor
        end
    end
    return Featherfall:findFloortexFloorAt(self.x + (self.width / 2), self.y_ow)
end

function PinkTreeTall:resolvePlatformTransform()
    if self.properties["y_plat"] ~= nil then
        self.y_plat = self.properties["y_plat"] + self.y_plat_offset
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

function PinkTreeTall:updatePlatformTransform()
    self:resolvePlatformTransform()

    local progress = Featherfall:getTransitionLerpProgress()
    local anchor_y = MathUtils.lerp(self.y_ow, self.y_plat or self.y_ow, progress)
    if not self.base_layer then
        self.base_layer = self.layer
    end
    if Featherfall:isPlatformModeActive() or Featherfall:isTransitioning() then
		Featherfall:performLayerCastCustom(self, self.x, self.x, self.y)
        self:setLayer(self.layer + self.layer_offset)
    else
        self:setLayer(self.base_layer)
    end
	
	local ys = Featherfall:getFloortexTransition()
	if self.plat_bg then
		self.sprite:setColor(ColorUtils.mergeColor(COLORS.white, COLORS.gray, ys))
	end
		
    local new_y = anchor_y
    if self.y ~= new_y then
        self.y = new_y
        Object.uncache(self)
    end
end

return PinkTreeTall