---@class Actor.kris : Actor
local actor, super = Class("hero", true)

function actor:init()
    super.init(self)
    TableUtils.merge(self.offsets, {
        ["idle_windl/down"] = {0, 0},
        ["idle_windr/down"] = {0, 0},
        ["idle_windl/up"] = {0, 0},
        ["idle_windr/up"] = {0, 0},
        ["idle_windl/left"] = {0, 0},
        ["idle_windr/left"] = {-1, 0},
        ["idle_windl/right"] = {0, 0},
        ["idle_windr/right"] = {0, 0},

        ["walk_windl/down"] = {0, 0},
        ["walk_windr/down"] = {0, 0},
        ["walk_windl/up"] = {0, 0},
        ["walk_windr/up"] = {0, 0},
        ["walk_windl/left"] = {0, 0},
        ["walk_windr/left"] = {-1, 0},
        ["walk_windl/right"] = {0, 0},
        ["walk_windr/right"] = {0, 0},

        ["climb/climbl_windl"] = {-4, -12},
        ["climb/climbl_windr"] = {-4, -12},
        ["climb/climbr_windl"] = {-4, -12},
        ["climb/climbr_windr"] = {-4, -12},
    })
end

return actor