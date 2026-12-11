-- World's most scuffed darktransition via cutscenes.

---@param cutscene WorldCutscene
return function(cutscene)
    local transition = Kristal.Stage:getObjects(LoadingDarkTransition)[1]
	if not transition then
        DTRANS = nil
		return
	end
	
    local markx,marky = Game.world.map:getMarker("landing")
    cutscene:after(function()
        DTRANS = nil
    end)

	if Game.world.music then
		Game.world.music:stop()
	end
    cutscene:detachCamera()
    Game.world.camera:setPosition(markx, marky)
    cutscene:detachFollowers()
    Kristal.hideBorder(1)
	
    local waiting = true
    local endData
    local noel
    transition.end_callback = function(trans, data)
        waiting = false
        endData = data
    end

    transition.layer = WORLD_LAYERS["top"]

    cutscene:wait(function() return not waiting end)
    for _, character in ipairs(endData) do
		local char = Game.world:getPartyCharacterInParty(character.party.id)
		local kx, ky = character.sprite_1:localToScreenPos(character.sprite_1.width / 2, 0)
		if char then
			if character.party.name == "Noel" then
				noel = character
				char:setSprite("brella")
			else
				char:setScreenPos(kx + 8, transition.final_y)
				char.visible = true
				char:setFacing("down")
			end
		end
    end
    cutscene:wait(0.2)
    cutscene:attachCamera()

    if Game:hasPartyMember("noel") then
        local noel_actor = Game.world:getCharacter("noel")
        local nx, ny = noel_actor:getScreenPos()

        noel_actor:setScreenPos(nx, -50)
        Assets.playSound("elecdoor_close", 2, 0.1)
        cutscene:wait(cutscene:slideTo(noel_actor, 578, 704, 4, "out-cubic"))

        --fuck it, its close enough
        cutscene:wait(0.2)
        Assets.playSound("wing")
        noel_actor:setFacing("down")
        noel_actor:resetSprite()
	end
	
    cutscene:interpolateFollowers()
    cutscene:attachFollowers()
	
	if Game.world.music then
		Game.world.music:play()
	end
    --[[local markx,marky = Game.world.map:getMarker("landing")
    cutscene:after(function()
        DTRANS = nil
    end)
    
    cutscene:detachCamera()
    Game.world.camera:setPosition(markx, marky)
    cutscene:detachFollowers()
    Kristal.hideBorder(1)
    local transition = LoadingDarkTransition(300, {
        resuming = true,
        character_data = DTRANS
    })
    transition = Kristal.Stage:getObjects(LoadingDarkTransition)[1]
    transition.resuming = true
    transition.character_data = DTRANS
    transition.layer = WORLD_LAYERS["top"]
    local waiting = true
    local endData
    transition.end_callback = function(trans, data)
        waiting = false
        endData = data
    end
    transition:setParent(Game.world)
    cutscene:wait(function() return not waiting end)
    for _, character in ipairs(endData) do
        local char = Game.world:getPartyCharacterInParty(character.party)
        local kx, ky = character.sprite_1:localToScreenPos(character.sprite_1.width / 2, 0)
        char:setScreenPos(kx + 8, transition.final_y)
        char.visible = true
        char:setFacing("down")
    end
    cutscene:wait(0.2)
    cutscene:attachCamera()
    cutscene:interpolateFollowers()
    cutscene:attachFollowers()]]
end