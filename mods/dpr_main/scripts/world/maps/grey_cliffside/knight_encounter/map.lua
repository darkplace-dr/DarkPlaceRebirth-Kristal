local map, super = Class(Map)

function map:init(world, data)
	super.init(self, world, data)
	if Game:getFlag("flashbackCutsceneProgress", 0) == 1 then
		self.music = nil
	end
end

function map:onEnter()
	if Game:getFlag("flashbackCutsceneProgress", 0) == 0 then
		Game.world:startCutscene("knight_encounters.cliffside")
	end
end

return map