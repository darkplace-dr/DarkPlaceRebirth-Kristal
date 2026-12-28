return {
	room = function(cutscene, event)
		local zenore = Game.world:getCharacter("zenore")
		local ceroba = cutscene:getCharacter("ceroba")
		local ddelta = cutscene:getCharacter("ddelta")
		cutscene:text("* Oh hi "..Game.party[1]:getName().."...", "neutral", "zenore")
		cutscene:text("* I... need some help with something, tell me if you want to help k'?", "neutral", "zenore")
		cutscene:text("* So what do you want to talk about?", "neutral", "zenore")
		local topic = cutscene:choicer({"You?", "Quest?", "why are you here", "Nothing"})
		if topic == 1 then
			if ceroba then
				cutscene:text("* Oh, uh... I know your most likely not MY Ceroba but...", "unhappy_side_look", "zenore")
				cutscene:text("* Just know Kanako is doing okay!", "neutral", "zenore")
			elseif ddelta then
				cutscene:text("* Oh, uh hi Ddelta...", "unhappy_side_look", "zenore")
				cutscene:text("* OH remember that one time the [color:red]SOUL[color:reset] swapped our souls and", "neutral_wink", "zenore")
				cutscene:text("* almost got you to kill a poor vessel... good times!", "neutral_wink", "zenore")
				cutscene:text("* WHAT DO YOU MEAN 'GOOD TIMES'!", "helpme", "ddelta")
			else
				cutscene:text("* Oh, uh... I dont really have much to talk about...", "unhappy_side_look", "zenore")
			end
		elseif topic == 2 then
			cutscene:text("* One of my friends went missing when i got here...", "unhappy_side_look", "zenore")
			cutscene:text("* Could... you please help me find them?", "annoyed_closed_eyes", "zenore")
			Game:setFlag("missingvesselreport_prog", 0)
			Game:setFlag("missingvesselreport_unlock", true)
			Game:getQuest("missingvesselreport"):unlock()
		elseif topic == 3 then
			cutscene:text("* Why am I here?", "annoyed_closed_eyes", "zenore")
			cutscene:text("* I... was traveling worlds...", "neutral", "zenore")
			cutscene:text("* When I found it here!", "neutral", "zenore")
			cutscene:text("* Its a cool place here lots to explore!", "neutral", "zenore")
		else
			cutscene:text("* Alright then... see ya", "neutral", "zenore")
		end
	end,
	bed = function(cutscene, event)
		local hero = Game.world:getCharacter("hero")
		local susie = Game.world:getCharacter("susie")
		cutscene:text("* It's Zenores bed.\nThe window at the end is emiting a quiet rain sound.")
		if hero and susie then
			cutscene:text("* Hey Zenore?", "neutral_closed", "hero")
			cutscene:text("* yeah?", "neutral", "zenore")
			cutscene:text("* Why is the window making rain noises?", "neutral_closed", "hero")
			cutscene:text("* it helps me sleep...", "annoyed_closed_eyes", "zenore")
			cutscene:text("* Isn't [color:#00FF00]Rals[color:reset] just so nice...", "unhappy_side_look", "zenore")
		elseif hero then
		cutscene:text("* Hey Zenore?", "neutral_closed", "hero")
		cutscene:text("* yeah?", "neutral", "zenore")
		cutscene:text("* Why is the window making rain noises?", "neutral_closed", "hero")
		cutscene:text("* it helps me sleep...", "annoyed_closed_eyes", "zenore")
		end
		
	end,
	table = function(cutscene, event)
		cutscene:text("* It's Zenores table.\nThere is a manual on it.")
		cutscene:text("* The manual feels more colorful than it should be.")
	end,
}
