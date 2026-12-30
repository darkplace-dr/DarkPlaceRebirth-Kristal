local Knight, super = Class(EnemyBattler)

function Knight:init()
    super.init(self)

    self.name = "Roaring Knight"
    self:setActor("roaring_knight")
    self:setSprite("battle/idle")

    self.max_health = 7300
    self.health = 7300
    self.attack = 40
    self.defense = 0
    self.money = 0

    self.experience = 0

    self.spare_points = 0

    self.waves = {
    }

    self.dialogue = {
    }

    self.check = "AT ??? DF ???\n* Weilder of the Blackened Knife.\n* Dueling the heroes strife by strife."

    self.text = {
        "",
    }
    self.low_health_text = ""

    self.resistances = {
    }

    self:registerAct("HoldBreath")

    self.state = 0
    self.siner = 0
    self.siner2 = 0
    self.aetimer = 0
    self.shift_x, self.shift_y = self:getRelativePos()
    self.hurttimer = 0
    self.stronghurtanim = false

    self.difficulty = 0
    self.myattackchoice = 0
    self.turn = 0
    self.phase = 1
    self.phaseturn = 0
    self.phase4turn = 0

    self.check_count = 0
    self.holdbreathcount = 0
    self.sactcount = 0
    self.ractcount = 0
    self.nactcount = 0

    self.damagereduction = 0.04      -- default stat according to the code.
    self.damagereductiontimer = 0
    self.damagereductiontimermax = 1

    self.chargeupcon = 0
    self.chargeuptimer = 0

    self.downmessage = {}
    for i = 1, #Game.battle.party do
        table.insert(self.downmessage, false)
    end

    self.float_y = 0
end

function Knight:onAct(battler, name)
    if name == "Standard" then --X-Action
       return "* "
    end

    -- If the act is none of the above, run the base onAct function
    -- (this handles the Check act)
    return super.onAct(self, battler, name)
end

function Knight:update()
    -- has to do this hacky BS so the afterimages layered correctly.
    local x, y = self:getRelativePos()
    if not TableUtils.contains({"TRANSITION", "INTRO"}, Game.battle.state) then
        if TableUtils.contains({0, 3}, self.state) then
            self:drawAfterImages(x, self.float_y)
        end
    end

    super.update(self)

    if Game.battle.soul and self.holdbreathcount > 0 then
        Game.battle.soul.speed = 5
    end

    -- When "damagereductiontimer == 1", the enemy name changes from "" to "Knight" and their damagereduction stat is set to 0.2 (despite debug message saying 0.8 in DR lol).
    -- The existence of this if statement likely implies that the fight was originally going to start off with the default stats in init(), but was later changed so that the updated stats would be set on the first frame of the fight.
    -- If you want to see the original name and damage reduction stat, set the "damagereductiontimermax" variable to 750 in init().

    local old_dmgreductiont = self.damagereductiontimer
    self.damagereductiontimer = self.damagereductiontimer + DTMULT
    if old_dmgreductiont < self.damagereductiontimermax and self.damagereductiontimer >= self.damagereductiontimermax then
        if self.phaseturn == 1 and self.phase == 1 then
            self.phaseturn = 1
            self.myattackchoice = 2
            self.difficulty = 0
        end

        self.damagereduction = 0.2

        self.blocking = false
    end

    if self.chargeupcon == 1 then
        local old_chargeup = self.chargeuptimer
        self.chargeuptimer = self.chargeuptimer + DTMULT

        if old_chargeup < 1 and self.chargeuptimer >= 1 then
            Assets.playSound("knight/powerup_white")
        end

        if old_chargeup < 60 and self.chargeuptimer >= 60 then
            Game.battle:endWaves()
        end
    end

    self.siner = self.siner + (1/5) * DTMULT
end

function Knight:getAttackDamage(damage, battler, points)
    local dmg = super.getAttackDamage(self, damage, battler, points)
    dmg = math.ceil(dmg * self.damagereduction)
    if battler.chara.id == "kris" then
        if #Game.battle:getActiveParty() == 1 then
            dmg = dmg * 2
        elseif #Game.battle:getActiveParty() == 2 then
            -- okay bro
            dmg = dmg * 1
        else
            dmg = MathUtils.round(dmg * 0.5)
        end
        -- potential alt method?
        --[[local defeated_party = #Game.battle.party - #Game.battle:getActiveParty()
        if defeated_party >= 2 then
            dmg = dmg * 2
        elseif defeated_party == 1 then
            -- okay bro
            dmg = dmg * 1
        else
            dmg = MathUtils.round(dmg * 0.5)
        end]]
    end
    return dmg
end

function Knight:onHurt(damage, battler)
    if damage >= 100 then
        Assets.playSound("knight/hurtb")
        self.state = 3
        self.hurttimer = 30
        self.stronghurtanim = true
    end

    self:getActiveSprite():shake(9, 0, 0.5, 2 / 30, true)
end

function Knight:onHurtEnd()
    self:getActiveSprite():stopShake()
    self.state = 0
end

