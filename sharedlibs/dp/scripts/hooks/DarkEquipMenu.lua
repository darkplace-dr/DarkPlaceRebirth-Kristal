---@class DarkEquipMenu : DarkEquipMenu
local DarkEquipMenu, super = HookSystem.hookScript(DarkEquipMenu)

function DarkEquipMenu:init()
    super.init(self)

    self.heart_sprite = Assets.getTexture("player/"..Game:getSoulPartyMember():getSoulFacing().."/heart")
end

function DarkEquipMenu:update()


    local party = self.party:getSelected()

    local og_slot = self.selected_slot

        if party.id == "noel" and Input.pressed("confirm") and self.state == "SLOTS" then
            self.state = "ITEMS"

            self.ui_select:stop()
            self.ui_select:play()

            self:updateDescription()
            Input.clear("confirm")
        end

        if og_slot == 4 then
            self.ui_move:setVolume(0)
        else
            self.ui_move:setVolume(1)
        end

    super.update(self)

    if party.id == "noel" and self.state == "SLOTS" then

        self.selected_slot = og_slot

        local old_selected = self.selected_slot
        if Input.pressed("up") then
            self.selected_slot = self.selected_slot - 1
        end
        if Input.pressed("down") then
            self.selected_slot = self.selected_slot + 1
        end
        self.selected_slot = (self.selected_slot - 1) % 4 + 1
        if old_selected ~= self.selected_slot then
            --self.ui_move:stop()
            --self.ui_move:play()
            self:updateDescription()
        end
    end
end

function DarkEquipMenu:drawEquipped()
    super.drawEquipped(self)

    local party = self.party:getSelected()
    if party.id == "noel" then
        local b, r = 261, (3 * 30)

        item = party:getArmor(3)

        --194
        Draw.setColor(0, 0, 0)
        love.graphics.rectangle("fill", 248, 100, 301, 18)

        if self.state ~= "SLOTS" or self.selected_slot ~= 4 then
            
            love.graphics.print("[3]", 218, r)
            
            love.graphics.print("[3]", 216, r - 2)
            love.graphics.print("[3]", 220, r - 2)
            Draw.setColor(1, 1, 1)
            love.graphics.print("[3]", 218, r - 2)
        end

        if item then
            Draw.setColor(1, 1, 1)
            if item:getEquipIcon() and Assets.getTexture(item:getEquipIcon()) then
                Draw.draw(Assets.getTexture(item:getEquipIcon()), b, r, 0, 2, 2)
            end
            love.graphics.print(item:getName(), b + 22, r - 6)
        else
            Draw.setColor(PALETTE["world_dark_gray"])
            love.graphics.print("(Nothing)", b + 22, r - 6)
        end

    end

end


return DarkEquipMenu