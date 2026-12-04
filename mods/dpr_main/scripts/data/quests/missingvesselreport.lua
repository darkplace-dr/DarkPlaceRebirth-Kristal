---@class MyQuest : Quest
local ZenoresQuest, super = Class(Quest, "missingvesselreport")

function ZenoresQuest:init()
    super.init(self)
    self.name = "Missing Vessel Report"
    self.description = "Zenore says that Kolt one of his friends went missing and he tells you to please find him."
    self.progress_max = 2
end

function ZenoresQuest:getDescription()
	if self:isCompleted() then
		return "You have found Kolt, Now return to Zenore he has something for you."
	elseif self:getProgress() == 1 then
		return "You now have a new hint to where Kolt is!"
	end
	return self.description
end

return ZenoresQuest
