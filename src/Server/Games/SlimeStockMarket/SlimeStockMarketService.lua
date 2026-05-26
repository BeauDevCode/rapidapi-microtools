local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local SlimeService = require(script.Parent.SlimeService)
local MarketService = require(script.Parent.MarketService)
local MergeService = require(script.Parent.MergeService)
local TradeService = require(script.Parent.TradeService)

local SlimeStockMarketService = {}

function SlimeStockMarketService.GetState(player)
	local profile = DataService.GetProfile(player)
	return {
		coins = profile and profile.coins or 0,
		slimes = profile and profile.slimes or {},
		market = MarketService.GetTicker(),
	}
end

function SlimeStockMarketService.HandleAction(player, payload)
	if type(payload) ~= "table" then
		return false, "invalid-payload"
	end
	if payload.action == "collect" then
		return SlimeService.CollectIncome(player)
	elseif payload.action == "addSlime" then
		return SlimeService.AddSlime(player, payload.kind)
	elseif payload.action == "merge" then
		return MergeService.Merge(player, payload.kind)
	elseif payload.action == "marketEvent" then
		return MarketService.MaybeTrigger()
	elseif payload.action == "trade" then
		return TradeService.ProposeTrade(player, payload.toPlayer, payload.offeredSlimeId, payload.requestedSlimeId)
	elseif payload.action == "state" then
		return true, SlimeStockMarketService.GetState(player)
	end
	return false, "unknown-action"
end

return SlimeStockMarketService

