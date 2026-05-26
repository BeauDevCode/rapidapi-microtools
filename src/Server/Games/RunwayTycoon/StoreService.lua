local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)

local StoreService = {}

function StoreService.CollectIncome(player, now)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	now = now or os.time()
	local elapsed = now - (profile.timestamps.lastRunwayCollect or now)
	local ticks = math.floor(elapsed / Config.Runway.IncomeTickSeconds)
	if ticks <= 0 then
		return false, "nothing-to-collect"
	end
	local income = ticks * Config.Runway.BaseStoreIncome * (profile.upgrades.studioLevel or 1)
	profile.timestamps.lastRunwayCollect += ticks * Config.Runway.IncomeTickSeconds
	return EconomyService.AddCurrency(player, income, "runway store income")
end

function StoreService.UpgradeStudio(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	local level = profile.upgrades.studioLevel or 1
	local cost = Config.Runway.StudioUpgradeCost * level
	local spent, reason = EconomyService.SpendCurrency(player, cost, "studio upgrade")
	if not spent then
		return false, reason
	end
	profile.upgrades.studioLevel = level + 1
	return true, profile.upgrades.studioLevel
end

return StoreService

