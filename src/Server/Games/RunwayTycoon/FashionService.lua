local OutfitService = require(script.Parent.OutfitService)
local StoreService = require(script.Parent.StoreService)
local RunwayVoteService = require(script.Parent.RunwayVoteService)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local FashionService = {}

function FashionService.GetState(player)
	local profile = DataService.GetProfile(player)
	local outfits = {}
	if profile then
		for _, outfit in pairs(profile.outfits) do
			table.insert(outfits, outfit)
		end
	end

	return {
		coins = profile and profile.coins or 0,
		studioLevel = profile and profile.upgrades.studioLevel or 1,
		cosmeticPoints = profile and profile.inventory.cosmeticPoints or 0,
		outfits = outfits,
		round = RunwayVoteService.GetPublicRound(),
	}
end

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
	elseif payload.action == "state" then
		return true, FashionService.GetState(player)
	end
	return false, "unknown-action"
end

return FashionService
