local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(ServerScriptService.Services.DataService)
local SlimeService = require(ServerScriptService.Games.SlimeStockMarket.SlimeService)
local MergeService = require(ServerScriptService.Games.SlimeStockMarket.MergeService)
local MarketService = require(ServerScriptService.Games.SlimeStockMarket.MarketService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local SlimeMarketSpec = {}

function SlimeMarketSpec.run()
	local player = TestSupport.fakePlayer(7001, "SlimeTester")
	DataService.LoadProfile(player)
	SlimeService.AddSlime(player, "green")
	SlimeService.AddSlime(player, "green")
	local merged, slime = MergeService.Merge(player, "green")
	TestSupport.assertTrue(merged, "merge three green slimes")
	TestSupport.assertEqual(slime.kind, "blue", "merge result")

	local multipliers = MarketService.TriggerMarketEvent(12345)
	for _, multiplier in pairs(multipliers) do
		TestSupport.assertBetween(multiplier, 0.75, 1.5, "market multiplier bounds")
	end
end

return SlimeMarketSpec