function Knight:drawAfterImages(x, y)
    local old_aet = self.aetimer
    self.aetimer = self.aetimer + DTMULT
    local old_modu = old_aet % 4
    local modu = self.aetimer % 4

    if (modu < old_modu) and (self.alpha ~= 0 and self.visible) and self.chargeupcon == 0 then
        if self.state == 0 then --and #Game.stage:getObjects(KnightRoaring2()) == 0 then
            local afterimage = SpriteAfterImage(self.sprite:getTexture(), x + self:getActiveSprite().graphics.shake_x, y, 0.6, 0.02)
            afterimage:setSpeed(2, 0)
            afterimage:setScale(self.scale_x, self.scale_y)
            afterimage:setOriginExact(7, 23)
            afterimage:setLayer(self.sprite.parent.layer - 1)
            self.parent:addChild(afterimage)
        end

        if self.state == 3 then
            local spr = ((self.hurttimer % 2) == 0 or self.stronghurtanim == false) and "world/npcs/roaringknight/battle/idle" or "world/npcs/roaringknight/battle/ball_transition_8"

            local afterimage = SpriteAfterImage(spr, x + self:getActiveSprite().graphics.shake_x, y, 0.6, 0.02)

            if (self.hurttimer % 2) == 0 or self.stronghurtanim == false then
                afterimage:setOriginExact(7, 23)
            else
                afterimage:setOriginExact(0, 0)
            end

            afterimage:setSpeed(2, 0)
            afterimage:setScale(self.scale_x, self.scale_y)
            afterimage:setLayer(self.sprite.parent.layer - 1)
            self.parent:addChild(afterimage)
        end
    end
end

function Knight:drawSelf()
    super.drawSelf(self)

    local x, y = self:getRelativePos()
    if not TableUtils.contains({"TRANSITION", "INTRO"}, Game.battle.state) then
        self.sprite.alpha = 0

        --if #Game.stage:getObjects(KnightRoaring2) == 0 then
        if (self.alpha ~= 0 and self.visible) then
            self.siner2 = self.siner2 + DTMULT
        end

        --[[if #Game.stage:getObjects(KnightSwordTunnelAnim) > 0 then
            return
        end]]

        if self.chargeupcon == 2 then
            local old_chargeupt = self.chargeuptimer
            self.chargeuptimer = self.chargeuptimer + DTMULT

			local last_shader = love.graphics.getShader()
			local shader = Kristal.Shaders["AddColor"]
			love.graphics.setShader(shader)
			shader:send("inputcolor", COLORS.white)
			shader:send("amount", ((10 - self.chargeuptimer) / 10))

            Draw.draw(Assets.getTexture("world/npcs/roaringknight/battle/idle"), x, y, self.rotation, self.scale_x, self.scale_y, 7, 23)

            shader:send("amount", 1)
			love.graphics.setShader(last_shader)

            if old_chargeupt < 10 and self.chargeuptimer >= 10 then
                self.chargeupcon = 3
                self.alpha = 0
            end

            return
        end

        if TableUtils.contains({0, 3}, self.state) then
            y = y + (math.cos(self.siner2 / 8) * 8)
            self.float_y = y
        end

        if self.state == 3 and self.hurttimer >= 0 then
            local old_hurtt = self.hurttimer
            self.hurttimer = self.hurttimer - DTMULT

            if self.haveusedroaring == true and self.end_cutscene_version == 0 and self.health <= (self.max_health * 0.8) and endcon ~= 1 then
                -- with (obj_spellphase)
                -- {
                --     scr_attackphase();

                --     with (spellwriter)
                --         instance_destroy();

                --     with (obj_face)
                --         instance_destroy();

                --     instance_destroy();
                -- }

                self.end_cutscene_version = 1
                self.endcon = 1
                Game.battle.music:stop()
                Game.battle:shakeCamera(30, 8, 2)

                self.stronghurtanim = true
                self.hurttimer = 999

                Assets.playSound("knight/hurt", 0.8, 1)
                Assets.playSound("knight/hurt", 0.8, 0.7)
                Assets.playSound("knight/hurt", 0.8, 1.3)
            end

            if self.end_cutscene_version == 1 then
                if (self.hurttimer % 3) == 0 or self.stronghurtanim == false then
                    Draw.draw(Assets.getTexture("world/npcs/roaringknight/battle/idle"), x + self:getActiveSprite().graphics.shake_x, y, 0, 2, 2, 7, 23)
                else
                    Draw.draw(Assets.getTexture("world/npcs/roaringknight/battle/ball_transition_8"), x + self:getActiveSprite().graphics.shake_x, y, 0, 2, 2, 0, 0)
                end
            elseif (self.hurttimer % 2) == 0 or self.stronghurtanim == false then
                Draw.draw(Assets.getTexture("world/npcs/roaringknight/battle/idle"), x + self:getActiveSprite().graphics.shake_x, y, 0, 2, 2, 7, 23)
            else
                Draw.draw(Assets.getTexture("world/npcs/roaringknight/battle/ball_transition_8"), x + self:getActiveSprite().graphics.shake_x, y, 0, 2, 2, 0, 0)
            end

            if (old_hurtt < 29 and self.hurttimer >= 29) and self.stronghurtanim == true and self.end_cutscene_version == 0 then
                Assets.playSound("knight/hurtb")
            end

            if old_hurtt < 15 and self.hurttimer >= 15 then
                self.stronghurtanim = false
            end
        end

        if self.end_cutscene_version == 1 then
            self.stronghurtanim = true
            self.state = 3
            self.shakex = 0
        end

        if self.state == 0 then
            Draw.draw(Assets.getTexture(self.sprite.texture_path), x + self:getActiveSprite().graphics.shake_x, y, self.rotation, self.scale_x, self.scale_y, 7, 23)
        end

        if self.chargeupcon == 1 then
			local last_shader = love.graphics.getShader()
			local shader = Kristal.Shaders["AddColor"]
			love.graphics.setShader(shader)
			shader:send("inputcolor", COLORS.white)
			shader:send("amount", self.chargeuptimer / 10)

            Draw.draw(Assets.getTexture("world/npcs/roaringknight/battle/idle"), x, y, self.rotation, self.scale_x, self.scale_y, 7, 23)

            shader:send("amount", 1)
			love.graphics.setShader(last_shader)
        end
    end
end

return Knight