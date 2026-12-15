--[[local PlatformAttackable = libRequire("featherfall", "scripts.world.events.platform.attackable")
local VerletRope, super = Class(PlatformAttackable)]]
local VerletRope, super = Class(Event)

function VerletRope:init(data)
    super.init(self, data)
	
	local properties = data and data.properties or {}
	self.nodecount = properties["nodecount"] or 10
	self.nodelength = properties["nodelength"] or 10
	self.ropecolor = TiledUtils.parseColorProperty(properties["ropecolor"]) or { 1, 1, 1, 1 }
	self.ropefade = properties["ropefade"] ~= false
    --[[self.yorigin_id = properties["yorigin_id"] or properties["anchor_id"]
    self.y_ow = properties["y_ow"] or self.y
    self.y_plat = properties["y_plat"]
    self.y_plat_offset = properties["y_plat_offset"] or 0]]
	self.is_culled = false
	self.rope_active = false
	self.is_simulating = false
	self.simulate_timer = 1
	self.broken = false
	self.render_limit = self.nodecount
	self.grav = 1
	self.iter = 2
	self.forces = {}
	self.nodecount = self.nodecount * 0.5
	self.nodelength = self.nodelength * 2
	self.force_simulate = false
	self.nodecount = math.floor(self.nodecount)
	self.nodes = {}
	for i = 0, self.nodecount * 4 do
		table.insert(self.nodes, self.init_x)
	end
	local dy = self.nodelength
	for i = 0, self.nodecount do
		local yy = self.init_y + (i * dy)
		self.nodes[(i * 4) + 2] = yy
		self.nodes[(i * 4) + 4] = yy
	end
	self:simulateSegments(self.nodes)
	self.pixel_tex = Assets.getTexture("world/events/verlet_rope/pixel")
end

function VerletRope:constrainSegments()
	for i = 0, self.nodecount - 2 do
        local _ii = i * 4
        local dv = MathUtils.dist(self.nodes[_ii + 1], self.nodes[_ii + 2], self.nodes[_ii + 5], self.nodes[_ii + 6])
        local dx = self.nodes[_ii + 1] - self.nodes[_ii + 5]
        local dy = self.nodes[_ii + 2] - self.nodes[_ii + 6]
        local err = self.nodelength - dv
        local deltax = 0
        local deltay = 0
        
        if dx ~= 0 then
            deltax = (err * dx) / dv
        end
		
        if dy ~= 0 then
            deltay = (err * dy) / dv
        end
        
        if i > 0 then
            self.nodes[_ii + 1] = self.nodes[_ii + 1] + (0.5 * deltax)
            self.nodes[_ii + 2] = self.nodes[_ii + 2] + (0.5 * deltay)
            self.nodes[_ii + 5] = self.nodes[_ii + 5] - (0.5 * deltax)
            self.nodes[_ii + 6] = self.nodes[_ii + 6] - (0.5 * deltay)
        else
            self.nodes[_ii + 5] = self.nodes[_ii + 5] - deltax
            self.nodes[_ii + 6] = self.nodes[_ii + 6] - deltay
        end
	end
end

function VerletRope:simulateSegments()
	local al_forces = #self.forces
	
	for i = 1, self.nodecount - 1 do
        local _ii = i * 4
        local velx = self.nodes[_ii + 1] - self.nodes[_ii + 3]
        local vely = self.nodes[_ii + 2] - self.nodes[_ii + 4]
        self.nodes[_ii + 3] = self.nodes[_ii + 1]
        self.nodes[_ii + 4] = self.nodes[_ii + 2]
        vely = vely + self.grav
        local v2x = 0
        local v2y = 0
        local j = al_forces - 2
        
        while j >= 0 do
            v2x = v2x + self.forces[j + 1]
            v2y = v2y + self.forces[j + 2]
            self.forces[j + 1] = self.forces[j + 1] * 0.9
            self.forces[j + 2] = self.forces[j + 2] * 0.9
            
            if math.abs(self.forces[j + 1]) + math.abs(self.forces[j + 2]) < 0.1 then
                table.remove(self.forces, j + 1)
                table.remove(self.forces, j + 2)
                al_forces = al_forces - 2
            end
            
            j = j - 2
        end
        
        velx = velx + v2x
        vely = vely + v2y
        self.nodes[_ii + 1] = self.nodes[_ii + 1] + velx
        self.nodes[_ii + 2] = self.nodes[_ii + 2] + vely
	end
    for i = 1, self.iter do
        self:constrainSegments()
	end
