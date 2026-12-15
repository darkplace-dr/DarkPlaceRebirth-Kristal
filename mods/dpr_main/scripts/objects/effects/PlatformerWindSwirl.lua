local PlatformerWindSwirl, super = Class(Object)

function PlatformerWindSwirl:init(x, y)
    super.init(self, x, y)
	self.points = {}
	self.timer = 0
	self.timermax = MathUtils.random(50, 60)
	self.widspeed = MathUtils.random(0.05, 0.12)
	self.maxalpha = 0.4
	self.wid = 1
	self.wave_offset = MathUtils.random(0, 2 * math.pi)
	self.last_speed = nil
	self.freq = MathUtils.random(0.1, 0.2)
	self.amp = MathUtils.random(1.5, 2.7)
	self.physics.speed = MathUtils.random(3, 4)
	self.vertlist = {}
	self.vertmesh = love.graphics.newMesh({
        {"VertexPosition", "float", 2}
    }, 768, "strip")
	self:addPoints(1)
	self.points_add_timer = 1
	self.points_remove_timer = 1
end

function PlatformerWindSwirl:addPoints(length)
    table.insert(self.points, {x = self.x, y = self.y, length = length, dir = self.physics.direction})
end

function PlatformerWindSwirl:update()
    super.update(self)
	--[[if Featherfall:isPlatformPaused() then
		if not self.last_speed then
			self.last_speed = self.physics.speed
		end
		self.physics.speed = 0
		return
	else]]
		if self.last_speed then
			self.physics.speed = self.last_speed
			self.last_speed = nil
		end
		self.timer = self.timer + DTMULT
		self.points_add_timer = self.points_add_timer - DTMULT
		self.points_remove_timer = self.points_remove_timer - DTMULT
	--end
	if self.timer < 10 then
		self.wid = self.wid + self.widspeed * DTMULT
	end
	if self.points_add_timer <= 0 then
		if self.timer < self.timermax then
			self:addPoints(2)
			self.physics.direction = self.physics.direction + math.rad(-math.sin((self.timer * self.freq) + self.wave_offset) * self.amp)
		end
		self.points_add_timer = 3
	end
	if self.points_remove_timer <= 0 then
		if self.timer >= self.timermax * 0.35 then
			self.init_x = self.points[1].x
			self.init_y = self.points[1].y
			table.remove(self.points, 1)
		end
		self.points_remove_timer = 4
	end
	local widthmult = 0
	local ptscount = #self.points
	local vertlen = 1
	local vertlistlen = #self.vertlist
	for i = 1, ptscount do
		self.points[i].x = self.points[i].x + MathUtils.lengthDirX(1*DTMULT, -self.physics.direction)
		self.points[i].y = self.points[i].y + MathUtils.lengthDirY(1*DTMULT, -self.physics.direction)
		local dx = MathUtils.lengthDirX(self.points[i].length, -(self.points[i].dir + -math.rad(90))) * widthmult * math.max(self.wid, 0)
		local dy = MathUtils.lengthDirY(self.points[i].length, -(self.points[i].dir + -math.rad(90))) * widthmult * math.max(self.wid, 0)
		self.vertlist[vertlen] = self.points[i].x + dx
		self.vertlist[vertlen + 1] = self.points[i].y + dy
		self.vertlist[vertlen + 2] = self.points[i].x - dx
		self.vertlist[vertlen + 3] = self.points[i].y - dy
		vertlen = vertlen + 4
		widthmult = widthmult + 0.1
		if i - 1 > ptscount - 5 then
			widthmult = widthmult - 0.2
		end
		widthmult = MathUtils.clamp(widthmult, 0, 1)
	end
	if vertlen - 1 < vertlistlen then
		for i = vertlen, vertlistlen do
			table.remove(self.vertlist, vertlen)
		end
	end
	if self.timer >= self.timermax and #self.points < 2 then
		self:remove()
	end
end

function PlatformerWindSwirl:draw()
	super.draw(self)
	Draw.setColor(self.color, self.maxalpha)
	local verticies = {}
	table.insert(verticies, {self.init_x - self.x, self.init_y - self.y})
	local vertlistlen = #self.vertlist
	if vertlistlen >= 4 then
		for i = 1, vertlistlen, 4 do
			table.insert(verticies, {self.vertlist[i] - self.x, self.vertlist[i + 1] - self.y})
			table.insert(verticies, {self.vertlist[i + 2] - self.x, self.vertlist[i + 3] - self.y})
		end
	end	
	table.insert(verticies, {MathUtils.lengthDirX(15, -self.physics.direction), MathUtils.lengthDirY(15, -self.physics.direction)})
	self.vertmesh:setDrawRange(1, #verticies)
    self.vertmesh:setVertices(verticies)
    love.graphics.draw(self.vertmesh, 0, 0)
	Draw.setColor(1, 1, 1, 1)
end

return PlatformerWindSwirl