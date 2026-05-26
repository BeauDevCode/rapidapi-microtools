local Config = require(script.Parent.Config)

local DataSchema = {}

function DataSchema.defaultProfile(now)
	now = now or os.time()
	return {
		coins = Config.StartingCoins,
		inventory = {
			seeds = Config.SkyOrchard.StartingSeeds,
			traps = Config.SkyOrchard.StartingTraps,
			eggPoints = 0,
			rankPoints = 0,
			cosmeticPoints = 0,
		},
		unlockedGames = {
			skyOrchardHeist = true,
			nightShiftNeighborhood = true,
			petArenaRivals = true,
			runwayTycoon = true,
			slimeStockMarket = true,
		},
		crops = {},
		pets = {
			{
				id = "starter-pet",
				name = Config.PetArena.StarterPet,
				level = 1,
				hp = Config.PetArena.Pets[Config.PetArena.StarterPet].hp,
				attack = Config.PetArena.Pets[Config.PetArena.StarterPet].attack,
				abilityCooldown = 0,
			},
		},
		slimes = {
			{
				id = "starter-slime",
				kind = "green",
				rarity = Config.SlimeMarket.Slimes.green.rarity,
				baseValue = Config.SlimeMarket.Slimes.green.baseValue,
				generationRate = Config.SlimeMarket.Slimes.green.generationRate,
			},
		},
		outfits = {},
		upgrades = {
			cropSlots = Config.SkyOrchard.StartingCropSlots,
			houseLevel = 1,
			studioLevel = 1,
		},
		timestamps = {
			lastSave = now,
			lastJoin = now,
			lastSkyCollect = now,
			lastRunwayCollect = now,
			lastSlimeCollect = now,
			lastShieldAt = 0,
		},
		transactionLog = {},
	}
end

local function deepMergeDefaults(profile, defaults)
	for key, value in pairs(defaults) do
		if profile[key] == nil then
			if type(value) == "table" then
				profile[key] = table.clone(value)
			else
				profile[key] = value
			end
		elseif type(value) == "table" and type(profile[key]) == "table" then
			deepMergeDefaults(profile[key], value)
		end
	end
	return profile
end

function DataSchema.reconcile(profile, now)
	return deepMergeDefaults(profile or {}, DataSchema.defaultProfile(now))
end

return DataSchema
