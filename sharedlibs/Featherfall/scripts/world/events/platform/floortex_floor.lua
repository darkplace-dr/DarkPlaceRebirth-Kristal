---@class PlatformFloortexFloor : Event
local PlatformFloortexFloor, super = Class(Event)

function PlatformFloortexFloor:init(data)
    super.init(self, data)

    self.properties = data.properties or {}
    self.solid = false
    self.platform_floortex = true
    self.platform_floortex_floor = true
    self.platform_floor = self.properties["collision"] ~= false
    self.platform_collision = self.platform_floor
    self.align_bottom_1tile = self.properties["align_bottom_1tile"] ~= false
    self.quicksand = self.properties["quicksand"] or 0
    self.conveyor_hspeed = self.properties["conveyor_hspeed"] or 0
    self.moving_platform = self.properties["moving_platform"] or false
    self.rideable = self.properties["rideable"] or false
    self.is_slope = false
    self.is_entity = false
    self.dif_x = 0
    self.dif_y = 0
    self.blend = self.properties["blend"] and TiledUtils.parseColorProperty(self.properties["blend"]) or COLORS.white
    Featherfall:setupFloortexProjection(self, self.properties)
    Featherfall:setupFloortexPlane(self, self.properties)
    Featherfall:setupPlatformMotion(self, self.properties)
	self.can_render_grass = self.properties["grass"] or false
	self.grass_strips = {}
	self.grass_init = false
end

function PlatformFloortexFloor:update()
    super.update(self)
    Featherfall:updatePlatformMotion(self)
    Featherfall:updatePlatformDifference(self)
    Featherfall:resolveFloortexPlane(self)
    Featherfall:syncFloortexProjectionLayer(self)
    Featherfall:syncFloortexSourceVisibility(self)
	if self.can_render_grass and not self.grass_init then
		local map = Game.world and Game.world.map
		if not map then
			return
		end
		local limit = math.floor((self.height / map.tile_height) * 0.5)
		for i = 0, limit + 1 do
			local strip = PlatformGrassFloor()
			strip.index = i
			strip.owner = self
			strip.layer = MathUtils.lerp(self.layer + 0.0012, self.layer + 0.0001, i / math.max(limit, 1))
			strip.remlayer = strip.layer
			Game.world:addChild(strip)
			table.insert(self.grass_strips, strip)
		end
		self.grass_init = true
	end
end

function PlatformFloortexFloor:draw()
    Featherfall:resolveFloortexPlane(self)
    Featherfall:drawFloortexProjection(self)
    super.draw(self)
end

function PlatformFloortexFloor:drawDebug()
    super.drawDebug(self)
    Featherfall:drawPlatformMotionDebug(self)
end

function PlatformFloortexFloor:onRemove(parent)
    Featherfall:restoreFloortexSourceVisibility(self)
	for _, strip in ipairs(self.grass_strips) do
		strip:remove()
	end
    super.onRemove(self, parent)
end

return PlatformFloortexFloor
