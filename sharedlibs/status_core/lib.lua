local Lib = {}

Registry.registerGlobal("StatusCORELib", Lib)
StatusCORELib = Lib

function dictSize(t)
	local count = 0
	for _ in pairs(t) do
		count = count + 1
	end
	return count
end

function Lib:init()
    print("Loaded Status CORE " .. self.info.version .. "!")
	
	HookSystem.hook(TableUtils, "dump", function(orig, o)
		if type(o) == "table" and isClass(o) and o.__tostring then
			return tostring(o)
		end
		return orig(o)
	end)

	if Mod.libs["magical-glass"] and Kristal.getLibConfig("status_core", "magical-glass") then
		print("[Status CORE] Magical Glass detected and changes allowed.")
		if LightPartyBattler then
			HookSystem.hook(LightPartyBattler, "init", function(orig, self, ...)
				orig(self, ...)
				
				self.statuses = {}	-- status_id: {statcon: status, turn_count: number of turns}
			end)
			HookSystem.hook(LightPartyBattler, "inflictStatus", function(orig, self, status, turns, ...)
				if self.statuses[status] then
					self.statuses[status].turn_count = math.max(
						self.statuses[status].turn_count,
						(
							turns or self.statuses[status].statcon.default_turns
						)
					)
				else
					local effect = Lib:createStatus(status, ...)
					self.statuses[status] = {statcon = effect, turn_count = (turns or effect.default_turns)}
					self.statuses[status].statcon:onStatus(self)
				end
			end)
			HookSystem.hook(LightPartyBattler, "cureStatus", function(orig, self, status)
				if self.statuses[status] then
					self.statuses[status].statcon:onCure(self)
					self.statuses[status] = nil
				end
			end)
			HookSystem.hook(LightPartyBattler, "update", function(orig, self)
				orig(self)
				for id, status in pairs(self.statuses) do
					status.statcon:onUpdate(self)
				end
			end)
			HookSystem.hook(LightPartyBattler, "hurt", function(orig, self, amount, exact, color, options)
				for id, status in pairs(self.statuses) do
					amount = status.statcon:onHurt(self, amount) or amount
				end
				if amount > 0 then
					orig(self, amount, exact, color, options)
				end
				for _,battler in ipairs(Game.battle.party) do
					if battler ~= self then
						for id, status in pairs(battler.statuses) do
							status.statcon:onOtherHurt(battler, self, amount)
						end
					end
				end
			end)
			HookSystem.hook(LightPartyBattler, "hasStatus", function(orig, self, status)
				return (self.statuses[status] ~= nil)
			end)
		end
	end
end

function Lib:onRegistered()
    Mod.statuses = {}
    Mod.estatuses = {}

    for _,path,stat in Registry.iterScripts("battle/statuses") do
        assert(stat ~= nil, '"statuses/'..path..'.lua" does not return value')
        stat.id = stat.id or path
        Mod.statuses[stat.id] = stat
    end

    for _,path,estat in Registry.iterScripts("battle/enemy_statuses") do
        assert(estat ~= nil, '"enemy_statuses/'..path..'.lua" does not return value')
        estat.id = estat.id or path
        Mod.estatuses[estat.id] = estat
    end
end

function Lib:registerStatus(id, class)
    Mod.statuses[id] = class
end

function Lib:getStatus(id)
    return Mod.statuses[id]
end

function Lib:createStatus(id, ...)
    if Mod.statuses[id] then
        return Mod.statuses[id](...)
    else
        error("Attempt to create non existent status condition \"" .. tostring(id) .. "\"")
    end
end

function Lib:registerEnemyStatus(id, class)
    Mod.estatuses[id] = class
end

function Lib:getEnemyStatus(id)
    return Mod.estatuses[id]
end

function Lib:createEnemyStatus(id, ...)
    if Mod.estatuses[id] then
        return Mod.estatuses[id](...)
    else
        error("Attempt to create non existent status condition \"" .. tostring(id) .. "\"")
    end
end

return Lib