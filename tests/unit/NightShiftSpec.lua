local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(ServerScriptService.Services.DataService)
local JobService = require(ServerScriptService.Games.NightShiftNeighborhood.JobService)
local MonsterService = require(ServerScriptService.Games.NightShiftNeighborhood.MonsterService)
local NightCycleService = require(ServerScriptService.Games.NightShiftNeighborhood.NightCycleService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local NightShiftSpec = {}

function NightShiftSpec.run()
	local player = TestSupport.fakePlayer(4001, "NightTester")
	DataService.LoadProfile(player)
	TestSupport.assertTrue(JobService.PickJob(player, "delivery"), "pick delivery")
	TestSupport.assertTrue(JobService.CompleteJobAction(player), "job pays")
	TestSupport.assertTrue(MonsterService.IsPlayerSafe(player, 10, false), "near light is safe")
	TestSupport.assertFalse(MonsterService.IsPlayerSafe(player, 100, false), "far from light is danger")
	TestSupport.assertTrue(NightCycleService.MarkSurvived(player), "survival reward")
end

return NightShiftSpec

