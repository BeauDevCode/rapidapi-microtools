local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local HouseService = require(script.Parent.HouseService)

local MonsterService = {}

local function getCharacterPosition(player)
	if not player.Character then
		return nil
	end
	local pivot = player.Character:GetPivot()
	return pivot.Position
end

local function getTownPart(partName)
	local world = Workspace:FindFirstChild("MoneyGameLabWorld")
	local town = world and world:FindFirstChild("NightShiftTown")
	return town and town:FindFirstChild(partName)
end

local function distanceToSafeLight(player)
	local position = getCharacterPosition(player)
	local safeLight = getTownPart("SafeLight")
	if not position or not safeLight then
		return nil
	end
	return (position - safeLight.Position).Magnitude
end

local function isInsideStarterHouse(player)
	local position = getCharacterPosition(player)
	local house = getTownPart("StarterHouse")
	if not position or not house then
		return false
	end

	local localPosition = house.CFrame:PointToObjectSpace(position)
	return math.abs(localPosition.X) <= house.Size.X / 2
		and math.abs(localPosition.Y) <= house.Size.Y / 2 + 4
		and math.abs(localPosition.Z) <= house.Size.Z / 2
end

function MonsterService.IsPlayerSafe(player, distanceToLight, insideHouse)
	local hasCharacter = getCharacterPosition(player) ~= nil
	if hasCharacter then
		local measuredDistance = distanceToSafeLight(player)
		local measuredInsideHouse = isInsideStarterHouse(player)
		if not measuredDistance then
			return false
		end
		if measuredInsideHouse and HouseService.GetSafetyScore(player) >= 20 then
			return true
		end
		return measuredDistance <= Config.NightShift.SafeLightRadius
	end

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
