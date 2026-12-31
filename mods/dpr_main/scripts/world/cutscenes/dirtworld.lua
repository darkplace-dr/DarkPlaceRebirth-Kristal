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
	Assets.playSound("closet_impact")
	cutscene:shakeCamera(0,16,1)
	end
end,
apple = function(cutscene, event)
	if Game:getFlag("dirtquest", 0) >= 3 then
	cutscene:text("* Alas, the apple is long gone.")
	else
		if  Game:getFlag("FUN", 0) < 50 then
		cutscene:text("* It's a juicy, red apple.")
		else
		cutscene:text("* It's a tangy, green apple.")
		end
		cutscene:text("* Pick it up?")
		local choice = cutscene:choicer({ "Pick it up", "Do not" })
		if choice == 1 then
			Game:setFlag("dirtquest", 3)
			cutscene:text("* You pick the apple up.")
			event:setSprite("appedestal_1")
			Assets.playSound("item")
			if  Game:getFlag("FUN", 0) < 50 then
				Game.inventory:addItem("good_apple")
			cutscene:text("* [color:yellow]R.Apple[color:reset] was added to your key items.")
			else
				Game.inventory:addItem("evil_apple")
			cutscene:text("* [color:yellow]G.Apple[color:reset] was added to your key items.")
			end
			Assets.playSound("noise")
			event:setAnimation("grey")
			cutscene:wait(0.2)
			Assets.playSound("paper_surf")
			Game:getQuest("chara_exchangement"):setProgress(1)
		else
			cutscene:text("* You leave the apple alone.")
		end
	end
end

}
return dirtworld
