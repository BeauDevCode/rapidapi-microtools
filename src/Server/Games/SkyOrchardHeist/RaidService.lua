local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local CropService = require(script.Parent.CropService)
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

function RaidService.StartRaid(raider, defenderUserId, now)
	now = now or os.time()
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

	activeRaids[raider.UserId] = {
		raider = raider,
		defender = defender,
		startedAt = now,
		endsAt = now + Config.SkyOrchard.RaidDurationSeconds,
		stolen = false,
	}
	cooldowns[raider.UserId] = now + Config.SkyOrchard.RaidCooldownSeconds
	return true, activeRaids[raider.UserId]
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

function RaidService.StealFruitCreature(raider, cropId, distance, now)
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
			local canSteal, reason = RaidService.CanSteal(raider, raid.defender, crop, distance, now)
			if not canSteal then
				return false, reason
			end
			local trapTriggered = TrapService.TriggerTrap(raid.defender, raider, now)
			if trapTriggered then
				return false, "raider-stunned"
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
