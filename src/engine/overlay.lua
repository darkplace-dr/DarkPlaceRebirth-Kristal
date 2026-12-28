---@class Kristal.Overlay
local Overlay = {}

function Overlay:init()
    self.quit_frames = {
        love.graphics.newImage("assets/sprites/ui/quit_1.png"),
        love.graphics.newImage("assets/sprites/ui/quit_2.png"),
        love.graphics.newImage("assets/sprites/ui/quit_3.png"),
        love.graphics.newImage("assets/sprites/ui/quit_4.png"),
        love.graphics.newImage("assets/sprites/ui/quit_5.png"),
    }
    self.load_frames = {
        love.graphics.newImage("assets/sprites/ui/loading_1.png"),
        love.graphics.newImage("assets/sprites/ui/loading_2.png"),
        love.graphics.newImage("assets/sprites/ui/loading_3.png"),
        love.graphics.newImage("assets/sprites/ui/loading_4.png"),
        love.graphics.newImage("assets/sprites/ui/loading_5.png"),
    }
	
    self.loading_star = love.graphics.newImage("assets/sprites/effects/star.png")
    self.loading_star_rot = 0

    self.font = love.graphics.newFont("assets/fonts/main.ttf", 32)

    self.quit_alpha = 0
    self.load_alpha = 0

    self.quit_timer = 0
    self.load_timer = 0

    self.loading = false
	self.progress = 0
	self.prev_progress = 0
	self.show_load_bar = false
	self.project_loading = false
end

---@param val boolean
function Overlay.setLoading(val)
    Overlay.loading = val
end

---@param val boolean
function Overlay.setLoadBarVisibility(val)
    Overlay.show_load_bar = val
end

function Overlay.getLoadBarVisibility()
    return Overlay.show_load_bar
end

---@param val boolean
function Overlay.setLoadBarProjectMode(val)
    Overlay.project_loading = val
end

---@param progress number
function Overlay.setLoadBarProgress(progress, reset)
    Overlay.progress = progress
	if reset then Overlay.prev_progress = progress end
end

function Overlay.getLoadBarProgress()
    return Overlay.progress
end

function Overlay:canQuit()
	if Kristal.DessYouFuckingIdiot then return false end
	local transition = Kristal.Stage:getObjects(LoadingDarkTransition)[1]
	if transition and transition.disallow_quit then return false end -- I do not trust that my hacky DarkTransition loading code can just be randomly quit out of
	return true
end

function Overlay:quit()
	if not Overlay:canQuit() then return end
    Input.clear("escape", true)
    self.quit_timer = 0

    if Mod ~= nil then
        if Kristal.getModOption("hardReset") then
            love.event.quit("restart")
        else
            Kristal.returnToMenu()
        end
    else
        love.event.quit()
    end
end

function Overlay:update()
    if self.loading then
		if self.project_loading then
			local bucket = Assets.getBucket("project")
			local loaded, total = bucket.assets_loaded, bucket.assets_total
			self.setLoadBarProgress(loaded / total, false)
		else
			local loaded, total = Assets.getAssetCount()
			self.setLoadBarProgress(loaded / total, false)
		end
		if self.getLoadBarProgress() > self.prev_progress then
			self.loading_star_rot = self.loading_star_rot + ((self.getLoadBarProgress() - self.prev_progress) * 750) * DTMULT
			self.prev_progress = self.getLoadBarProgress()
		else
			self.loading_star_rot = self.loading_star_rot + 5 * DTMULT		
		end
        if self.load_alpha < 1 then
            self.load_alpha = math.min(1, self.load_alpha + DT / 0.25)
        end
        self.load_timer = self.load_timer + DT
    else
        if self.load_alpha > 0 then
            self.load_alpha = math.max(0, self.load_alpha - DT / 0.25)
        else
			if self.show_load_bar == "tralse" then
				self.show_load_bar = true
			end
		end
		self.loading_star_rot = self.loading_star_rot + 5 * DTMULT
        self.load_timer = 0
    end

    if Input.keyDown("escape") and self:canQuit() then
        if Kristal.Config and Kristal.Config["instantQuit"] then
            self:quit()
        else
            if self.quit_timer < 0 then
                self.quit_timer = 0
            end

            self.quit_timer = self.quit_timer + DTMULT

            if self.quit_timer >= 30 then
                self:quit()
            end
        end
    else
        self.quit_timer = self.quit_timer - (2 * DTMULT)
    end
