---@class PlatformGrassFloor : Object
local PlatformGrassFloor, super = Class(Object)

function PlatformGrassFloor:init()
	super.init(self, 0, 0)
	self.owner = nil
	self.index = 0
	self.col_x = 25
	self.col_y = 1
	self.yscale = 0
	self.yscale_mult = 0
	self.remlayer = 0
end

function PlatformGrassFloor:update()
	super.update(self)
	self.yscale, self.yscale_mult = Featherfall:getFloortexTransition()
	self.alpha = self.yscale
    local map = Game.world and Game.world.map
    if not map then
        return
    end
	if self.yscale < 0.05 then
		self.layer = map.object_layer - 0.1
	else
		self.layer = self.remlayer
	end
end

function PlatformGrassFloor:draw()
	if self.alpha == 0 then return end
    local map = Game.world and Game.world.map
    if not map then
        return
    end

    local layers = Featherfall:getFloortexProjectionLayers(self.owner)
    if #layers == 0 then
        return
    end

    local source_x, source_y, source_width, source_height = Featherfall:getFloortexSourceBounds(self.owner, layers)
    if source_width <= 0 or source_height <= 0 then
        return
    end
       
	local dest_x, dest_y, dest_width, dest_height =
		Featherfall:getFloortexProjectionRect(self.owner, floor_source_x, floor_source_y, floor_source_width, floor_source_height)

    local tile_width = map.tile_width
    local tile_height = map.tile_height

	local grass_canv = Draw.pushCanvas(source_width, source_height)
    for _, layer in ipairs(layers) do
        local start_x = math.max(0, math.floor((source_x - layer.x) / tile_width))
        local end_x = math.min(layer.map_width - 1, math.floor(((source_x + source_width - 1) - layer.x) / tile_width))
        local start_y = math.max(0, math.floor((source_y - layer.y) / tile_height))
        local end_y = math.min(layer.map_height - 1, math.floor(((source_y + source_height - 1) - layer.y) / tile_height))

        for ty = start_y, end_y do
            for tx = start_x, end_x do
                local index = tx + (ty * layer.map_width) + 1
                local gid, flip_x, flip_y, flip_diag = TiledUtils.parseTileGid(layer.tile_data[index] or 0)
                local tileset, tile_id = map:getTileset(gid)
                if tileset then
                    local tile_x = layer.x + (tx * tile_width)
                    local tile_y = layer.y + (ty * tile_height)

                    local draw_x = (tile_x - source_x)
                    local draw_y = (tile_y - source_y)

                    love.graphics.push()
                    love.graphics.translate(draw_x, draw_y)
                    tileset:drawGridTile(tile_id, 0, 0, tile_width, tile_height, flip_x, flip_y, flip_diag)
                    love.graphics.pop()
                end
            end
		end
	end
	Draw.popCanvas(true)
	if self.index ~= 0 then
		local shader = Draw.pushShader("grasscolormask")
		shader:send("color_uv", {self.col_x / source_width, self.col_y / source_height})
	end
    local col = ColorUtils.mergeColor(COLORS.white, COLORS.black, self.index * 0.05);
	local xx = dest_x + math.cos(math.rad(45 + (self.index * 90))) * 2
	Draw.setColor(col, self.owner.alpha * self.alpha)
	Draw.drawPart(grass_canv, xx, dest_y + dest_height - 10 - (self.index * tile_height * self.yscale_mult), 0, 0, source_width, 10, 0, 1, 1)
	if self.index == 0 then
		Draw.drawPart(grass_canv, dest_x, dest_y + dest_height, 0, source_height - 10, source_width, 10, 0, 1, 1)
	else
		Draw.popShader()
	end
    super.draw(self)
end

return PlatformGrassFloor