end

function VerletRope:addForce(force_a, force_b)
	table.insert(self.forces, force_a)
	table.insert(self.forces, force_b)
end

function VerletRope:resetForces()
	self.forces = {}
end

function VerletRope:update()
	local cull_buffer_top = math.abs(self.init_y - self.y)
	local cull_buffer_bottom = 100
	local cull_buffer_left = 100
	local cull_buffer_right = 100
	if Game.world then
        local cx, cy, cw, ch = Game.world.camera:getRect(false)
		if self.x + self.width + cull_buffer_right < cx or self.x - cull_buffer_left > cx + cw or self.y + self.height + cull_buffer_bottom < cy or self.y - cull_buffer_top > cy + ch then
			self.is_culled = true
		else
			self.is_culled = false
		end
    end
	self.is_simulating = false
	--local plat_paused = Featherfall and Featherfall.isPlatformPaused and Featherfall:isPlatformPaused()
	local plat_paused = false
	if self.rope_active and (self.force_simulate or not self.is_culled) and not plat_paused then
		self.simulate_timer = self.simulate_timer + DTMULT
		if self.simulate_timer >= 1 then
			self.simulate_timer = 0
			self:simulateSegments()
		end
		self.is_simulating = true
	end
	if self.is_culled and not self.force_simulate then return end
	local nx = self.nodes[1]
	local ny = self.nodes[2]
	self.nodes[1] = self.nodes[1] + self.physics.speed_x * DTMULT
	self.nodes[3] = self.nodes[3] + self.physics.speed_x * DTMULT
	--[[if self.y_plat then
		self.y_ow = self.y_ow + self.physics.speed_y * DTMULT
		self.y_plat = self.y_plat + self.physics.speed_y * DTMULT
		local ys, _ = Featherfall:getFloortexTransition() or 0, 1
		self.nodes[2] = MathUtils.lerp(self.y_ow, self.y_plat, ys)
	end]]
	local diffx = self.nodes[1] - nx
	local diffy = self.nodes[2] - ny
	self.nodes[4] = self.nodes[4] + diffy
	
	if diffx ~= 0 then
		for i = 1, self.nodecount - 1 do
			self.nodes[(i * 4) + 1] = self.nodes[(i * 4) + 1] + diffx
			self.nodes[(i * 4) + 3] = self.nodes[(i * 4) + 3] + diffx
		end	
	end
	
	if diffy ~= 0 then
		for i = 1, self.nodecount - 1 do
			self.nodes[(i * 4) + 2] = self.nodes[(i * 4) + 2] + diffy
			self.nodes[(i * 4) + 4] = self.nodes[(i * 4) + 4] + diffy
		end
	end

	self.x = self.nodes[((self.nodecount - 1) * 4) + 1]
	self.y = self.nodes[((self.nodecount - 1) * 4) + 2]
	super.update(self)
end

function VerletRope:draw()
	if self.is_culled then return end
	local maxval = math.min(self.render_limit, self.nodecount - 2)
	for i = 0, maxval do
		local alpha = self.alpha
		local _ii = i * 4
		
		if self.ropefade then
			alpha = ((i + 1) / maxval) * self.alpha
		end
		
		Draw.setColor(self.ropecolor, alpha)
		Draw.draw(self.pixel_tex, self.nodes[_ii + 1] - self.x, self.nodes[_ii + 2] - self.y, MathUtils.angle(self.nodes[_ii + 1], self.nodes[_ii + 2], self.nodes[_ii + 5], self.nodes[_ii + 6]), MathUtils.dist(self.nodes[_ii + 1], self.nodes[_ii + 2], self.nodes[_ii + 5], self.nodes[_ii + 6]) * 0.5, 1, 0, 1)
	end
	Draw.setColor(1, 1, 1, 1)
	super.draw(self)
end

return VerletRope
