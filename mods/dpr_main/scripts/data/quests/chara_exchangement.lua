---@class MyQuest : Quest
local MyQuest, super = Class(Quest, "chara_exchangement")

function MyQuest:init()
    super.init(self)
    self.name = "Exchange with Chara"
    self.description = {"Chara wants you to get them something from ",COLORS.yellow,"DirtWorld",COLORS.white,".\nThey'll give you something in return btw so do it."}
    self.progress_max = 2
end

function MyQuest:getDescription()
	if self:isCompleted() then
        if Game:getFlag("dirtquest", 0) == 5 then
            if Game:getFlag("ateapple", false) == false then
            return "You gave the apple to chara and got the sick-ass chara knife."
            else
                return "You got the apple eaten, but you still managed to get the knife."
            end
        else
        if Game:getFlag("ateapple", false) == false then
            return "You gave the apple to chara and got the sick-ass chara knife."
        else
            return {"You went and got the apple eaten. I hope you're proud of yourself...\n\n",COLORS.gray,"(unless...?)"}
        end
    end
        elseif self:getProgress() == 1 then
            return "You got an apple, now all you need to do is give it to Chara!."
	end
	return self.description
end

return MyQuest
