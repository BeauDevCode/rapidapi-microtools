local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local DataSchema = require(ReplicatedStorage.Shared.DataSchema)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local DataSchemaSpec = {}

function DataSchemaSpec.run()
	local profile = DataSchema.defaultProfile(100)
	TestSupport.assertEqual(profile.coins, 100, "starting coins")
	TestSupport.assertEqual(profile.inventory.seeds, 3, "starting seeds")
	TestSupport.assertEqual(profile.upgrades.cropSlots, 3, "starting crop slots")
	TestSupport.assertTrue(profile.unlockedGames.skyOrchardHeist, "sky orchard unlocked")
	TestSupport.assertEqual(#profile.pets, 1, "starter pet")
	TestSupport.assertEqual(#profile.slimes, 1, "starter slime")

	local reconciled = DataSchema.reconcile({ coins = 5 }, 100)
	TestSupport.assertEqual(reconciled.coins, 5, "existing coins preserved")
	TestSupport.assertEqual(reconciled.inventory.seeds, 3, "missing defaults filled")
end

return DataSchemaSpec

