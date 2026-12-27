local map, super = Class(Map)

function map:onEnter()
	Game.world.camera:setNudge(0, 80)
	for _,v in ipairs(Game.stage:getObjects(Follower)) do
		v.follow_delay = FOLLOW_DELAY-0.1
	end
end

function map:onExit()
	Game.world.camera:setNudge(0, 0)
end

return map