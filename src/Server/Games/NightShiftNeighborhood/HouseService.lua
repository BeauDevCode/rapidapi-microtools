local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)

local HouseService = {}

function HouseService.UpgradeHouse(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	local level = profile.upgrades.houseLevel or 1
	local cost = Config.NightShift.HouseUpgradeCost * level
	local spent, reason = EconomyService.SpendCurrency(player, cost, "house upgrade")
	if not spent then
		return false, reason
	end
	profile.upgrades.houseLevel = level + 1
	return true, profile.upgrades.houseLevel
end

function HouseService.GetSafetyScore(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return 0
	end
	return math.clamp((profile.upgrades.houseLevel or 1) * 20, 20, 100)
end

return HouseService

