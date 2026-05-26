local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local PetService = {}

function PetService.GetActivePet(player)
	local profile = DataService.GetProfile(player)
	return profile and profile.pets[1]
end

function PetService.HatchEgg(player, roll)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	if profile.inventory.eggPoints < Config.PetArena.EggCostPoints then
		return false, "not-enough-egg-points"
	end

	profile.inventory.eggPoints -= Config.PetArena.EggCostPoints
	roll = roll or math.random(1, 100)
	local cumulative = 0
	for _, odds in ipairs(Config.PetArena.EggOdds) do
		cumulative += odds.weight
		if roll <= cumulative then
			local stats = Config.PetArena.Pets[odds.pet]
			local pet = {
				id = HttpService:GenerateGUID(false),
				name = odds.pet,
				level = 1,
				hp = stats.hp,
				attack = stats.attack,
				abilityCooldown = 0,
			}
			table.insert(profile.pets, pet)
			return true, pet
		end
	end

	return false, "egg-roll-failed"
end

return PetService

