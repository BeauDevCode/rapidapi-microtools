local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local HouseService = require(script.Parent.HouseService)

local MonsterService = {}

function MonsterService.IsPlayerSafe(player, distanceToLight, insideHouse)
	if insideHouse and HouseService.GetSafetyScore(player) >= 20 then
		return true
	end
	return type(distanceToLight) == "number" and distanceToLight <= Config.NightShift.SafeLightRadius
end

function MonsterService.ResolveNightTick(player, distanceToLight, insideHouse)
	if MonsterService.IsPlayerSafe(player, distanceToLight, insideHouse) then
		return true, "safe"
	end
	return false, "danger"
end

return MonsterService

