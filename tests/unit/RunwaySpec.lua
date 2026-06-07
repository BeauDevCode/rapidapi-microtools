local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(ServerScriptService.Services.DataService)
local OutfitService = require(ServerScriptService.Games.RunwayTycoon.OutfitService)
local RunwayVoteService = require(ServerScriptService.Games.RunwayTycoon.RunwayVoteService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local RunwaySpec = {}

function RunwaySpec.run()
	RunwayVoteService.ResetRound()
	local entrant = TestSupport.fakePlayer(6001, "Model")
	local voter = TestSupport.fakePlayer(6002, "Voter")
	DataService.LoadProfile(entrant)
	DataService.LoadProfile(voter)

	local created, outfit = OutfitService.CreateOutfit(entrant, {
		color = "ruby",
		theme = "cozy",
		accessory = "hat",
		rarity = "common",
	})
	TestSupport.assertTrue(created, "create outfit")
	TestSupport.assertTrue(RunwayVoteService.EnterOutfit(entrant, outfit.id), "enter runway")
	TestSupport.assertTrue(RunwayVoteService.Vote(voter, entrant.UserId), "first vote")
	local secondVote, reason = RunwayVoteService.Vote(voter, entrant.UserId)
	TestSupport.assertFalse(secondVote, "duplicate vote blocked")
	TestSupport.assertEqual(reason, "already-voted", "duplicate reason")
end

return RunwaySpec

