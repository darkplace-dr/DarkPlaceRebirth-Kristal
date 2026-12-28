local ForegroundSlashSprite, super = Class(ActorSprite)

function ForegroundSlashSprite:init(actor)
	super.init(self, actor)
	self.drawing_heartmode = false
end

function ForegroundSlashSprite:draw()
	super.draw(self)
	if self.drawing_heartmode then
		return
	end
	if not (Game.world and Game.world.player and Game.world.player.platform_state) then
		return
	end
	local player = Game.world.player.platform_state
	if player.targetmode or not self.visible or not player.player_visible or (player.heart_alpha or 0) <= 0 then
		return
	end
	local sprite = self
	local texture = sprite and sprite.texture
	local shader = Assets.getShader("platform_heartmode")
	if not (sprite and texture and shader) then
		return
	end

	local function drawPattern(path, alpha)
		if alpha <= 0 then
			return
		end
		local pattern
		if type(path) == "string" then
			local frames = Assets.getFrames(path)
			pattern = Assets.getTexture(path) or (frames and frames[1])
		else
			pattern = path
		end
		if not pattern then
			return
		end
		shader:send("pattern", pattern)
		shader:send("pattern_size", {pattern:getWidth(), pattern:getHeight()})
		shader:send("sprite_size", {texture:getWidth(), texture:getHeight()})
		shader:send("scroll", {player.heart_surface_scroll or 0, player.heart_surface_scroll or 0})
		shader:send("amount", alpha)
		shader:send("flip_x", self.flip_x and 1 or 0)

		local last_shader = love.graphics.getShader()
		love.graphics.setShader(shader)
		Draw.setColor(1, 1, 1, 1)
		self.drawing_heartmode = true
		super.draw(self)
		self.drawing_heartmode = false
		love.graphics.setShader(last_shader)
		Draw.setColor(1, 1, 1, 1)
	end
	
	drawPattern("effects/platform/heartmode_texture", player.heart_alpha or 0)
	
	local red_frames = Assets.getFrames("effects/platform/heartmode_texture_red")
	if red_frames and #red_frames > 0 then
		local frame = (math.floor(player.heart_surface_frame or 0) % #red_frames) + 1
		drawPattern(red_frames[frame], player.heart_lightning_alpha or 0)
	end
end

return ForegroundSlashSprite