local NewYearCountDown, super = Class(Event)
function NewYearCountDown:init(x, y)
    super.init(self, x or 80, y or 100, {60*2, 46*2})

    self.board = Sprite("world/events/new_years_board")
    self.board:play(0.2, true)
    self:addChild(self.board)

    self.board:setScale(2)

    self.text = Text("")
    self.text.y = 24
    self.text.x = 36
    self:addChild(self.text)
    self.text:setColor(0, 1, 0)
    self.text:setScale(0.5, 1)

    self.text.debug_select = false
    self.board.debug_select = false

    --self:setHitbox(0, 0, 60*2, 46*2)
    --self.debug_select = true
end

function NewYearCountDown:update()
    super.update(self)

    local time = os.date("*t")

    if time.month == 1 and time.sec >= 0 then
        self:explode()
		Game.world.timer:after(20/30, function()
			local firework = Firework(self.x+60, self.y+46, "world/firework/shape_hny", 2)
			firework.physics.speed_x = -2
			firework.physics.speed_y = -6
			firework.layer = self.layer
			Game.world:addChild(firework)
		end)
    else
		local now = os.time()
		local newYear = os.time({
			year = os.date("*t", now).year + 1,
			month = 1,
			day = 1,
			hour = 0,
			min = 0,
			sec = 0
		})

		local remaining = newYear - now

		local hours = math.floor(remaining / 3600)
		local minutes = math.floor((remaining % 3600) / 60)
		local seconds = remaining % 60

		time = string.format("%02d:%02d:%02d", hours, minutes, seconds)
			
        self.text:setText(time)
    end
end

return NewYearCountDown
