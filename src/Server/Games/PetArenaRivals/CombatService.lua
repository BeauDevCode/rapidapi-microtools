local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local CombatService = {}

function CombatService.CreateCombatant(player, pet)
	return {
		player = player,
		petId = pet.id,
		petName = pet.name,
		hp = pet.hp,
		maxHp = pet.hp,
		attack = pet.attack,
		lastAbilityAt = 0,
	}
end

function CombatService.BasicAttack(attacker, defender)
	if defender.hp <= 0 then
		return false, "target-defeated"
	end
	defender.hp = math.max(0, defender.hp - attacker.attack)
	return true, defender.hp
end

function CombatService.UseAbility(attacker, defender, now)
	now = now or os.time()
	if now - attacker.lastAbilityAt < Config.PetArena.AbilityCooldownSeconds then
		return false, "ability-cooldown"
	end
	attacker.lastAbilityAt = now
	local damage = math.floor(attacker.attack * 1.75)
	defender.hp = math.max(0, defender.hp - damage)
	return true, defender.hp
end

return CombatService

