local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local CropService = {}

local function nowTime(now)
	return now or os.time()
end

function CropService.GetStage(crop, now)
	now = nowTime(now)
	local age = now - crop.plantedAt
	if age >= Config.SkyOrchard.GrowthSeconds.planted + Config.SkyOrchard.GrowthSeconds.sprout then
		return "fruit-creature"
	end
	if age >= Config.SkyOrchard.GrowthSeconds.planted then
		return "sprout"
	end
	return "planted"
end

function CropService.PlantSeed(player, slotIndex, now)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	if profile.inventory.seeds <= 0 then
		return false, "no-seeds"
	end
	if type(slotIndex) ~= "number" or slotIndex < 1 or slotIndex > profile.upgrades.cropSlots then
		return false, "invalid-slot"
	end
	for _, crop in ipairs(profile.crops) do
		if crop.slotIndex == slotIndex then
			return false, "slot-occupied"
		end
	end

	local plantedAt = nowTime(now)
	local crop = {
		id = HttpService:GenerateGUID(false),
		kind = "glowpear",
		slotIndex = slotIndex,
		stage = "planted",
		plantedAt = plantedAt,
		lastCollectedAt = plantedAt,
		shieldUntil = 0,
	}

	profile.inventory.seeds -= 1
	table.insert(profile.crops, crop)
	return true, crop
end

function CropService.RefreshStages(profile, now)
	for _, crop in ipairs(profile.crops) do
		crop.stage = CropService.GetStage(crop, now)
	end
end

function CropService.CollectCoins(player, now)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end

	now = nowTime(now)
	CropService.RefreshStages(profile, now)
	local total = 0

	for _, crop in ipairs(profile.crops) do
		if crop.stage == "fruit-creature" then
			local previousCollectAt = crop.lastCollectedAt or crop.plantedAt
			local elapsed = now - previousCollectAt
			local ticks = math.floor(elapsed / Config.SkyOrchard.CoinTickSeconds)
			if ticks > 0 then
				total += ticks * Config.SkyOrchard.CoinPerFruitTick
				crop.lastCollectedAt = previousCollectAt + ticks * Config.SkyOrchard.CoinTickSeconds
			end
		end
	end

	if total <= 0 then
		return false, "nothing-to-collect"
	end

	profile.coins += total
	table.insert(profile.transactionLog, 1, ("+%d coins: sky orchard fruit collection"):format(total))
	return true, total
end

function CropService.ApplyShield(player, cropId, now)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end

	now = nowTime(now)
	local lastShieldAt = profile.timestamps.lastShieldAt or 0
	if lastShieldAt > 0 and now - lastShieldAt < Config.SkyOrchard.ShieldCooldownSeconds then
		return false, "shield-cooldown"
	end

	CropService.RefreshStages(profile, now)
	for _, crop in ipairs(profile.crops) do
		if crop.id == cropId then
			if crop.stage ~= "fruit-creature" then
				return false, "shield-fruit-only"
			end
			crop.shieldUntil = now + Config.SkyOrchard.ShieldSeconds
			profile.timestamps.lastShieldAt = now
			return true, {
				cropId = crop.id,
				shieldUntil = crop.shieldUntil,
			}
		end
	end

	return false, "crop-not-found"
end

function CropService.ApplyOfflineProgress(player, now)
	local profile = DataService.GetProfile(player)
	if not profile then
		return 0
	end

	now = nowTime(now)
	local lastSave = profile.timestamps.lastSave or now
	local elapsed = math.clamp(now - lastSave, 0, Config.OfflineProgressCapSeconds)
	local fruitCount = 0
	CropService.RefreshStages(profile, now)

	for _, crop in ipairs(profile.crops) do
		if crop.stage == "fruit-creature" then
			fruitCount += 1
		end
	end

	local ticks = math.floor(elapsed / Config.SkyOrchard.CoinTickSeconds)
	local earned = math.min(Config.SkyOrchard.OfflineCoinCap, ticks * fruitCount * Config.SkyOrchard.CoinPerFruitTick)
	if earned > 0 then
		profile.coins += earned
		table.insert(profile.transactionLog, 1, ("+%d coins: capped offline orchard progress"):format(earned))
	end
	return earned
end

return CropService
