local fountain_bg, super = Class(Event)
function fountain_bg:init(data)
    super.init(self, data)

    self.fountain = Sprite("world/bg/fountain_bg")
    self.fountain:play(0.2, true)
	self.fountain:setScale(2)
    self:addChild(self.fountain)

    self.parallax_x = 0
    self.parallax_y = 0.1

    self.texture_cloud = Assets.getTexture("kristal/options_clouds3")


    self.fountain.wrap_texture_y = true

    self.timer = DTMULT

    self.spacing = 0
    
    self.spacing = 0.75
end


function fountain_bg:spawnTower(i, intro)
    self.fountain.alpha = 0
    if i == 1 then
        self:tower_ph()
    elseif i == 2 then
        self:tower_ph_2()
    elseif i == 3 then
        self:tower_babel()
    elseif i == 4 then
        self:tower_dark()
    end
end

function fountain_bg:removeTower(i)
    if i == 1 then
        self:tower_ph_remove()
    elseif i == 2 then
        self:tower_ph_2_remove()
    elseif i == 3 then
        self:tower_babel_remove()
    elseif i == 4 then
        self:tower_dark_remove()
    end
end

function fountain_bg:draw()

    self.timer = self.timer + DTMULT/5

    Draw.setColor(1, 1, 1, 1)

    local parallax_x = Game.world.camera.x - SCREEN_WIDTH/2
    local parallax_y = self.floored or Game.world.camera.y - SCREEN_HEIGHT/2

    for i = 1, 12 do

        if i == 5 then  
            super.draw(self)
        end
        
        local scale = 1/12 * i
        local c = i/12

        Draw.setColor(c, c, c)

        local gex = self.timer*2
        if i % 2 == 0 then gex = 0 end
		love.graphics.push()
		love.graphics.origin()
		Draw.drawWrapped(self.texture_cloud, true, false, ((self.timer - gex) - (parallax_x*0.1)) * i, self.y + (10*(i/self.spacing)) + 20 - ((parallax_y*0.0125)*(i*0.1)), 0, scale, scale)
		love.graphics.pop()
    end

end

function fountain_bg:update()
    super.update(self)
    if self.fake_floor_intro then
        local b = 80
        if self.fake_floor_intro.y <= 80 then
            self.fake_floor_intro.y = self.fake_floor_intro.y + 40
        end
    end
end


function fountain_bg:tower_ph() -- Placeholder Tower: feel free to change
    self.spr = Sprite("world/maps/devroom/spacebg")
    Game.world:addChild(self.spr)

    self.spr.parallax_x = 0
    self.spr.parallax_y = 0
    self.spr.wrap_texture_x = true
    self.spr.wrap_texture_y = true
    self.spr.physics.speed_y = -1

    self.spr.layer = -2
    self.twr = Rectangle(-20, -360, 80, SCREEN_HEIGHT*1.5)
    self:addChild(self.twr)
    self.twr:setColor(1, 0, 0)
end

function fountain_bg:tower_ph_remove() -- Placeholder Tower
    self.spr:remove()
    self.twr:remove()
end

function fountain_bg:tower_ph_2() -- Placeholder Tower, Looks like cliffside because i dont have any ideas, feel free to change


    self.spr = Sprite("kristal/options_clouds2")
    Game.world:addChild(self.spr)
    self.spr:setScale(2)

    self.spr.parallax_x = 0
    self.spr.parallax_y = 0
    self.spr.wrap_texture_x = true
    self.spr.wrap_texture_y = true
    self.spr.physics.speed_y = -1
    
    self.spr.layer = -2

    self.twr = Rectangle(-20, -360, 80, SCREEN_HEIGHT*1.5)
    self:addChild(self.twr)
    self.twr:setColor(1, 1, 1)
    self.twr.rotation = 0.05

    Game.world:removeFX("blue_glows")

    local gray = love.graphics.newShader([[
        vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
        {
            vec4 texcolor = Texel(texture, texture_coords) * color;
            float gray = dot(texcolor.rgb, vec3(0.299, 0.587, 0.114));
            texcolor.rgb = vec3(gray);
            return texcolor;
        }
    ]])

    Game.world:addFX(ShaderFX(gray), "gray")

    Game.world:addFX(ShaderFX("glitch", {
        ["iTime"] = function() return Kristal.getTime() end,
        ["iResolution"] = {SCREEN_WIDTH, SCREEN_HEIGHT}
    }), "glitch")

end

function fountain_bg:tower_ph_2_remove() -- Placeholder Tower
    self.spr:remove()
    self.twr:remove()

    Game.world:removeFX("glitch")
    Game.world:removeFX("gray")
    Game.world:addFX(ShaderFX("blue_glows"), "blue_glows")
end


function fountain_bg:tower_babel() -- Placeholder Tower
    self.spr = Sprite("world/bg/twr_bab", 180, 100)
    Game.world:addChild(self.spr)

    self.spr.parallax_x = 0
    self.spr.parallax_y = 0
    self.spr.wrap_texture_x = true
    self.spr.wrap_texture_y = true
    self.spr.physics.speed_y = -1

    
    self.spr.layer = -2

    self.sprb = Sprite("world/bg/bab_bg", self.spr.x, self.spr.y - 50)
    Game.world:addChild(self.sprb)
    self.sprb.layer = -3
    self.sprb:setColor(0.5, 0.5, 0.5)
    self.sprb.physics.speed_y = -2
    self.sprb.wrap_texture_x = true
    self.sprb.wrap_texture_y = true
end

function fountain_bg:tower_babel_remove() -- Placeholder Tower
    self.spr:remove()
    self.sprb:remove()
end


function fountain_bg:tower_dark() -- Placeholder for final tower
    self.spr = Sprite("kristal/options_clouds1")
    Game.world:addChild(self.spr)

    self.spr.parallax_x = 0
    self.spr.parallax_y = 0
    self.spr.wrap_texture_x = true
    self.spr.wrap_texture_y = true
    self.spr.physics.speed_y = -1
    
    self.spr.layer = -2

    self.twr = Rectangle(-20, -360, 80, SCREEN_HEIGHT*1.5)
    self:addChild(self.twr)
    self.twr:setColor(0, 0.5, 0.2)

        
    self.spr2 = Sprite("kristal/options_moon", 300, 680)
    Game.world:addChild(self.spr2)
    self.spr2:setColor(0.2, 0.2, 0.2)
    self.spr2.physics.speed_y = -2


    for i = 1, 6 do
        Game.world:spawnObject(LightFairy(240, 400), "objects_stars")
    end

end

function fountain_bg:tower_dark_remove()
    self.spr:remove()
    self.spr2:remove()
    self.twr:remove()
end


return fountain_bg
