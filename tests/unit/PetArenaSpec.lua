local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local CombatService = require(ServerScriptService.Games.PetArenaRivals.CombatService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local PetArenaSpec = {}

function PetArenaSpec.run()
	local attacker = CombatService.CreateCombatant(TestSupport.fakePlayer(5001), {
		id = "a",
		name = "Sprout Pup",
		hp = 100,
		attack = 12,
	})
	local defender = CombatService.CreateCombatant(TestSupport.fakePlayer(5002), {
		id = "b",
		name = "Spark Fox",
		hp = 90,
		attack = 16,
	})
	TestSupport.assertTrue(CombatService.BasicAttack(attacker, defender), "basic attack")
	TestSupport.assertEqual(defender.hp, 78, "damage applied")
	TestSupport.assertTrue(CombatService.UseAbility(attacker, defender, 100), "ability attack")
	TestSupport.assertTrue(defender.hp < 78, "ability damage")
end

return PetArenaSpec

