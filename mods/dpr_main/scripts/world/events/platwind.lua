local PlatformerWind, super = Class(Event)

function PlatformerWind:init(data,...)
    super.init(self,data,...)
    local properties = data and data.properties or {}
	self.winddirection = properties["winddir"] or -1
	self.flag = properties["flag"] or nil
	self.pinwheel_controlled = properties["pinwheel"] or false
	self.rising_section = properties["rising"] or false
	self.swirl_strength = properties["strength"] or 2
	self.controllable = properties["control"] or false
	self.force_windmill_angle = properties["forcewindmilldir"] or false
	self.affects_plat_player = properties["windmovement"] or false
	self.swirlcolor = TiledUtils.parseColorProperty(properties["swirlcolor"]) or { 1, 1, 1, 1 }
	if self.winddirection == -2 then
		self.winddirection = math.deg(self.rotation)
	end
	if self.winddirection == -3 then
		self.swirl_strength = 0
	end
	self.init = false
	self.con = 0
	self.timer = 0
	self.wind_animation_timer = 0
	self.boost_timer = 0
	self.flip_timer = 0
	self.strength = 1
	self.severe = false
	self.reference_direction = self.winddirection
	self.swirl_direction = self.winddirection
	self.freq = 2
	self.swirl_timer = 1
	self.swirl_timer_2 = 0
	self.stay = 0
	self.startstrength = self.swirl_strength
	self.swirl_unaffected_by_change = false
	self.boost = false
	self.boosted = false
	self.flipped = false
    self.wind_sprites = {
        ["walk/down"] = {type = "walk", idle_left = "idle_windl/down", idle_right = "idle_windr/down", left = "walk_windl/down", right = "walk_windr/down"},
        ["walk/up"] = {type = "walk", idle_left = "idle_windl/up", idle_right = "idle_windr/up", left = "walk_windl/up", right = "walk_windr/up"},
        ["walk/left"] = {type = "walk", idle_left = "idle_windl/left", idle_right = "idle_windr/left", left = "walk_windl/left", right = "walk_windr/left"},
        ["walk/right"] = {type = "walk", idle_left = "idle_windl/right", idle_right = "idle_windr/right", left = "walk_windl/right", right = "walk_windr/right"},
        ["climb/climbing"] = {type = "climb", climbl_left = "climb/climbl_windl", climbl_right = "climb/climbl_windr", climbr_left = "climb/climbr_windl", climbr_right = "climb/climbr_windr"},
        ["platform/idle"] = {type = "plat", left = "platform/idle_windl", right = "platform/idle_windr", strong_left = "platform/idle_windl_strong", strong_right = "platform/idle_windr_strong"},
        ["platform/crouch"] = {type = "plat", left = "platform/crouch_windl", right = "platform/crouch_windr", strong_left = "platform/crouch_windl_strong", strong_right = "platform/crouch_windr_strong"}
    }
end

function PlatformerWind:postUpdate()
    super.update(self)
	self:updateWindSwirls()
	self:updateWindAnimations()
	if self.con < 0 then return end
	local strengthmult = 1
	--[[if self.pinwheel_controlled then
		local active = false
		for _, wheel in ipairs(Game.stage:getObjects(PinwheelHeld)) do
			if wheel and wheel.upright then
				active = true
				break
			end
		end
		if not active then strengthmult = 0 end
	end]]
	if not self.init then
		self.init = true
		if self.flag then
			self.winddirection = Game.world.map:getFlag("windDirection", -1)
			self:changeWindDir(self.winddirection, 0)
		end
		self.reference_direction = self.winddirection
	end
	--[[if not Featherfall:isPlatformPaused() then
		self.boost_timer = self.boost_timer - DTMULT
		if self.boost_timer <= 0 and self.boosted then
			self.strength = 1
			self:updateWindStrength()
			self.boosted = false
		end
		if self.flip_timer <= 0 and self.flipped then
			self.strength = 1
			self:changeWindDir(self.reference_direction, 0)
			self.flipped = false
		end
		self.timer = self.timer + DTMULT
		if self.strength > 1 and (math.floor(self.timer / (1/30)) * (1/30)) % (30 - (10 * self.severe)) == 1 then
			local dx = MathUtils.lengthDirX(600, -math.rad(180 + self.winddirection))
			local dy = MathUtils.lengthDirY(600, -math.rad(180 + self.winddirection))
			local boost = PlatformerWindBoost(Game.world.camera.x + dx, Game.world.camera.y + dy)
			boost.physics.direction = -math.rad(self.winddirection)
			boost.severe = self.severe
			boost.winddir = self.winddirection
			boost.rotation = -math.rad(self.winddirection)
			boost:setLayer(WORLD_LAYERS["above_events"] + 0.01)
			Game.world:addChild(boost)
		end
	end]]
