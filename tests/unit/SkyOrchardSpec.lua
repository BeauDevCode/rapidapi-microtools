local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(ServerScriptService.Services.DataService)
local CropService = require(ServerScriptService.Games.SkyOrchardHeist.CropService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local SkyOrchardSpec = {}

function SkyOrchardSpec.run()
	local player = TestSupport.fakePlayer(2001, "OrchardTester")
	DataService.LoadProfile(player)

	local planted, crop = CropService.PlantSeed(player, 1, 100)
	TestSupport.assertTrue(planted, "plant seed")
	TestSupport.assertEqual(crop.stage, "planted", "initial crop stage")
	TestSupport.assertEqual(CropService.GetStage(crop, 115), "sprout", "sprout stage")
	TestSupport.assertEqual(CropService.GetStage(crop, 131), "fruit-creature", "fruit stage")

	crop.stage = "fruit-creature"
	local shielded, shield = CropService.ApplyShield(player, crop.id, 132)
	TestSupport.assertTrue(shielded, "shield fruit")
	TestSupport.assertTrue(shield.shieldUntil > 132, "shield duration")
	local blockedShield, shieldReason = CropService.ApplyShield(player, crop.id, 133)
	TestSupport.assertFalse(blockedShield, "shield cooldown blocks repeat")
	TestSupport.assertEqual(shieldReason, "shield-cooldown", "shield cooldown reason")

	local profile = DataService.GetProfile(player)
	profile.timestamps.lastShieldAt = 0
	crop.shieldUntil = 0

	local collected, amount = CropService.CollectCoins(player, 151)
	TestSupport.assertTrue(collected, "collect fruit coins")
	TestSupport.assertTrue(amount > 0, "collection amount")
end

return SkyOrchardSpec
