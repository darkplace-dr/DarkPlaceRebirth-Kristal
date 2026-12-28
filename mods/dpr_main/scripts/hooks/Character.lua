local Character, super = HookSystem.hookScript(Character)

function Character:init(actor, x, y)
    super.init(self, actor, x, y)
	self.last_sprite_before_wind = nil
	self.wind_sprite = nil
end

function Character:preDraw()
	if self.wind_sprite then
		if not self.last_sprite_before_wind then
			self.last_sprite_before_wind = self.sprite.texture_path
		end
		self.sprite:setTextureExact(self.wind_sprite)
	end
	super.preDraw(self)
end

function Character:postDraw()
	super.postDraw(self)
	if self.last_sprite_before_wind then
		self.sprite:setTextureExact(self.last_sprite_before_wind)
		self.last_sprite_before_wind = nil
	end
end

return Character