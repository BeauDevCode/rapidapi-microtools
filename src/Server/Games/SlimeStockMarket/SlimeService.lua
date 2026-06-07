local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)
local MarketService = require(script.Parent.MarketService)

local SlimeService = {}

function SlimeService.AddSlime(player, kind)
	local profile = DataService.GetProfile(player)
	local config = Config.SlimeMarket.Slimes[kind]
	if not profile then
		return false, "missing-profile"
	end
	if not config then
		return false, "unknown-slime"
	end
	local slime = {
		id = HttpService:GenerateGUID(false),
		kind = kind,
		rarity = config.rarity,
		baseValue = config.baseValue,
		generationRate = config.generationRate,
	}
	table.insert(profile.slimes, slime)
	return true, slime
end

function SlimeService.CollectIncome(player, now)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	now = now or os.time()
	local elapsed = now - (profile.timestamps.lastSlimeCollect or now)
	local ticks = math.floor(elapsed / Config.SlimeMarket.CollectionTickSeconds)
	if ticks <= 0 then
		return false, "nothing-to-collect"
	end

	local total = 0
	for _, slime in ipairs(profile.slimes) do
		total += ticks * slime.generationRate * MarketService.GetMultiplier(slime.kind)
	end
	profile.timestamps.lastSlimeCollect += ticks * Config.SlimeMarket.CollectionTickSeconds
	return EconomyService.AddCurrency(player, math.floor(total), "slime market income")
end

return SlimeService

