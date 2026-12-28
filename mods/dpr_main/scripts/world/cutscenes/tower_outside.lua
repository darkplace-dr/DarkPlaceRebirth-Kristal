return {
    ---@param cutscene WorldCutscene
    ---@param event Event
    glassbridge = function(cutscene, event)
        local Dlc = "dlc_acidlake"
        local hasDlc = Game:hasDLC(Dlc)

        if not hasDlc then
            local fun = Game:getFlag("FUN")
            local chance = MathUtils.randomInt(1,666)
            local probs = {66, 55, 44, 33, 22, 11}
            local flag = "abnormalGlassbridgeDLCVision"
            local seen = Game:getFlag(flag)

            for _,v in pairs(probs) do
                probs[v] = true
            end

            cutscene:text("* (Something is stopping you from going further)")

            local check = (fun >= 6 and fun < 21) and probs[chance] and not seen
            if check then
                cutscene:text("* (For some reason...[wait:5] just for a brief moment...)")
                cutscene:text("* (You though you saw a blue hoodied figure staring at you...)")
                Game:setFlag(flag, true)
            else
                cutscene:text("* (Are you missing the \"" .. Dlc .. "\" dlc?)")
            end

            return
        end

		if Assets.isLoading() then
			cutscene:text("* (It's probably best if you wait for reality to finish loading first.)")
			return
		end
		
        cutscene:text("* (Do you want to travel?)[wait:5]\n* (This may take a while...)")

        local c = cutscene:choicer({"Yes", "No"})
        if c == 2 then
            cutscene:text("* (You travelen't)")
            return
        end

        Game:swapIntoMod(Dlc, false, "main/entrance")
    end,

    ---@param cutscene WorldCutscene
    lazul = function(cutscene)
        local quest = Game:getFlag("package_quest")
        if quest and quest == 1 then
            cutscene:showNametag("Lazul", {color = {0, 0, 1, 1}})
            cutscene:text("[color:blue]* In case you forgot the bin code:[wait:5] The code is [color:yellow]00000000[color:blue].")
            cutscene:hideNametag()
        elseif quest and quest > 1 then
            cutscene:showNametag("Lazul", {color = {0, 0, 1, 1}})
            cutscene:text("[color:blue]* We have nothing to discuss.")
            cutscene:hideNametag()
        else
            cutscene:showNametag("Lazul", {color = {0, 0, 1, 1}})
            cutscene:text("[color:blue]* Hey![wait:5] Do you happen to be a delivery man?[wait:5] No?[wait:5] Good.")
            Game.inventory:addItem("diamond_package")
            Assets.playSound("item")
            cutscene:hideNametag()
            cutscene:text("* You were given the [color:yellow]Diamond Package[color:reset].")
            cutscene:text("* The [color:yellow]Diamond Package[color:reset] was added to your [color:yellow]KEY ITEMs[color:reset].")
            cutscene:showNametag("Lazul", {color = {0, 0, 1, 1}})
            cutscene:text("[color:blue]* Take that to the man who lives in the Warp Hub.[wait:5] Use the Warp Bin.")
            cutscene:text("[color:blue]* The code is [color:yellow]00000000[color:blue].")
            cutscene:hideNametag()
            Game:getQuest("a_special_delivery"):unlock()
            Game:setFlag("package_quest", 1)
        end
    end,
    
    ---@param cutscene WorldCutscene
    ---@param event Event
	start = function(cutscene, event)
        local hero = cutscene:getCharacter("hero")
	    Game.world.music:pause()
        hero:setFacing("down")
        hero:setSprite("fell")
        cutscene:wait(1)
        local ocean = Music("deltarune/ocean")
        ocean:play()
        cutscene:wait(5)
        cutscene:shakeCharacter(hero, 4, y)
        hero:setSprite("landed_2")
        Game.world:addChild(RippleEffect(hero.x, hero.y, 50, 240, 10));
        Assets.playSound("step1")
        cutscene:wait(4)
        cutscene:shakeCharacter(hero, 4, y)
        hero:setSprite("walk")
        Game.world:addChild(RippleEffect(hero.x, hero.y, 50, 240, 10));
        Assets.playSound("step2")
        cutscene:wait(4)
        ocean:stop()
        ocean:remove()
        Game.world.music:resume()
        Assets.playSound("ominous_cancel")
        Game:getQuest("wherethefuck"):unlock()
	end,

    ---@param cutscene WorldCutscene
    ---@param event Event
    trans = function(cutscene, event)
        if love.math.random(1, 100) <= 5 and Game:getFlag("egg_h", false) then
            cutscene:mapTransition("tower/hell/hell_egg", "spawn")
            -- default wait func waits for the fade animation to end. movement should be allowed slightly before that
            cutscene:wait(function () return Game.world.map.id == "tower/hell/hell_egg" end)
            local timeout = .5
            cutscene:during(function () timeout = timeout - DT end)
            -- prevent player from accidentally exiting the room
            cutscene:wait(function ()
                return Input.up("down") or (timeout <= 0)
            end)
        else
            cutscene:mapTransition("tower/hell/hell_3c", "entry")
			if Game.world.music:isPlaying() then
				local music_vol = Game.world.music.volume
				Game.world.music:fade(0, 10 / 30)
				cutscene:wait(function () return Game.world.map.id == "tower/hell/hell_3c" end)
				Game.world.music:stop()
				Game.world.music:play()
				Game.world.music:setVolume(music_vol)
			end
        end
    end,

    ---@param cutscene WorldCutscene
    ---@param event Event
    egg = function(cutscene, event)
        cutscene:text("* Well,[wait:5] there is a man here.")
        local item = "egg"
        if Game.inventory:addItem(item) then
                    if item.id == "egg" then
                        Assets.stopAndPlaySound("egg")
                    else
                        Assets.stopAndPlaySound("egg")
                    end
                    cutscene:text("* (You received an Egg.)")
                    Game:setFlag("egg_h", true)
            end
    end,
    tower_intro = function(cutscene, event)
        local p = Game.world.player
        local f = Game.world.followers
        p.noclip = true
		Assets.playSound("noise")
        p:setState("SLIDE")
		cutscene:detachFollowers()
		local follower_x, follower_y
		if f[1] then
			follower_x, follower_y = cutscene:getMarker("follower_1")
			f[1].sprite:setAnimation("slide")
			f[1].physics.speed_y = 12
			Game.world.timer:tween(0.5, f[1], {x = follower_x, y = follower_y}, "out-cubic")
		end
		if f[2] then
			follower_x, follower_y = cutscene:getMarker("follower_2")
			f[2].sprite:setAnimation("slide")
			f[2].physics.speed_y = 12
			Game.world.timer:tween(0.5, f[2], {x = follower_x, y = follower_y}, "out-cubic")
		end
		if f[3] then
			follower_x, follower_y = cutscene:getMarker("follower_3")
			f[3].sprite:setAnimation("slide")
			f[3].physics.speed_y = 8
			Game.world.timer:tween(0.5, f[3], {x = follower_x, y = follower_y}, "out-cubic")
		end
		Game.world.music:fade(0, 1.5)
        --Game.world.player.slide_state.slide_sound:stop()
        cutscene:wait(function () return (p.y >= 676) end)
        p:setState("SLIDE_FREE")
        Game.world:addFX(ShaderFX("blue_glows"), "blue_glows")
		cutscene:getEvent("filter"):remove()
        local sound = Game.world.player.slide_free_state.slide_sound
        Game.lock_movement = false

        Game.world.timer:tween(2, sound, {set_volume = 0}, "out-cubic")
        p.noclip = false

        local floor = Game.world.map:getTileLayer("fake_slide")
        floor.x = 0
        floor.physics.speed_y = -12
		if f[1] then
			f[1].physics.speed_y = 0
		end
		if f[2] then
			f[2].physics.speed_y = 0
		end
		if f[3] then
			f[3].physics.speed_y = 0
		end

        local fountain = cutscene:getEvent("fountain_bg")

        fountain.fake_floor_intro = floor
        fountain.fountain.physics.speed_y = -(3/2)
        fountain.layer = Game.world.player.layer - 1.5
        fountain.floored = 440

        
        Game.world.timer:tween(18.5, fountain, {spacing = 12}, "in-cubic")

        cutscene:wait(function ()
            sound:internal_updateSource()
            return (sound.set_volume <= 0.2)
        end)
		local follower_y
		Game.world.music:setVolume(1)
        Game.world.music:play("infinite_sanctuary")
        cutscene:wait(1)
		if f[1] then
			follower_y = f[1].y
			Game.world.timer:tween(0.75, f[1], {y = follower_y + 160, alpha = 0}, "linear")
		end
		if f[2] then
			follower_y = f[2].y
			Game.world.timer:tween(0.75, f[2], {y = follower_y + 160, alpha = 0}, "linear")
		end
		if f[3] then
			follower_y = f[3].y
			Game.world.timer:tween(0.75, f[3], {y = follower_y + 160, alpha = 0}, "linear")
		end
        sound:stop()

        cutscene:wait(function () return (Game.world.music:tell() >= 17) end)

        local cloud = Rectangle(0, 880, SCREEN_WIDTH, SCREEN_HEIGHT*1.5)
        Game.world:addChild(cloud)
        cloud:slideTo(0, 160, 0.5)
        cloud.layer = Game.world.player.layer - 1
        cloud:setColor(1, 1, 1)



        cutscene:wait(function () return (Game.world.music:tell() >= 19) end)

        fountain:spawnTower(1, true)
        
        
        fountain.spacing = 0.75
        Game.world.timer:tween(4.5, fountain, {spacing = 12}, "in-cubic")

        cloud:slideTo(0, -SCREEN_HEIGHT, 0.5)


        cutscene:wait(function () return (Game.world.music:tell() >= 20) end)
        cloud.y = 880
        cutscene:wait(function () return (Game.world.music:tell() >= 21.5) end)
        cloud:slideTo(0, 160, 0.5)
        

        cutscene:wait(function () return (Game.world.music:tell() >= 23.8) end)

        
        fountain:removeTower(1, true)
        fountain:spawnTower(2, true)

        
        fountain.spacing = 0.75
        Game.world.timer:tween(4, fountain, {spacing = 12}, "in-cubic")

        cloud:slideTo(0, -SCREEN_HEIGHT, 0.5)


        cutscene:wait(function () return (Game.world.music:tell() >= 24.5) end)
        cloud.y = 880
        cutscene:wait(function () return (Game.world.music:tell() >= 26) end)
        cloud:slideTo(0, 160, 0.5)


        cutscene:wait(function () return (Game.world.music:tell() >= 28.5) end)

        fountain:removeTower(2, true)
        fountain:spawnTower(3, true)

        fountain.spacing = 0.75
        Game.world.timer:tween(4, fountain, {spacing = 12}, "in-cubic")


        cloud:slideTo(0, -SCREEN_HEIGHT, 0.5)


        
        cutscene:wait(function () return (Game.world.music:tell() >= 30) end)
        cloud.y = 880
        cutscene:wait(function () return (Game.world.music:tell() >= 31) end)
        cloud:slideTo(0, 160, 0.5)


        cutscene:wait(function () return (Game.world.music:tell() >= 33.5) end)

        fountain:removeTower(3, true)
        fountain:spawnTower(4, true)

        fountain.spacing = 0.75
        Game.world.timer:tween(4, fountain, {spacing = 16}, "in-cubic")


        cloud:slideTo(0, -SCREEN_HEIGHT, 0.5)


        cutscene:wait(function () return (Game.world.music:tell() >= 36.8) end)
		Game.lock_movement = true
		p.noclip = true
		p.physics.speed_y = 8
        cutscene:fadeOut(1, {color = {1, 1, 1}})

        cutscene:wait(1)
        Game.world:removeFX("blue_glows")
        Game.world:loadMap("main_outdoors/section_1_landing", "spawn_slide")
		p:setFacing("down")
		cutscene:interpolateFollowers()
		cutscene:attachFollowers()
		p.noclip = false
		Game.lock_movement = false
        cutscene:fadeIn(0.5, {color = {1, 1, 1}})
    end,
}
