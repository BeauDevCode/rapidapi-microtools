local OutfitService = require(script.Parent.OutfitService)
local StoreService = require(script.Parent.StoreService)
local RunwayVoteService = require(script.Parent.RunwayVoteService)

local FashionService = {}

function FashionService.HandleAction(player, payload)
	if type(payload) ~= "table" then
		return false, "invalid-payload"
	end
	if payload.action == "createOutfit" then
		return OutfitService.CreateOutfit(player, payload.outfit or {})
	elseif payload.action == "collectStore" then
		return StoreService.CollectIncome(player)
	elseif payload.action == "upgradeStudio" then
		return StoreService.UpgradeStudio(player)
	elseif payload.action == "enterRunway" then
		return RunwayVoteService.EnterOutfit(player, payload.outfitId)
	elseif payload.action == "vote" then
		return RunwayVoteService.Vote(player, payload.targetUserId)
	elseif payload.action == "resolveWinner" then
		return RunwayVoteService.ResolveWinner()
	end
	return false, "unknown-action"
end

return FashionService

