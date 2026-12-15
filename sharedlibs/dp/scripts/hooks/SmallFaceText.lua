---@class SmallFaceText : SmallFaceText
local SmallFaceText, super = HookSystem.hookScript(SmallFaceText)

function SmallFaceText:init(text, x, y, face, actor)
    super.init(self, text, x, y, face, actor)

    if self.sprite and actor then
        self.sprite:setScale(actor:getReactionPortraitSize())
    end
end

return SmallFaceText
