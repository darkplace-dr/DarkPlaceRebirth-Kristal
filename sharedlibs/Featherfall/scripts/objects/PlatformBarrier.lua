---@class PlatformBarrier : Object
local PlatformBarrier, super = Class(Object)

function PlatformBarrier:init()
    super.init(self, 0, 0)
	self:setParallax(0, 0)
	self.margin = 0
	self.alph = 0
	self.alphmod = 0
	self.toplerp = 0
	self.bottomlerp = 0
	self.leftlerp = 0
	self.rightlerp = 0
	self.blocks = {}
	self.targetmode_lerp = 0
	self.layer = WORLD_LAYERS["below_ui"]
end

function PlatformBarrier:appear()
	self.alph = 0
	self.margin = 0
	Game.world.timer:tween(1, self, {alph = 1, margin = 20}, "out-cubic")
	local block = Registry.createLegacyEvent("platform/block", {x = 0, y = 0})
	table.insert(self.blocks, block)
	Game.world:spawnObject(block)
	block = Registry.createLegacyEvent("platform/block", {x = 0, y = 0})
	table.insert(self.blocks, block)
	Game.world:spawnObject(block)
	block = Registry.createLegacyEvent("platform/block", {x = 0, y = 0})
	table.insert(self.blocks, block)
	Game.world:spawnObject(block)
	block = Registry.createLegacyEvent("platform/block", {x = 0, y = 0})
	table.insert(self.blocks, block)
	Game.world:spawnObject(block)
	for _, block in ipairs(self.blocks) do
		block.is_barrier = true
		Game.world:spawnObject(block)
	end
end

function PlatformBarrier:onRemove(parent)
	super.onRemove(self, parent)
	for _, block in ipairs(self.blocks) do
		block:remove()
	end
end

function PlatformBarrier:disappear()
	self.alph = 1
	self.margin = 20
	Game.world.timer:tween(1, self, {alph = 0, margin = 0}, "in-cubic")
	Game.world.timer:after(1, function()
		self:remove()
	end)
end

function PlatformBarrier:toggleTop(lerp, time, easetype)
	local time = time or 20
	local easetype = easetype or "in-out-cubic"
	Game.world.timer:tween(time/30, self, {toplerp = lerp}, easetype)
end

function PlatformBarrier:toggleBottom(lerp, time, easetype)
	local time = time or 20
	local easetype = easetype or "in-out-cubic"
	Game.world.timer:tween(time/30, self, {bottomlerp = lerp}, easetype)
end

function PlatformBarrier:toggleLeft(lerp, time, easetype)
	local time = time or 20
	local easetype = easetype or "in-out-cubic"
	Game.world.timer:tween(time/30, self, {leftlerp = lerp}, easetype)
end

function PlatformBarrier:toggleRight(lerp, time, easetype)
	local time = time or 20
	local easetype = easetype or "in-out-cubic"
	Game.world.timer:tween(time/30, self, {rightlerp = lerp}, easetype)
end

function PlatformBarrier:update()
    super.update(self)
	local cx = Game.world.camera.x - SCREEN_WIDTH/2 + self.margin
	local cy = Game.world.camera.y - SCREEN_HEIGHT/2 + self.margin
	local cxw = (cx + SCREEN_WIDTH) - (self.margin * 2)
	local cyh = (cy + SCREEN_HEIGHT) - (self.margin * 2)
	self.blocks[1].x = cx - 40
	self.blocks[1].y = cy
	self.blocks[1].width = 40
	self.blocks[1].height = (cyh - cy)
	self.blocks[2].x = cxw
	self.blocks[2].y = cy
	self.blocks[2].width = 40
	self.blocks[2].height = (cyh - cy)
	self.blocks[3].x = cx
	self.blocks[3].y = cy - 40 - (self.toplerp * 180)
	self.blocks[3].width = cxw - cx
	self.blocks[3].height = 40
	self.blocks[4].x = cx
	self.blocks[4].y = cyh + (self.bottomlerp * 180)
	self.blocks[4].width = cxw - cx
	self.blocks[4].height = 40
	if self.blocks[4].y > (Game.world.map.height * Game.world.map.tile_height) then
		self.blocks[4].y = self.blocks[4].y + 1000
	end
	if Game.world.player and Featherfall:isPlatformModeActive() then
		while (Game.world.player.x - Game.world.player.width <= self.blocks[1].x + 40) do
			Game.world.player.x = Game.world.player.x + 1
		end
		while (Game.world.player.x + Game.world.player.width >= self.blocks[2].x) do
			Game.world.player.x = Game.world.player.x - 1
		end
	end
end

function PlatformBarrier:draw()
    super.draw(self)
	love.graphics.push()
	love.graphics.origin()
	if Game.world.player and Featherfall:isPlatformModeActive() then
		if Game.world.player.platform_state.targetmode then
			self.targetmode_lerp = MathUtils.approach(self.targetmode_lerp, 1, 0.2 * DTMULT)
		else
			self.targetmode_lerp = MathUtils.approach(self.targetmode_lerp, 0, 0.2 * DTMULT)
		end
	end
	local color = ColorUtils.mergeColor(COLORS.lime, ColorUtils.mergeColor(Game.party[1].color, COLORS.black, 0.3), self.targetmode_lerp)
	local lerp2 = SCREEN_HEIGHT
    if Game.world and Game.world.healthbar then
        lerp2 = SCREEN_HEIGHT - (Game.world.healthbar.animation_y + 63 + Game.world.healthbar.animation_extra_y)
	end
	local cx = self.margin - (80 * self.leftlerp)
	local cy = self.margin - (80 * self.toplerp)
	local cxw = SCREEN_WIDTH - self.margin + (80 * self.rightlerp)
	local cyh = lerp2 - self.margin + (80 * self.bottomlerp)
	Draw.setColor(COLORS.black, self.alph + self.alphmod)
	love.graphics.rectangle("fill", 0, 0, cx, cyh)
	love.graphics.rectangle("fill", cxw, 0, SCREEN_WIDTH, cyh)
	love.graphics.rectangle("fill", 0, cyh, SCREEN_WIDTH, SCREEN_HEIGHT)
	love.graphics.rectangle("fill", cx, 0, cxw - cx, cy)
	Draw.setColor(color, self.alph + self.alphmod)
	love.graphics.setLineWidth(2)
	love.graphics.line(cx, cy, cx, cyh)
	love.graphics.line(cxw, cyh, cxw, cy)
	Draw.setColor(color, self.alph + self.alphmod - (self.bottomlerp * self.alph))
	love.graphics.line(cx, cyh, cxw, cyh)
	Draw.setColor(color, self.alph + self.alphmod - (self.toplerp * self.alph))
	love.graphics.line(cx, cy, cxw, cy)
	Draw.setColor(COLORS.white, 1)
	love.graphics.pop()
end

return PlatformBarrier
