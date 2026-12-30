---@type table<string,fun(cutscene:WorldCutscene, event?: Event|NPC)>
local dirtworld = {
    -- The inclusion of the below line tells the language server that the first parameter of the cutscene is `WorldCutscene`.
    -- This allows it to fetch us useful documentation that shows all of the available cutscene functions while writing our cutscenes!

    ---@param cutscene WorldCutscene
wall = function(cutscene, event)
	if Game:getFlag("dirtquest", 0) == 0 then
	cutscene:text("* A conveniently-placed tower is blocking you from going further")
	end
	if Game:getFlag("dirtquest", 0) == 1 then
	cutscene:text("* A conveniently-placed tower is blocking you from going further")
	cutscene:text("* ...Oh! It seems there's a secret passage in the wall!")
	Game:setFlag("dirtquest", 2)
	event:setSprite("dirtwall_2")
	event.solid = false
	event.hitbox = {0, 0, 0, 0}
	end
end

}
return dirtworld
