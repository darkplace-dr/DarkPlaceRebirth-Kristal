local TowerOutskirtsBG, super = Class(Event)

function TowerOutskirtsBG:init(data)
    super.init(self, data)

    self.parallax_x = 0
    self.parallax_y = 0

    self.texture_cloud = Assets.getTexture("kristal/options_clouds3")

    self.timer = DTMULT

    self.spacing = 0
    
    self.spacing = 0.75

	local properties = data and data.properties or {}
	if properties["tower"] ~= false then
		self.twr = Rectangle(-20, -360, 80, SCREEN_HEIGHT*1.5)
		self:addChild(self.twr)
		self.twr:setColor(0, 0.5, 0.2)
	end
	self.floor_level = properties["floorlevel"] ~= false
	self.spawn_stars = properties["spawnstars"] ~= false
	self.stars_amt = properties["starsamt"] or 2
end

function TowerOutskirtsBG:postLoad()
	super.postLoad(self)
	if self.spawn_stars then
		local map_width, map_height = (Game.world.map.width * Game.world.map.tile_width) / 80, (Game.world.map.height * Game.world.map.tile_height) / 80
		for i = 0, math.floor(map_width) do
			for j = 0, math.floor(map_height) do
				for k = 1, self.stars_amt do
					Game.world:spawnObject(LightFairy(80+(80*i), 80+(80*j)), "objects_stars")
				end
			end
		end
	end
end

function TowerOutskirtsBG:draw()
    self.timer = self.timer + DTMULT/5

    Draw.setColor(1, 1, 1, 1)

    local parallax_x = Game.world.camera.x - SCREEN_WIDTH/2
    local parallax_y = Game.world.camera.y - SCREEN_HEIGHT/2

    for i = 1, 12 do

        if i == 5 then  
            super.draw(self)
        end
        
        local scale = 1/12 * i
        local c = i/12

        Draw.setColor(c, c, c)

        local gex = self.timer*2
        if i % 2 == 0 then gex = 0 end
		love.graphics.push()
		love.graphics.origin()
		if self.floor_level then
			Draw.drawWrapped(self.texture_cloud, true, false, ((self.timer - gex) - (parallax_x*0.1)) * i, self.y - (10*(i/self.spacing)) - 20 - ((parallax_y*0.1)*(i*0.1)), 0, scale, -scale)
		else
			Draw.drawWrapped(self.texture_cloud, true, false, ((self.timer - gex) - (parallax_x*0.1)) * i, self.y + (10*(i/self.spacing)) + 20 - ((parallax_y*0.1)*(i*0.1)), 0, scale, scale)
		end
		love.graphics.pop()
    end

end

return TowerOutskirtsBG