end

function PlatformerWind:updateWindAnimations()
	if self.strength <= 0 then return end
	local bg = Game.battle and Game.battle.background or nil
	if bg and bg.alpha >= 1 then return end
	local winddir = "right"
	if 360-self.winddirection >= 90 and 360-self.winddirection <= 180 then
		winddir = "left"
	end
	self.wind_animation_timer = self.wind_animation_timer + DTMULT
	local wind_animation_frame = math.floor((self.wind_animation_timer * self.strength) / 8)
	local windstr = "normal"
	if self.strength > 1 then windstr = "strong" end
	for _, chara in ipairs(Game.stage:getObjects(Character)) do
		local oldsprite = StringUtils.split(chara.sprite.texture_path, "/")
		local path, t, pathless, frame
		if TableUtils.contains(oldsprite, "platform") then
			path = oldsprite[3] .. "/" .. oldsprite[4]
		else
			path = oldsprite[4] .. "/" .. oldsprite[5]
		end
		t = StringUtils.split(path, "_")
		local pathless = t[1]
		local frame = t[2]
		local newsprite = oldsprite
		local windy = self.wind_sprites
		if windy and windy[pathless] then
			local set_wind_frame = true
			local windspr = pathless
			if winddir == "left" then
				windspr = windy[pathless].left
			elseif winddir == "right" then
				windspr = windy[pathless].right
			end
			if windy[pathless].type == "walk" then
				if not chara.sprite.walking then
					if winddir == "left" then
						windspr = windy[pathless].idle_left
					elseif winddir == "right" then
						windspr = windy[pathless].idle_right
					end
				else
					set_wind_frame = false
				end
			elseif windy[pathless].type == "climb" then
				local idx = math.floor(frame / 2) % 2
				if winddir == "left" then
					if idx == 0 then
						windspr = windy[pathless].climbl_left
					else
						windspr = windy[pathless].climbr_left
					end
				elseif winddir == "right" then
					if idx == 0 then
						windspr = windy[pathless].climbl_right
					else
						windspr = windy[pathless].climbr_right
					end
				end
			elseif windy[pathless].type == "plat" then
				local dir = winddir
				if chara.sprite.flip_x then
					if dir == "left" then
						dir = "right"
					elseif dir == "right" then
						dir = "left"
					end
				end
				if windstr == "strong" then
					if dir == "left" then
						windspr = windy[pathless].strong_left
					elseif dir == "right" then
						windspr = windy[pathless].strong_right
					end
				else
					if dir == "left" then
						windspr = windy[pathless].left
					elseif dir == "right" then
						windspr = windy[pathless].right
					end
				end
			end
			if Assets.getFrames(chara.actor.path .. "/" .. windspr) ~= nil then
				if set_wind_frame then
					local frames = #Assets.getFrames(chara.actor.path .. "/" .. windspr)
					frame = (wind_animation_frame % frames) + 1
				end
				newsprite = windspr .. "_" .. frame
				chara.wind_sprite = chara.actor.path .. "/" .. newsprite
			else
				chara.wind_sprite = nil
			end
		else
			chara.wind_sprite = nil
		end
	end
end

