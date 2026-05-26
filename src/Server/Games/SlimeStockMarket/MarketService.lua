local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local MarketService = {}

local multipliers = {}
local lastEventAt = 0

for kind in pairs(Config.SlimeMarket.Slimes) do
	multipliers[kind] = 1
end

function MarketService.GetMultiplier(kind)
	return multipliers[kind] or 1
end

function MarketService.TriggerMarketEvent(seed)
	local rng = Random.new(seed or os.time())
	for kind in pairs(Config.SlimeMarket.Slimes) do
		local value = rng:NextNumber(Config.SlimeMarket.MarketMinMultiplier, Config.SlimeMarket.MarketMaxMultiplier)
		multipliers[kind] = math.floor(value * 100) / 100
	end
	lastEventAt = os.time()
	return table.clone(multipliers)
end

function MarketService.MaybeTrigger(now)
	now = now or os.time()
	if now - lastEventAt >= Config.SlimeMarket.MarketEventSeconds then
		return true, MarketService.TriggerMarketEvent(now)
	end
	return false, table.clone(multipliers)
end

function MarketService.GetTicker()
	return table.clone(multipliers)
end

return MarketService

