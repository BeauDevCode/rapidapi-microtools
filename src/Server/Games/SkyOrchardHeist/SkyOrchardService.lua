local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local IslandService = require(script.Parent.IslandService)
local CropService = require(script.Parent.CropService)
local RaidService = require(script.Parent.RaidService)
local TrapService = require(script.Parent.TrapService)

local SkyOrchardService = {}

function SkyOrchardService.InitPlayer(player)
	IslandService.AssignIsland(player)
	CropService.ApplyOfflineProgress(player)
end

function SkyOrchardService.GetState(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return nil
	end
	CropService.RefreshStages(profile)
	return {
		coins = profile.coins,
		seeds = profile.inventory.seeds,
		traps = profile.inventory.traps,
		cropSlots = profile.upgrades.cropSlots,
		crops = profile.crops,
		island = IslandService.GetIsland(player),
	}
end

function SkyOrchardService.HandleAction(player, payload)
	if type(payload) ~= "table" then
		return false, "invalid-payload"
	end

	if payload.action == "plant" then
		return CropService.PlantSeed(player, payload.slotIndex)
	elseif payload.action == "collect" then
		return CropService.CollectCoins(player)
	elseif payload.action == "startRaid" then
		return RaidService.StartRaid(player, payload.defenderUserId)
	elseif payload.action == "steal" then
		return RaidService.StealFruitCreature(player, payload.cropId, payload.distance)
	elseif payload.action == "placeTrap" then
		return TrapService.PlaceTrap(player, payload.slotId)
	elseif payload.action == "state" then
		return true, SkyOrchardService.GetState(player)
	end

	return false, "unknown-action"
end

return SkyOrchardService