function PlatformerWind:updateWindSwirls()
	self.swirl_timer = self.swirl_timer - DTMULT
	if self.swirl_timer <= 0 then
		--[[if Featherfall:isPlatformPaused() then
			self.swirl_timer = 2
			return
		end]]
		local mapwidth = Game.world.map.width * Game.world.map.tile_width
		local mapheight = Game.world.map.height * Game.world.map.tile_height
		local _len = MathUtils.randomInt(0, mapheight) * TableUtils.pick({-1, 1})
		local _dir = self.rotation - -math.rad(90)
		local _x = self.x + MathUtils.lengthDirX(_len, -_dir)
		local _y = self.y + mapheight/2 + MathUtils.lengthDirY(_len, -_dir)
		local no_wind = false
		local wdir = -math.rad(self.swirl_direction)
		if self.swirl_direction == -1 or self.swirl_strength == 0 then
			no_wind = true
		end
		self.swirl_timer_2 = self.swirl_timer_2 + 1
		if self.swirl_strength > 0 and not no_wind then
			local cx, cy = Game.world.camera.x - SCREEN_WIDTH/2, Game.world.camera.y - SCREEN_HEIGHT/2
			if self.swirl_timer_2 % 25 == 0 then
				local skip = false
				if Game.world.player.battle_alpha > 0.1 then
					skip = true
				end
				if not skip then
					local randx = MathUtils.random(math.max(0, cx - 200), math.min(mapwidth, cx + SCREEN_WIDTH + 200))
					local randy = MathUtils.random(math.max(0, cy - 200), math.min(mapheight, cy + SCREEN_HEIGHT + 200))
					local offx = MathUtils.lengthDirX(-300, -wdir)
					local offy = MathUtils.lengthDirY(-300, -wdir)
					local swirl = PlatformerWindSwirl(offx + randx, offy + randy)
					swirl.physics.direction = wdir
					swirl.physics.speed = 10 + MathUtils.randomInt(20)
					swirl:setLayer(WORLD_LAYERS["above_events"] + 0.01)
					swirl:setColor(self.swirlcolor)
					Game.world:addChild(swirl)
				end
			end
		end
		self.swirl_timer = 2
	end
end

function PlatformerWind:boostWind(arg0)
	self.boost_timer = arg0
	self.timer = 0
	self.strength = 2
	--scr_vfx_windboost(winddirection);
end

function PlatformerWind:flipWind(arg0, arg1, arg2, arg3)
	arg2 = arg2 or 0
	arg3 = arg3 or false
	--[[for _, wheel in ipairs(Game.stage:getObjects(PinwheelWindSpeed)) do
		if wheel then
			wheel.boost_timer = 0
		end
	end]]
	self.flip_timer = arg0
	self:changeWindDir(arg1, arg2, arg3)
	--scr_vfx_windboost(winddirection);	
end

function PlatformerWind:updateWindStrength()
	local strengthmult = 1
	--[[if self.pinwheel_controlled then
		local active = false
		for _, wheel in ipairs(Game.stage:getObjects(PinwheelHeld)) do
			if wheel and wheel.upright then
				active = true
				break
			end
		end
		if not active then strengthmult = 0 end
	end]]
	if self.winddirection == -1 then strengthmult = 0 end
	if not self.swirl_unaffected_by_change then
		self.swirl_strength = strengthmult * self.strength
	end
end

function PlatformerWind:changeWindDir(arg0, arg1, arg2)
	arg2 = arg2 or false
	if arg1 <= 0 then arg1 = 1 end
	local strengthmult = 1
	--[[if self.pinwheel_controlled then
		local active = false
		for _, wheel in ipairs(Game.stage:getObjects(PinwheelHeld)) do
			if wheel and wheel.upright then
				active = true
				break
			end
		end
		if not active then strengthmult = 0 end
	end]]
	if arg0 == -1 then strengthmult = 0 end
	self.winddirection = arg0
	if self.flag and not arg2 then
		Game.world.map:setFlag("windDirection", arg0)
		self.reference_direction = arg0
	end
	if not self.swirl_unaffected_by_change then
		self.swirl_strength = strengthmult * self.strength
		if arg1 > 1 then
			Game.world.timer:tween(arg1 / 30, self, {swirl_direction = arg0}, "in-out-sine")
		else
			self.swirl_direction = arg0
		end
		self.controllable = self.rising_section and arg0 == 90 and true or false
	end
end

return PlatformerWind