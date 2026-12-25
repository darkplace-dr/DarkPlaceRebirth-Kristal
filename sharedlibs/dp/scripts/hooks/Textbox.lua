---@class Textbox : Textbox
local Textbox, super = HookSystem.hookScript(Textbox)

function Textbox:init(x, y, width, height, default_font, default_font_size, battle_box)
    super.init(self, x, y, width, height, default_font, default_font_size, battle_box)

    self.do_ceroba_eye_twitch = false
    self.ceroba_eye_twitched = false
    self.ceroba_eye_twitch_timer = 0

    self.text:registerCommand("sweat", function(text, node, dry)
        local sweat = Sprite("face/pink/sweatdrop/sweatdrop", self.face.x, self.face.y)
        sweat:setScale(2)
        sweat:play(0.1, false)
        sweat.layer = self.face.layer + 0.01
        self:addChild(sweat)
    end)

    if not Game:getFlag("elysia_eye_x") then
        Game:setFlag("elysia_eye_x", 0)
        Game:setFlag("elysia_eye_y", 0)
        Game:setFlag("elysia_pupil_x", 0)
        Game:setFlag("elysia_pupil_y", 0)
    end
end

function Textbox:setText(text, callback)
    super.setText(self, text, callback)

    if self.actor and self.actor.id == "noel" and (MathUtils.randomInt(100) == 64) then
        for _, b in ipairs(self.text.nodes) do
            if b.character then
                b.character = Noel:crow_launguage(b.character)
            end
        end
        self.text.draw_every_frame = true
    end

    if self.actor and self.actor.id == "pink" then
        self.text.x = 2

        local tail_uses = { "wink", "concerned", "talk", "happy" }
        local tex = self.face.texture_path

        for _, name in ipairs(tail_uses) do
            if tex == "face/pink/" .. name .. "_1" then
                local tail = Sprite("face/pink/tail/tail", self.face.x, self.face.y)
                tail:setScale(2)
                tail:play(0.2)
                tail.layer = self.face.layer - 0.01
                self:addChild(tail)
            end
        end

        if tex == "face/pink/shocked_1" then
            self.face.x = 312
            self.face.y = -124
        end
    end
end

function Textbox:setActor(actor)
    self.noel = false

    super.setActor(self, actor)

    if self.actor and self.actor.name == "Noel" and self.actor.b_tog == 9 then
        self.noel = true
        self.next_time = self.actor.next_time or (os.date("%S") + self.actor:pickRandomDigit())
        function self:draw()
            super.draw(self)
        end
    end

    self.marcy = false

    if self.actor and self.actor.id == "marcy" and Game:getFlag("marcy_has_eyepatch", false) then
        self.marcy = Assets.getTexture("face/marcy/patch")
    end

    self.jamm = false

    if self.actor and self.actor.id == "jamm" and Game:getFlag("jamm_has_glasses", false) then
        self.jamm = Assets.getTexture("face/jamm/glasses_overlay")
    end

    if self.actor then
        self.face:setScale(self.actor:getDefaultPortraitSize())
    end

    if self.actor and self.actor.id == "elysia" then
        self.elysia = self:addChild(ElysiaPortrait(nil, self.face_x, self.face_y, nil, nil, "face/elysia"))
        self.elysia.textbox = self
        self.elysia.eye_x = Game:getFlag("elysia_eye_x", 0)
        self.elysia.eye_y = Game:getFlag("elysia_eye_y", 0)
        self.elysia.pupil_x = Game:getFlag("elysia_pupil_x", 0)
        self.elysia.pupil_y = Game:getFlag("elysia_pupil_y", 0)
    end
end

function Textbox:update()
    super.update(self)

    if self.do_ceroba_eye_twitch then
        if MathUtils.randomInt(31) == 1 and not self.ceroba_eye_twitched then
            self.face:setSprite("lostit_twitch")
            self.ceroba_eye_twitch_timer = 1
            self.ceroba_eye_twitched = true
        else
            self.ceroba_eye_twitch_timer = MathUtils.approach(self.ceroba_eye_twitch_timer, 0, 0.2 * DTMULT)
            if self.ceroba_eye_twitch_timer == 0 then
                self.face:setSprite("lostit")
                self.ceroba_eye_twitched = false
            end
        end
    end
end

function Textbox:setFace(face, ox, oy)
    super.setFace(self, face, ox, oy)

    if self.actor and self.actor.id == "elysia" then
        self.elysia:setFace(face)
    end

    local _, sy = self:localToScreenPos()
    if self.actor then
        self.face:play(self.actor:getPortraitPlaySpeed(face))
        if sy < SCREEN_HEIGHT / 2 then
            ox, oy = self.actor:getPortraitOffsetTop()
            self.face:setPosition(self.face.x + ox, self.face.y + oy)
        end
    end

    if self.actor and self.actor.id == "ceroba" and face == "lostit" then
        self.do_ceroba_eye_twitch = true
    end
end

function Textbox:draw()
    super.draw(self)

    if self.noel then
        local second = self.actor.second or (Kristal.getTime() + 0)

        if self.next_time <= second then
            self.next_time = self.actor.next_time or (self.actor:pickRandomDigit() + os.date("%S"))
            if self.next_time > 59 then
                self.next_time = self.actor.next_time or (self.next_time - 59)
            end
            self.blink = self.actor.blink or 0
        end

        if self.blink then
            Draw.setColor(1, 1, 1, 1)
            love.graphics.rectangle("fill", 30, 30, 34, 32) -- make this white
            Draw.setColor(0, 0, 0, 1)
            love.graphics.rectangle("fill", 32, 50, 10, 2)  -- make this black
            love.graphics.rectangle("fill", 46, 52, 18, 2)

            if self.blink >= 1 then
                self.blink = self.actor.blink or nil
            else
                self.blink = self.actor.blink or (self.blink + DTMULT)
            end
        end
    end

    if self.marcy then
        Draw.draw(self.marcy, 18, 10, 0, 2, 2)
    end

    if self.jamm then
        Draw.draw(self.jamm, -1, 3, 0, 2, 2)
    end
end

return Textbox
