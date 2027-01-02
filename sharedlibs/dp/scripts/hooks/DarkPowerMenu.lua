---@class DarkPowerMenu : DarkPowerMenu
local DarkPowerMenu, super = HookSystem.hookScript(DarkPowerMenu)

function DarkPowerMenu:init()
    super.init(self)

    self.heart_sprite = Assets.getTexture("player/"..Game:getSoulPartyMember():getSoulFacing().."/heart")
end

function DarkPowerMenu:drawChar()
    local party = self.party:getSelected()
    Draw.setColor(PALETTE["world_text"])
    if party.HATEFUL then
        Draw.setColor(0.5, 0, 0, 1)
    end
    love.graphics.print(party:getName(), 48, -7)
    Draw.setColor(PALETTE["world_text"])
    love.graphics.print(party:getTitle(), 238, -7)
end

function DarkPowerMenu:drawStats()
    local party = self.party:getSelected()
    Draw.setColor(1, 1, 1, 1)
    Draw.draw(self.stat_icons[ "attack"], -8, 124, 0, 2, 2)
    Draw.draw(self.stat_icons["defense"], -8, 149, 0, 2, 2)
    Draw.draw(self.stat_icons[  "magic"], -8, 174, 0, 2, 2)
    love.graphics.print( "Attack:", 18, 118)
    love.graphics.print("Defense:", 18, 143)
    love.graphics.print(  "Magic:", 18, 168)
    local stats = party:getStats()
    love.graphics.print(stats[ "attack"], 148, 118)
    love.graphics.print(stats["defense"], 148, 143)
    love.graphics.print(stats[  "magic"], 148, 168)
    if party.HATEFUL then
        for i = 1, 2 do
            local x, y = 18, 168 + (i * 25)
            love.graphics.setFont(self.font)
            Draw.setColor(PALETTE["world_text"])
            love.graphics.push()
            if not party:drawPowerStat(i, x, y, self) then
                Draw.setColor(PALETTE["world_dark_gray"])
                love.graphics.print("???", x, y)
            end
            love.graphics.pop()
        end
        love.graphics.push()
        Draw.setColor(0.5, 0, 0, 1)
        local x, y = 18, 243
        local icon = Assets.getTexture("ui/menu/icon/demon")    -- temporary, will make fitting one later
        Draw.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.setFont(self.font)
        love.graphics.print("HATE", x, y)
        love.graphics.print(party.HATE, x+130, y)
        love.graphics.pop()
    else
        for i = 1, 3 do
            local x, y = 18, 168 + (i * 25)
            love.graphics.setFont(self.font)
            Draw.setColor(PALETTE["world_text"])
            love.graphics.push()
            if not party:drawPowerStat(i, x, y, self) then
                Draw.setColor(PALETTE["world_dark_gray"])
                love.graphics.print("???", x, y)
            end
            love.graphics.pop()
        end
    end
end

return DarkPowerMenu
