local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local CropService = require(script.Parent.CropService)
local IslandService = require(script.Parent.IslandService)
local TrapService = require(script.Parent.TrapService)

local RaidService = {}

local activeRaids = {}
local cooldowns = {}

local function distanceBetweenPlayers(a, b)
	if not a.Character or not b.Character then
		return math.huge
	end
	local aPivot = a.Character:GetPivot()
	local bPivot = b.Character:GetPivot()
	return (aPivot.Position - bPivot.Position).Magnitude
end

local function moveRaiderToDefenderIsland(raider, defender)
	local character = raider.Character
	if not character then
		return
	end

	local island = IslandService.GetIsland(defender)
	character:PivotTo(CFrame.new(island.spawnPosition + Vector3.new(0, 8, 30)))
end

function RaidService.StartRaid(raider, defenderUserId, now)
	now = now or os.time()
	RaidService.EndExpired(now)
	if cooldowns[raider.UserId] and cooldowns[raider.UserId] > now then
		return false, "raid-cooldown"
	end
	if defenderUserId == raider.UserId then
		return false, "cannot-raid-self"
	end

	local defender = Players:GetPlayerByUserId(defenderUserId)
	if not defender then
		return false, "defender-not-online"
	end
	if not DataService.GetProfile(defender) then
		return false, "defender-profile-missing"
	end

	activeRaids[raider.UserId] = {
		raider = raider,
		defender = defender,
		startedAt = now,
		endsAt = now + Config.SkyOrchard.RaidDurationSeconds,
		stolen = false,
	}
	cooldowns[raider.UserId] = now + Config.SkyOrchard.RaidCooldownSeconds
	moveRaiderToDefenderIsland(raider, defender)
	return true, activeRaids[raider.UserId]
end

function RaidService.GetRaidTargets(player, now)
	now = now or os.time()
	local targets = {}
	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= player then
			local profile = DataService.GetProfile(otherPlayer)
			local stealableCount = 0
			if profile then
				CropService.RefreshStages(profile, now)
				for _, crop in ipairs(profile.crops) do
					if crop.stage == "fruit-creature" and (not crop.shieldUntil or crop.shieldUntil <= now) then
						stealableCount += 1
					end
				end
			end
			table.insert(targets, {
				userId = otherPlayer.UserId,
				name = otherPlayer.Name,
				stealableCount = stealableCount,
			})
		end
	end
	return targets
end

function RaidService.GetRaidState(player, now)
	now = now or os.time()
	RaidService.EndExpired(now)
	local raid = activeRaids[player.UserId]
	local cooldownRemaining = math.max(0, (cooldowns[player.UserId] or 0) - now)
	if not raid then
		return {
			active = false,
			cooldownRemaining = cooldownRemaining,
		}
	end

	local defenderProfile = DataService.GetProfile(raid.defender)
	local stealableCrops = {}
	if defenderProfile then
		CropService.RefreshStages(defenderProfile, now)
		for _, crop in ipairs(defenderProfile.crops) do
			if crop.stage == "fruit-creature" then
				table.insert(stealableCrops, {
					id = crop.id,
					kind = crop.kind,
					shielded = crop.shieldUntil and crop.shieldUntil > now,
				})
			end
		end
	end

	return {
		active = true,
		defenderUserId = raid.defender.UserId,
		defenderName = raid.defender.Name,
		secondsRemaining = math.max(0, raid.endsAt - now),
		stolen = raid.stolen,
		cooldownRemaining = cooldownRemaining,
		stealableCrops = stealableCrops,
	}
end

function RaidService.CanSteal(raider, defender, crop, distance, now)
	now = now or os.time()
	local raid = activeRaids[raider.UserId]
	if not raid or raid.defender ~= defender or raid.endsAt < now then
		return false, "no-active-raid"
	end
	if raid.stolen then
		return false, "already-stole"
	end
	if TrapService.IsStunned(raider, now) then
		return false, "raider-stunned"
	end
	if not crop or crop.stage ~= "fruit-creature" then
		return false, "not-stealable"
	end
	if crop.shieldUntil and crop.shieldUntil > now then
		return false, "crop-shielded"
	end

	distance = distance or distanceBetweenPlayers(raider, defender)
	if distance > Config.SkyOrchard.StealDistance then
		return false, "too-far"
	end

	return true
end

function RaidService.StealFruitCreature(raider, cropId, now, distanceOverride)
	now = now or os.time()
	local raid = activeRaids[raider.UserId]
	if not raid then
		return false, "no-active-raid"
	end

	local defenderProfile = DataService.GetProfile(raid.defender)
	local raiderProfile = DataService.GetProfile(raider)
	if not defenderProfile or not raiderProfile then
		return false, "missing-profile"
	end

	CropService.RefreshStages(defenderProfile, now)
	for index, crop in ipairs(defenderProfile.crops) do
		if crop.id == cropId then
			local canSteal, reason = RaidService.CanSteal(raider, raid.defender, crop, distanceOverride, now)
			if not canSteal then
				return false, reason
			end
			local trapTriggered = TrapService.TriggerTrap(raid.defender, raider, now)
			if trapTriggered then
				return false, "trap-triggered"
			end

			table.remove(defenderProfile.crops, index)
			crop.slotIndex = nil
			table.insert(raiderProfile.crops, crop)
			raid.stolen = true
			return true, crop
		end
	end

	return false, "crop-not-found"
end

function RaidService.EndExpired(now)
	now = now or os.time()
	for userId, raid in pairs(activeRaids) do
		if raid.endsAt <= now then
			activeRaids[userId] = nil
		end
	end
end

function RaidService._getActiveRaids()
	return activeRaids
end

return RaidService
