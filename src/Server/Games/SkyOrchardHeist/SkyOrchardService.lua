local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local IslandService = require(script.Parent.IslandService)
local CropService = require(script.Parent.CropService)
local RaidService = require(script.Parent.RaidService)
local TrapService = require(script.Parent.TrapService)

local SkyOrchardService = {}

function SkyOrchardService.InitPlayer(player)
	IslandService.AssignIsland(player)
	CropService.ApplyOfflineProgress(player)
end

function SkyOrchardService.ReleasePlayer(player)
	IslandService.ReleaseIsland(player)
end

function SkyOrchardService.GetState(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return nil
	end
	CropService.RefreshStages(profile)
	local now = os.time()
	local publicCrops = {}
	local lastShieldAt = profile.timestamps.lastShieldAt or 0
	for _, crop in ipairs(profile.crops) do
		table.insert(publicCrops, {
			id = crop.id,
			kind = crop.kind,
			slotIndex = crop.slotIndex,
			stage = crop.stage,
			secondsUntilFruit = math.max(0, (crop.plantedAt + Config.SkyOrchard.GrowthSeconds.planted + Config.SkyOrchard.GrowthSeconds.sprout) - now),
			shielded = crop.shieldUntil and crop.shieldUntil > now,
			shieldRemaining = math.max(0, (crop.shieldUntil or 0) - now),
		})
	end

	return {
		coins = profile.coins,
		seeds = profile.inventory.seeds,
		traps = profile.inventory.traps,
		cropSlots = profile.upgrades.cropSlots,
		crops = publicCrops,
		island = IslandService.GetPublicIsland(player),
		raidTargets = RaidService.GetRaidTargets(player),
		raid = RaidService.GetRaidState(player),
		shieldCooldownRemaining = lastShieldAt > 0 and math.max(0, lastShieldAt + Config.SkyOrchard.ShieldCooldownSeconds - now) or 0,
		onlinePlayers = #Players:GetPlayers(),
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
		return RaidService.StealFruitCreature(player, payload.cropId)
	elseif payload.action == "placeTrap" then
		return TrapService.PlaceTrap(player, payload.slotId)
	elseif payload.action == "shield" then
		return CropService.ApplyShield(player, payload.cropId)
	elseif payload.action == "state" then
		return true, SkyOrchardService.GetState(player)
	end

	return false, "unknown-action"
end

return SkyOrchardService
