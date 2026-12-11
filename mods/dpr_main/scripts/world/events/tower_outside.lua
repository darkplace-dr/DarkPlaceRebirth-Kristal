local tower_outside, super = Class(Event)
function tower_outside:init(data)
    local map = Game.world.map
    map.onEnter = Utils.override(map.onEnter, function(orig, ...)
        orig(...)
        Game.world:addFX(ShaderFX("blue_glows"), "blue_glows")
    end)
    map.onExit = Utils.override(map.onExit, function(orig, ...)
        orig(...)
        Game.world:removeFX("blue_glows")
    end)
    super.init(self, data)
end
return tower_outside