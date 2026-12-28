---@class ElysiaPortrait : Sprite
---@overload fun(...) : ElysiaPortrait
local ElysiaPortrait, super = Class(Sprite)

function ElysiaPortrait:init(...)
    super.init(self, ...)

    self.head = Assets.getTexture("face/elysia/head/default")
    self.eye = Assets.getTexture("face/elysia/eye/neutral")
    self.pupil = Assets.getTexture("face/elysia/pupil/circle")

    self.layer = WORLD_LAYERS["above_textbox"]

    self.eye_x = 0
    self.eye_y = 0
    self.eye_tx = 0
    self.eye_ty = 0

    self.pupil_x = 0
    self.pupil_y = 0
    self.pupil_tx = 0
    self.pupil_ty = 0

    self.siner = 0
end

function ElysiaPortrait:draw()
    super.draw(self)

    Draw.setColor(1, 1, 1, 1)
    Draw.draw(self.head, -20, 0, 0, 2, 2)
    Draw.draw(self.eye, -20 + self.eye_x, 0 + self.eye_y + math.sin(self.siner/20), 0, 2, 2)
    Draw.draw(self.pupil, -20 + self.pupil_x, 0 + self.pupil_y + math.sin(self.siner/20), 0, 2, 2)
end

function ElysiaPortrait:setFace(face)
    -- When adding new expressions, put them into the __test.elysia cutscene, for ease of testing & portrait viewing
    if face == "neutral" then
        self.eye_tx = 10
        self.eye_ty = -2
        self.pupil_tx = 12
        self.pupil_ty = -3

        self.head = Assets.getTexture("face/elysia/head/default")
        self.eye = Assets.getTexture("face/elysia/eye/neutral")
        self.pupil = Assets.getTexture("face/elysia/pupil/circle")
    elseif face == "happy" then
        self.eye_tx = 8
        self.eye_ty = -4
        self.pupil_tx = 8
        self.pupil_ty = -4

        self.head = Assets.getTexture("face/elysia/head/default")
        self.eye = Assets.getTexture("face/elysia/eye/happy")
        self.pupil = Assets.getTexture("face/elysia/neutral")
    elseif face == "cheeky" then
        self.eye_tx = 12
        self.eye_ty = -6
        self.pupil_tx = 14
        self.pupil_ty = -7

        self.head = Assets.getTexture("face/elysia/head/default")
        self.eye = Assets.getTexture("face/elysia/eye/cheeky")
        self.pupil = Assets.getTexture("face/elysia/pupil/circle")
    elseif face == "angry" then
        self.eye_tx = 12
        self.eye_ty = 6
        self.pupil_tx = 14
        self.pupil_ty = 10

        self.head = Assets.getTexture("face/elysia/head/default")
        self.eye = Assets.getTexture("face/elysia/eye/angry")
        self.pupil = Assets.getTexture("face/elysia/pupil/circle")
    elseif face == "tearful" then
        self.eye_tx = 4
        self.eye_ty = 2
        self.pupil_tx = 4
        self.pupil_ty = 2

        self.head = Assets.getTexture("face/elysia/head/default")
        self.eye = Assets.getTexture("face/elysia/eye/tearful")
        self.pupil = Assets.getTexture("face/elysia/pupil/big")
    elseif face == "shocked" then
        self.eye_tx = 6
        self.eye_ty = 2
        self.pupil_tx = 10
        self.pupil_ty = 6

        self.head = Assets.getTexture("face/elysia/head/default")
        self.eye = Assets.getTexture("face/elysia/eye/shocked")
        self.pupil = Assets.getTexture("face/elysia/pupil/small")
    end
end

function ElysiaPortrait:update()
    self.siner = self.siner + 1 * DTMULT

    self.eye_x = Utils.ease(self.eye_x, self.eye_tx, 0.5, "in-cubic")
    self.eye_y = Utils.ease(self.eye_y, self.eye_ty, 0.5, "in-cubic")
    self.pupil_x = Utils.ease(self.pupil_x, self.pupil_tx, 0.5, "in-cubic")
    self.pupil_y = Utils.ease(self.pupil_y, self.pupil_ty, 0.5, "in-cubic")

    Game:setFlag("elysia_eye_x", self.eye_x)
    Game:setFlag("elysia_eye_y", self.eye_y)
    Game:setFlag("elysia_pupil_x", self.pupil_x)
    Game:setFlag("elysia_pupil_y", self.pupil_y)
end

return ElysiaPortrait