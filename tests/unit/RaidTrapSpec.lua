local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(ServerScriptService.Services.DataService)
local CropService = require(ServerScriptService.Games.SkyOrchardHeist.CropService)
local RaidService = require(ServerScriptService.Games.SkyOrchardHeist.RaidService)
local TrapService = require(ServerScriptService.Games.SkyOrchardHeist.TrapService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local RaidTrapSpec = {}

function RaidTrapSpec.run()
	local raider = TestSupport.fakePlayer(3001, "Raider")
	local defender = TestSupport.fakePlayer(3002, "Defender")
	DataService.LoadProfile(raider)
	DataService.LoadProfile(defender)

	local ok, crop = CropService.PlantSeed(defender, 1, 100)
	TestSupport.assertTrue(ok, "defender planted")
	crop.stage = "fruit-creature"
	crop.shieldUntil = 0

	RaidService._getActiveRaids()[raider.UserId] = {
		raider = raider,
		defender = defender,
		startedAt = 130,
		endsAt = 190,
		stolen = false,
	}

	local canSteal = RaidService.CanSteal(raider, defender, crop, 8, 140)
	TestSupport.assertTrue(canSteal, "steal validation")

	local trapPlaced = TrapService.PlaceTrap(defender, "front")
	TestSupport.assertTrue(trapPlaced, "place trap")
	local stunned = TrapService.TriggerTrap(defender, raider, 150)
	TestSupport.assertTrue(stunned, "trap stunned raider")
	TestSupport.assertTrue(TrapService.IsStunned(raider, 151), "raider is stunned")
	local blocked, reason = RaidService.CanSteal(raider, defender, crop, 8, 151)
	TestSupport.assertFalse(blocked, "stunned raider blocked")
	TestSupport.assertEqual(reason, "raider-stunned", "stun block reason")

	local defenderProfile = DataService.GetProfile(defender)
	defenderProfile.inventory.traps = 1
	local secondTrapPlaced = TrapService.PlaceTrap(defender, "front")
	TestSupport.assertTrue(secondTrapPlaced, "place second trap")
	local trapBlocked, trapReason = RaidService.StealFruitCreature(raider, crop.id, 160, 8)
	TestSupport.assertFalse(trapBlocked, "armed trap blocks first steal")
	TestSupport.assertEqual(trapReason, "trap-triggered", "trap block reason")
	TestSupport.assertTrue(TrapService.IsStunned(raider, 161), "steal attempt stunned raider")

	local stolen, stolenCrop = RaidService.StealFruitCreature(raider, crop.id, 164, 8)
	TestSupport.assertTrue(stolen, "steal succeeds after stun")
	TestSupport.assertEqual(stolenCrop.id, crop.id, "stolen crop id")
end

return RaidTrapSpec
