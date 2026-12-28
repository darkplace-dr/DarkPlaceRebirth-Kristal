local Zone, super = Class(Event, "collapsingstaircasezone")

function Zone:init(data)
    super.init(self, data)

    print("Collapsing Staircase Zone is here")
    print(data.width, data.height, self.layer)

    local properties = data.properties or {}

    self.frames = Assets.getFrames(properties.texture or "world/events/fallingtiles/fallingtiles")
end

function Zone:onAdd(parent)
	super.onAdd(self, parent)

	local dont_load = Game:getFlag("dontLoadFlashbackCollapsingTiles", false)
	if dont_load then
		self.solid = true
	else
		for x = 0, self.width-40, Game.world.map.tile_width do
			for y = 0, self.height-40, Game.world.map.tile_height do
				Game.world:spawnObject(CollapsingTile(self.x + x, self.y + y, self.frames, self), 0.4)
			end
		end
	end
end

return Zone