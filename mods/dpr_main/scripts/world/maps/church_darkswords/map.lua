local map, super = Class(Map)

function map:init(world, data)
	super.init(self, world, data)
	self.world.can_open_menu = false
end

return map