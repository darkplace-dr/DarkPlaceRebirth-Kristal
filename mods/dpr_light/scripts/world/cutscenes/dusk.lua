return {
    ---@param cutscene WorldCutscene
    intro = function(cutscene, event, player)
        cutscene:wait(cutscene:fadeOut(0.1))
        cutscene:loadMap("light/dusk/dusk_tutorial")
        cutscene:detachFollowers()
        for _,follower in ipairs(Game.world.followers) do
            follower.x = -100
        end
        
        local player = Game.world.player
        
        if Game.party[1].id == "susie" then
            player:setSprite("kneel")
        elseif Game.party[1].id == "hero" then
            player:setSprite("landed_1")
        elseif Game.party[1].id == "jamm" then
            player:setSprite("landed_1")
        end
        -- if your character can be obtained at this point then feel free to add them
        
        cutscene:wait(cutscene:fadeIn(2))
        
        player:shake(2)
        Assets.playSound("wing")
        cutscene:wait(1.2)
        
        player:shake(2)
        Assets.playSound("wing")
        player:resetSprite()
        cutscene:wait(1.2)
        
        if Game.party[1].id == "susie" then
            cutscene:showNametag("Susie")
            cutscene:text("* The hell?[wait:10]\n* Why's it so dark...?", "sus_nervous", "susie")
            if #Game.party > 1 then
                cutscene:text("* I mean,[wait:5] we just left the dark world,[wait:5] didn't we?", "nervous", "susie")
                cutscene:hideNametag()
                cutscene:wait(1)
                player:setFacing("left")
                cutscene:showNametag("Susie")
                cutscene:text("* ...Guys?", "nervous", "susie")
                player:setFacing("right")
                cutscene:text("* I swear,[wait:5] this better not be some kinda prank...", "annoyed", "susie")
            else
                cutscene:text("* I mean,[wait:5] I just left the dark world,[wait:5] didn't I?", "nervous", "susie")
            end
            player:setFacing("up")
            cutscene:text("* Hold up,[wait:5] is that...", "suspicious", "susie")
            cutscene:hideNametag()
        elseif Game.party[1].id == "hero" then
            cutscene:showNametag("Hero")
            cutscene:text("* Isn't this supposed to be the light world???", "shocked", "hero")
            cutscene:text("* Why's it so...", "shocked", "hero")
            cutscene:hideNametag()
            if #Game.party > 1 then
                cutscene:wait(1)
                player:setFacing("up")
                cutscene:text("* ...And they left.[wait:10] I figured as much...", "annoyed", "hero")
                player:setFacing("down")
                cutscene:text("* You're still here at least,[wait:5] right?", "annoyed", "hero")
                cutscene:hideNametag()
                local choice = cutscene:choicer({ "Yes", "No" })
                cutscene:showNametag("Hero")
                if choice == 1 then
                    cutscene:text("* Good to know you haven't abandoned me.", "neutral_smile", "hero")
                    cutscene:text("* That doesn't make this any more comforting,[wait:5] though...", "neutral_smile", "hero")
                else
                    cutscene:text("* Now really isn't the time to be joking...", "neutral_smile", "hero")
                    cutscene:text("* Regardless,[wait:5] it's good to know you're still here.", "annoyed", "hero")
                end
            end
            cutscene:hideNametag()
            player:setFacing("left")
            cutscene:wait(0.4)
            player:setFacing("right")
            cutscene:wait(0.4)
            player:setFacing("up")
            cutscene:wait(1)
            cutscene:showNametag("Hero")
            cutscene:text("* ...Hold on...[wait:10]\n* That's not supposed to be there.", "suspicious", "hero")
            player:setFacing("down")
            cutscene:text("* Let's go see what's going on.", "neutral_closed", "hero")
            cutscene:hideNametag()
        elseif Game.party[1].id == "jamm" then
            cutscene:showNametag("Jamm")
            cutscene:text("* ...", "nervous", "jamm")
            cutscene:text("* Jeez,[wait:5] for a light world,[wait:5] it's really dark out...", "nervous_left", "jamm")
            if #Game.party > 1 then
                player:setFacing("up")
                cutscene:text("* Do you know if...", "nervous", "jamm")
                cutscene:text("* ...", "stern", "jamm")
                cutscene:text("* ...You can come out now.", "stern", "jamm")
                cutscene:hideNametag()
                player:setFacing("left")
                cutscene:wait(0.4)
                player:setFacing("right")
                cutscene:wait(0.4)
                player:setFacing("down")
                cutscene:showNametag("Jamm")
                cutscene:text("* ...Guess not.", "worried", "jamm")
            else
                cutscene:text("* Man,[wait:5] maybe Hero would know what's going on...", "worried", "jamm")
            end
            player:setFacing("up")
            cutscene:text("* ...", "nervous", "jamm")
            cutscene:text("* ...Hey,[wait:5] what's that over there?", "nervous", "jamm")
        end
    end,
    
    ---@param cutscene WorldCutscene
    first_fountain = function(cutscene, event, player)
        cutscene:wait(cutscene:panTo("camto"))
        
        cutscene:showNametag(Game.party[1]:getName())
        if Game.party[1].id == "susie" then
            cutscene:text("* What the...", "suspicious", "susie")
        elseif Game.party[1].id == "hero" then
            cutscene:text("* Is that...", "neutral_closed", "hero")
        elseif Game.party[1].id == "jamm" then
            cutscene:text("* Hold on...", "nervous", "jamm")
        end
        cutscene:hideNametag()
        
        cutscene:wait(cutscene:walkToSpeed(Game.world.player, 320, 320, 4, "up"))
        
        cutscene:showNametag(Game.party[1]:getName())
        if Game.party[1].id == "susie" then
            cutscene:text("* That's a dark fountain,[wait:5] isn't it?", "suspicious", "susie")
            cutscene:text("* But I'm in the...", "suspicious", "susie")
        elseif Game.party[1].id == "hero" then
            cutscene:text("* A dark fountain...[wait:10] in the light world?", "neutral_closed", "hero")
        elseif Game.party[1].id == "jamm" then
            cutscene:text("* I think Hero mentioned this thing before...", "nervous", "jamm")
            cutscene:text("* Something called a dark fountain,[wait:5] right?", "worried", "jamm")
        end
        cutscene:hideNametag()
        
        cutscene:alertParty(1, {
            play_sound = false,
            sprite = "effects/emote_ellipsis",
            animated = true,
            anim_speed = 1 / 3
        })
        
        cutscene:wait(1)
        
        cutscene:showNametag(Game.party[1]:getName())
        if Game.party[1].id == "susie" then
            cutscene:text("* So,[wait:5] uh,[wait:5] how did Kris do this again?", "suspicious", "susie")
            cutscene:text("* I think it was like...", "suspicious", "susie")
        elseif Game.party[1].id == "hero" then
            cutscene:text("* Well,[wait:5] it's a good starting point.", "annoyed", "hero")
            cutscene:text("* Do your thing.", "neutral_closed", "hero")
        elseif Game.party[1].id == "jamm" then
            cutscene:text("* Wait, how exactly am I meant to seal this?", "nervous", "jamm")
            cutscene:text("* Something to do with my soul,[wait:5] right?", "nervous_left", "jamm")
            cutscene:text("* Let me try something...", "concentrate", "jamm")
        end
        cutscene:hideNametag()

        Game.world.music:stop()

        local leader = Game.world.player
        local soul = Game.world:spawnObject(UsefountainSoul(leader.x, leader.y - leader.height + 10), "ui")
        local fountain = Game.world:getEvent("darkfountain")
        soul.color = Game:getPartyMember(Game.party[1].id).soul_color or {1,0,0}
        cutscene:playSound("great_shine")
        cutscene:wait(1)

        Game.world.music:play("deltarune/usefountain", 1)
        Game.world.music:setLooping(false)

        cutscene:wait(50/30)
        fountain.adjust = 1 -- fade out color
        Game.world.timer:tween(170/30, soul, {y = 160})
        --
            -- fade out the depth texture
            Game.world.timer:during(170/30, function()
                fountain.eyebody = fountain.eyebody - (fountain.eyebody * (1 - 0.98) * DTMULT)
            end)
        --]]
        cutscene:wait(170/30)
        fountain.adjust = 2 -- freeze in place and fade to white
        cutscene:wait(3)
        
        can_skip = false
        if skip_hint then skip_hint:remove() end
        cutscene:playSound("revival")
        soul:shine()


        local flash_parts = {}
        local flash_part_total = 12
        local flash_part_grow_factor = 0.5
        for i = 1, flash_part_total - 1 do
            -- width is 1px for better scaling
            local part = Rectangle(SCREEN_WIDTH / 2, 0, 1, SCREEN_HEIGHT)
            part:setOrigin(0.5, 0)
            part.layer = soul.layer - i
            part:setColor(1, 1, 1, -(i / flash_part_total))
            part.graphics.fade = flash_part_grow_factor / 16
            part.graphics.fade_to = math.huge
            part.scale_x = i*i * 2
            part.graphics.grow_x = flash_part_grow_factor*i * 2
            table.insert(flash_parts, part)
            Game.world:addChild(part)
        end

        local function fade(step, color)
            local rect = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
            rect:setParallax(0, 0)
            rect:setColor(color)
            rect.layer = soul.layer + 1
            rect.alpha = 0
            rect.graphics.fade = step
            rect.graphics.fade_to = 1
            Game.world:addChild(rect)
            cutscene:wait(1 / step / 30)
        end

        cutscene:wait(50/30)
        fade(0.02, {1, 1, 1})
        cutscene:wait(20/30)
        cutscene:wait(cutscene:fadeOut(100/30, {color = {0, 0, 0}}))
        cutscene:wait(1)
        
        Game:fountainLevelUp()
        cutscene:text("* (As you sealed the fountain,[wait:5] you felt yourself grow a little stronger.)")
        
        cutscene:loadMap("light/hometown/town_shelter", 320, 1560)
        cutscene:detachFollowers()
        for index,follower in ipairs(Game.world.followers) do
            if index == 1 then
                follower.x = 280
                follower.y = 1640
            elseif index == 2 then
                follower.x = 360
                follower.y = 1720
            else
                follower.x = 320
                follower.y = 1640
            end
            
            -- add more please
            if Game.party[index+1].id == "susie" then
                follower:setSprite("kneel")
            elseif Game.party[index+1].id == "hero" then
                follower:setSprite("fell")
            elseif Game.party[index+1].id == "jamm" then
                follower:setSprite("landed_1")
            end
        end
        Game.world.player:setFacing("up")
        cutscene:panTo("camto_first_fountain", 0.1)
        
        cutscene:wait(cutscene:fadeIn(1))
        
        -- each party leader has their own sub-cutscene here lol
        if Game.party[1].id == "susie" then
            cutscene:showNametag("Susie")
            cutscene:text("* There we go.", "closed_grin", "susie")
            if #Game.party > 1 then
                cutscene:text("* ...", "neutral", "susie")
                cutscene:hideNametag()
                
                local susie = Game.world.player
                
                susie:setSprite("turn_around")
                susie:shake(3)
                Assets.playSound("whip_crack_only")
                cutscene:wait(0.7)
                susie:setSprite("angry_down")
                susie:shake(3)
                Assets.playSound("sussurprise")
                
                cutscene:showNametag("Susie")
                cutscene:text("* And where the hell were you!?", "teeth", "susie")
                cutscene:hideNametag()
                
                for index,follower in ipairs(Game.world.followers) do
                    cutscene:resetSprite(follower)
                    follower:shake(2)
                    Assets.playSound("wing")
                    cutscene:wait(0.5)
                    cutscene:look(follower, "up")
                end
                
                if Game:hasPartyMember("jamm") then
                    cutscene:showNametag("Jamm")
                    cutscene:text("* Ugh,[wait:5] my head...", "ouch", "jamm")
                    cutscene:text("* Sorry,[wait:5] Susie.[wait:10]\n* We didn't mean to leave you there.", "worried", "jamm")
                end
                
                if Game:hasPartyMember("hero") then
                    cutscene:showNametag("Hero")
                    cutscene:text("* Something attacked us when we left the dark world.", "neutral_closed", "hero")
                elseif Game:hasPartyMember("jamm") then
                    cutscene:showNametag("Jamm")
                    cutscene:text("* There was something that attacked us back there.", "nervous", "jamm")
                end
                
                cutscene:resetSprite(susie)
                
                cutscene:showNametag("Susie")
                cutscene:text("* ...", "suspicious", "susie")
                cutscene:text("* Whatever.[wait:10]\n* Let's get moving.", "annoyed", "susie")
                cutscene:hideNametag()
            else
                cutscene:hideNametag()
            end
            
        elseif Game.party[1].id == "hero" then
            local hero = Game.world.player
            
            cutscene:showNametag("Hero")
            cutscene:text("* That's one part of the job done.", "annoyed", "hero")
            
            hero:setFacing("down")
            if #Game.party > 1 then
                cutscene:text("* You think that--", "neutral_closed", "hero")
                cutscene:text("* .[wait:5].[wait:5].[wait:5]Oh.[wait:10]\n* There you are.", "neutral_smile", "hero")
                cutscene:hideNametag()
                
                for index,follower in ipairs(Game.world.followers) do
                    cutscene:resetSprite(follower)
                    follower:shake(2)
                    Assets.playSound("wing")
                    cutscene:wait(0.5)
                    cutscene:look(follower, "up")
                end
                
                if Game:hasPartyMember("susie") then
                    cutscene:showNametag("Susie")
                    cutscene:text("* The hell even was that thing!?", "exhausted_smile", "susie")
                    cutscene:showNametag("Hero")
                    cutscene:text("* I have no idea what you're talking about,[wait:5] Susie...", "neutral_closed_b", "hero")
                    if Game:hasPartyMember("jamm") then
                        cutscene:showNametag("Jamm")
                        cutscene:text("* There was this thing that attacked us.", "ouch", "jamm")
                        cutscene:text("* I wasn't able to get a good look at it...", "worried", "jamm")
                    else
                        cutscene:showNametag("Susie")
                        cutscene:text("* There was something in there,[wait:5] and...", "exhausted_smile", "susie")
                        cutscene:text("* It happened,[wait:5] like,[wait:5] really fast...", "bangs_down", "susie")
                    end
                    cutscene:showNametag("Hero")
                    cutscene:text("* I see...", "nervous", "hero")
                elseif Game:hasPartyMember("jamm") then
                    cutscene:showNametag("Jamm")
                    cutscene:text("* Ugh,[wait:5] my head...", "ouch", "jamm")
                    cutscene:text("* Sorry,[wait:5] Hero.[wait:10]\n* Something attacked us in there.", "worried", "jamm")
                    cutscene:text("* I wasn't able to get a good look at it...", "worried_down", "jamm")
                    cutscene:showNametag("Hero")
                    cutscene:text("* I see...", "nervous", "hero")
                end
                
                cutscene:showNametag("Hero")
                cutscene:text("* ...We should get going.", "neutral_closed", "hero")
                cutscene:text("* We still have a lot of fountains to seal.", "neutral_closed", "hero")
            else
                cutscene:text("* You think that sealed wherever we were just in?", "neutral_closed", "hero")
                cutscene:text("* ...I mean,[wait:5] it had to seal something,[wait:5] right?", "neutral_smile", "hero")
            end
            cutscene:hideNametag()
            
        elseif Game.party[1].id == "jamm" then
            local jamm = Game.world.player
            
            cutscene:showNametag("Jamm")
            cutscene:text("* I guess that's how it's done.", "side_smile", "jamm")
            cutscene:text("* But... where did I just come from?", "neutral", "jamm")
            cutscene:hideNametag()
            
            jamm:setFacing("down")
            
            jamm:alert(1, {
                play_sound = false,
                sprite = "effects/emote_ellipsis",
                animated = true,
                anim_speed = 1 / 3
            })
            
            cutscene:wait(1)
            
            cutscene:showNametag("Jamm")
            if #Game.party > 1 then
                cutscene:text("* There you are![wait:10]\n* You okay?", "worried", "jamm")
                cutscene:hideNametag()
                
                for index,follower in ipairs(Game.world.followers) do
                    cutscene:resetSprite(follower)
                    follower:shake(2)
                    Assets.playSound("wing")
                    cutscene:wait(0.5)
                    cutscene:look(follower, "up")
                end
                
                if Game:hasPartyMember("susie") then
                    cutscene:showNametag("Susie")
                    cutscene:text("* The hell even was that thing!?", "exhausted_smile", "susie")
                    cutscene:showNametag("Jamm")
                    cutscene:text("* ...What[wait:5] \"thing,\"[wait:5] exactly?", "worried", "jamm")
                    cutscene:showNametag("Susie")
                    cutscene:text("* There was something in there,[wait:5] and...", "exhausted_smile", "susie")
                    cutscene:text("* It happened,[wait:5] like,[wait:5] really fast...", "bangs/down", "susie")
                    cutscene:showNametag("Jamm")
                    cutscene:text("* I see...", "nervous", "jamm")
                end
                cutscene:showNametag("Jamm")
                cutscene:text("* In any case,[wait:5] we came here for a reason,[wait:5] right?", "neutral", "jamm")
                cutscene:text("* Let's see what we can find.", "side_smile", "jamm")
            else
                cutscene:showNametag("Jamm")
                cutscene:text("* Well, I came here for a reason, right?", "neutral", "jamm")
                cutscene:text("* Let's see what I can find.", "side_smile", "jamm")
            end
            cutscene:hideNametag()
        end
        
        cutscene:interpolateFollowers()
        cutscene:attachFollowersImmediate()
        cutscene:wait(cutscene:attachCamera())
    end,
}
