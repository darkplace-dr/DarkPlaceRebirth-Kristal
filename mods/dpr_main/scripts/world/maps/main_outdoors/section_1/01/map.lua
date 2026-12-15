local Room1, super = Class(Map)

function Room1:init(world, data)
	super.init(self, world, data)
end

function Room1:load()
    super.load(self)
end

function Room1:onEnter()
    super.onEnter(self)
end

return Room1