end

function Overlay:drawQuitText()
    love.graphics.push()
    love.graphics.scale(2)
    Draw.setColor(1, 1, 1, self.quit_timer / 15)
    local quit_frame = (math.floor(self.quit_timer / 7) % #self.quit_frames) + 1
    Draw.draw(self.quit_frames[quit_frame], 2, 2)
    love.graphics.pop()
end

function Overlay:draw()
    -- Draw the quit text
    if self.quit_timer > 0 then
        self:drawQuitText()
    end

    -- Draw the load star graphic
    love.graphics.push()
    Draw.setColor(1, 1, 1, self.load_alpha)
    Draw.draw(self.loading_star, 32, SCREEN_HEIGHT - 32, math.rad(self.loading_star_rot), 2, 2, self.loading_star:getWidth()/2, self.loading_star:getHeight()/2)
    love.graphics.pop()

    -- Draw the load text
    love.graphics.push()
    Draw.setColor(1, 1, 1, self.load_alpha)
    local load_frame = (math.floor(self.load_timer / 0.25) % #self.load_frames) + 1
    local load_texture = self.load_frames[load_frame]
    Draw.draw(load_texture, 64, SCREEN_HEIGHT - 32, 0, 2, 2, 0, load_texture:getHeight()/2)
	if self.show_load_bar == true then
		local load_bar_canvas = Draw.pushCanvas(400 + 4, 24)
		local progress = self.getLoadBarProgress()
		Draw.setColor(COLORS.black, 1)
		love.graphics.rectangle("fill", 0, 0, 400 + 4, 24)
		Draw.setColor(COLORS.white, 1)
		love.graphics.rectangle("fill", 2, 2, 400, 20)
		Draw.setColor(COLORS.black, 1)
		love.graphics.rectangle("fill", 4, 4, 400 - 4, 16)
		Draw.setColor(COLORS.white, 1)
		love.graphics.rectangle("fill", 6, 6, (400 - 8) * progress, 12)
		Draw.popCanvas()
		Draw.setColor(1, 1, 1, self.load_alpha)
		Draw.draw(load_bar_canvas, 224 - 2, (SCREEN_HEIGHT - 32 - 10) - 2)
	end
    love.graphics.pop()

    -- Draw the loader messages
    if Kristal.Loader.message ~= "" then
        love.graphics.setFont(self.font)
        local text = Kristal.Loader.message
        local x = SCREEN_WIDTH - self.font:getWidth(text) - 2
        local y = SCREEN_HEIGHT - self.font:getHeight() - 4
        Draw.setColor(0, 0, 0)
        for ox = -1, 1 do
            for oy = -1, 1 do
                if ox ~= 0 or oy ~= 0 then
                    love.graphics.print(text, x + (ox * 2), y + (oy * 2))
                end
            end
        end
        Draw.setColor(1, 1, 1)
        love.graphics.print(text, x, y)
    end

    -- Draw the FPS counter text
    if Kristal.Config and Kristal.Config["showFPS"] then
        love.graphics.setFont(self.font)
        local text = FPS .. " FPS"
        local x = SCREEN_WIDTH - self.font:getWidth(text) - 2
        local y = -4
        Draw.setColor(0, 0, 0)
        for ox = -1, 1 do
            for oy = -1, 1 do
                if ox ~= 0 or oy ~= 0 then
                    love.graphics.print(text, x + (ox * 2), y + (oy * 2))
                end
            end
        end
        Draw.setColor(1, 1, 1)
        love.graphics.print(text, x, y)
    end

    -- Reset the color
    Draw.setColor(1, 1, 1, 1)
end

return Overlay
