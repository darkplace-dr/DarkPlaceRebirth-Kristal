---@class darkness_back : Event
local darkness_back, super = Class(Event)

function darkness_back:init(x, y, shape)
    super.init(self, x, y, shape)
    self.x = self.x - 40
    self.y = self.y - 40
    self.fposx = 55
    self.fposy = 55
    self.posx = 0
    self.posy = 0
    self.size = 20
    self.holeheight = 30
    self.extrasize = 20
    self.extrabigsize = 40
    self.extrabigsizeoffset = 1
    self.lerp = 0.9
    self.lerpouter = 0.5
    self:setScale(1)
    self.siner = 0
    self.opacity = 1
    self.falsex = Game.world.player.x --These are for lerping the masks
    self.falsey = Game.world.player.y
    self.falsexx = self.falsex --Same as above, but for outer circles
    self.falseyy = self.falsey
    self.player = true
    self.goddamnitworkplease = 0
    self.canvas = love.graphics.newCanvas(SCREEN_WIDTH*3, SCREEN_HEIGHT*3)
    self.shortdelay = 0
    self:setLayer((self:getLayer())+1)
end


function darkness_back:update()
    super.update(self)
    if self.goddamnitworkplease == 0 and self.shortdelay == 1 then
    if self.player == true then
local fx = self:addFX(MaskFX(function()
    love.graphics.circle("fill", self.falsex+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320), self.falsey+(math.sin(self.siner * 1.7) * 12 - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline+self.extrabigsize)+(math.sin(self.siner * 2.3 + self.extrabigsizeoffset) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320), self.falseyy+(math.sin(self.siner * 1.7) * 12 + self.posy - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320), self.falseyy+(math.sin(self.siner * 1.7) * 12 - self.posy - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320)+(self.posx/1.1), self.falseyy+(math.sin(self.siner * 1.7) * 12 + (self.posy/1.1) - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320)-(self.posx/1.1), self.falseyy+(math.sin(self.siner * 1.7) * 12 - (self.posy/1.1) - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320)+self.posx, self.falseyy+(math.sin(self.siner * 1.7) * 12 - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320)-self.posx, self.falseyy+(math.sin(self.siner * 1.7) * 12 - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320)+(self.posx/1.1), self.falseyy+(math.sin(self.siner * 1.7) * 12 - (self.posy/1.1) - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
    love.graphics.circle("fill", self.falsexx+(math.sin(self.siner * 1) * 15) -(Game.world.camera.x - 320)-(self.posx/1.1), self.falseyy+(math.sin(self.siner * 1.7) * 12 + (self.posy/1.1) - self.holeheight)-(Game.world.camera.y - 240)-15, (self.size-self.outline)+(math.sin(self.siner * 2.3) * 10 + self.extrasize))
end))
fx.inverted = true
end
self.goddamnitworkplease = 1
    end
    self.shortdelay = 1
    self.siner = self.siner + DT
    self.posy = self.fposy - (math.sin(self.siner * 1.7) * 5)
    self.posx = self.fposx - (math.sin(self.siner * 1.7) * 5)
    self.falsex = Utils.lerp(self.falsex, Game.world.player.x, self.lerp)
    self.falsey = Utils.lerp(self.falsey, Game.world.player.y, self.lerp)
    self.falsexx = Utils.lerp(self.falsexx, Game.world.player.x, self.lerpouter)
    self.falseyy = Utils.lerp(self.falseyy, Game.world.player.y, self.lerpouter)
    if Game.instantshow == false then
        
        if Game.show ~= true then
            if self.opacity < 0 then
                self.opacity = 0
            end
        self.opacity = self.opacity + DT*2
        else
            if self.opacity > 1 then
                self.opacity = 1
            
            end
            self.opacity = self.opacity - DT*2
        end
    elseif Game.instantshow == true then
        if Game.show ~= true then
            self.opacity = 1
        else
            self.opacity = 0
        end
    end
end

function darkness_back:draw()
    super.draw(self)
    Draw.pushCanvas(self.canvas)
    love.graphics.clear()
    love.graphics.translate(0, -40)
--love.graphics.push()
    self.circlex = 0
    self.circley = 0
    -- First, draw the base
    -- Then draw the pinwheel, spinning
Draw:setColor(1, 1, 1)
    self.circlex = 0
    self.circley = 0
    for i=1,self.height/40 do
        for i=1,self.width/40+1 do
            self.siner = self.siner - i
            self.siner = self.siner - self.circley/2
            love.graphics.setColor(1, 1, 1)
            love.graphics.circle("fill", (math.sin(self.siner * 1.5) * 10 + 20)+self.circlex+40, (math.sin(self.siner * 1.5) * 10 + 20)+self.circley*40+80, 35+self.outline)
            self.siner = self.siner + i
            self.siner = self.siner + self.circley/2
            self.circlex = self.circlex + 40
        end
        self.circlex = 0
        self.circley = self.circley+1

    end
    
    Draw.popCanvas() -- Revert current canvas back to before
love.graphics.draw(self.canvas) -- Draw the canvas


end


return darkness_back
