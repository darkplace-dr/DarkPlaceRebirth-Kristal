local map, super = Class(Map)

function map:init(world, data)
	super.init(self, world, data)
	
	self.afterimage_timer = 0
	self.after_fountain_parts = {}
	self.world.can_open_menu = false
end

function map:onEnter()
	Game:setFlag("dontLoadFlashbackCollapsingTiles", true)
end

function map:update()
	super.update(self)
	if #self.after_fountain_parts > 0 then
		self.afterimage_timer = self.afterimage_timer + DTMULT
		if self.afterimage_timer >= 1 then
			self.afterimage_timer = self.afterimage_timer - 1
			for _,v in ipairs(self.after_fountain_parts) do
				local after = SpriteAfterImage(v.texture, 0, v.y)
				after:setScale(2)
				after:setLayer(v.layer - 0.0001)
				after.alpha = 0.3
				after:fadeOutSpeedAndRemove(0.04)
				Game.world:addChild(after)
			end
		end
	end
end

return map