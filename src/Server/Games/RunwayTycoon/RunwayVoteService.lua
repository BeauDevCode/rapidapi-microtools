local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)

local RunwayVoteService = {}

local currentRound = {
	id = "round-" .. tostring(os.time()),
	entries = {},
	votes = {},
}

function RunwayVoteService.EnterOutfit(player, outfitId)
	local profile = DataService.GetProfile(player)
	if not profile or not profile.outfits[outfitId] then
		return false, "outfit-not-owned"
	end
	currentRound.entries[player.UserId] = {
		player = player,
		outfitId = outfitId,
		votes = 0,
	}
	return true, currentRound.entries[player.UserId]
end

function RunwayVoteService.Vote(voter, targetUserId)
	if voter.UserId == targetUserId then
		return false, "cannot-vote-self"
	end
	if not currentRound.entries[targetUserId] then
		return false, "target-not-entered"
	end
	if currentRound.votes[voter.UserId] then
		return false, "already-voted"
	end

	currentRound.votes[voter.UserId] = targetUserId
	currentRound.entries[targetUserId].votes += 1
	EconomyService.AddCurrency(voter, Config.Runway.VoteReward, "runway voting reward")
	return true, currentRound.entries[targetUserId].votes
end

function RunwayVoteService.ResolveWinner()
	local bestEntry
	for _, entry in pairs(currentRound.entries) do
		if not bestEntry or entry.votes > bestEntry.votes then
			bestEntry = entry
		end
	end
	if not bestEntry then
		return false, "no-entries"
	end

	EconomyService.AddCurrency(bestEntry.player, Config.Runway.WinnerCoins, "runway winner")
	local profile = DataService.GetProfile(bestEntry.player)
	profile.inventory.cosmeticPoints += Config.Runway.WinnerCosmeticPoints
	return true, bestEntry
end

function RunwayVoteService.ResetRound()
	currentRound = {
		id = "round-" .. tostring(os.time()),
		entries = {},
		votes = {},
	}
end

function RunwayVoteService.GetPublicRound()
	local entries = {}
	for userId, entry in pairs(currentRound.entries) do
		table.insert(entries, {
			userId = userId,
			name = entry.player.Name,
			outfitId = entry.outfitId,
			votes = entry.votes,
		})
	end
	local voteCount = 0
	for _ in pairs(currentRound.votes) do
		voteCount += 1
	end

	return {
		id = currentRound.id,
		entries = entries,
		voteCount = voteCount,
	}
end

function RunwayVoteService._getRound()
	return currentRound
end

return RunwayVoteService
