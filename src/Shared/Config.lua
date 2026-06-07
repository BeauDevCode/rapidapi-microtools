local Config = {}

Config.StartingCoins = 100
Config.SaveIntervalSeconds = 60
Config.OfflineProgressCapSeconds = 60 * 60 * 6

Config.RemoteCooldowns = {
	SelectGame = 1,
	SkyOrchardAction = 0.35,
	NightShiftAction = 0.35,
	PetArenaAction = 0.25,
	RunwayAction = 0.35,
	SlimeMarketAction = 0.35,
}

Config.SkyOrchard = {
	StartingSeeds = 3,
	StartingCropSlots = 3,
	StartingTraps = 1,
	GrowthSeconds = {
		planted = 10,
		sprout = 20,
		["fruit-creature"] = 0,
	},
	CoinTickSeconds = 10,
	CoinPerFruitTick = 6,
	OfflineCoinCap = 500,
	RaidDurationSeconds = 60,
	RaidCooldownSeconds = 120,
	ShieldSeconds = 60,
	ShieldCooldownSeconds = 180,
	TrapStunSeconds = 3,
	StealDistance = 18,
}

Config.NightShift = {
	DaySeconds = 90,
	NightSeconds = 60,
	JobPay = {
		delivery = 12,
		cashier = 10,
		cleaner = 11,
	},
	HouseUpgradeCost = 75,
	SurviveReward = 40,
	SafeLightRadius = 35,
}

Config.PetArena = {
	StarterPet = "Sprout Pup",
	AbilityCooldownSeconds = 8,
	MatchRewardCoins = 30,
	MatchRewardEggPoints = 5,
	RankWinPoints = 10,
	EggCostPoints = 10,
	Pets = {
		["Sprout Pup"] = { hp = 100, attack = 12, ability = 20, rarity = "common" },
		["Spark Fox"] = { hp = 90, attack = 16, ability = 28, rarity = "rare" },
		["Moon Turtle"] = { hp = 130, attack = 10, ability = 18, rarity = "rare" },
		["Comet Cat"] = { hp = 80, attack = 20, ability = 35, rarity = "epic" },
	},
	EggOdds = {
		{ pet = "Sprout Pup", weight = 65 },
		{ pet = "Spark Fox", weight = 20 },
		{ pet = "Moon Turtle", weight = 12 },
		{ pet = "Comet Cat", weight = 3 },
	},
}

Config.Runway = {
	BaseStoreIncome = 8,
	IncomeTickSeconds = 12,
	StudioUpgradeCost = 100,
	VoteReward = 5,
	WinnerCoins = 80,
	WinnerCosmeticPoints = 10,
	Colors = { "ruby", "sky", "lime", "violet", "gold" },
	Themes = { "cozy", "futuristic", "royal", "streetwear", "fantasy" },
	Accessories = { "hat", "glasses", "wings", "boots", "scarf" },
	Rarities = { "common", "rare", "epic" },
}

Config.SlimeMarket = {
	CollectionTickSeconds = 10,
	MarketEventSeconds = 300,
	MarketMinMultiplier = 0.75,
	MarketMaxMultiplier = 1.5,
	Slimes = {
		green = { rarity = "common", baseValue = 8, generationRate = 4, category = "garden" },
		blue = { rarity = "common", baseValue = 10, generationRate = 5, category = "water" },
		spark = { rarity = "rare", baseValue = 22, generationRate = 8, category = "electric" },
		moon = { rarity = "epic", baseValue = 45, generationRate = 12, category = "cosmic" },
	},
	MergeRecipes = {
		green = "blue",
		blue = "spark",
		spark = "moon",
	},
}

Config.ProductPlaceholders = {
	CoinsSmall = 0,
	LuckySeed = 0,
	ExtraCropSlot = 0,
	ShieldRefill = 0,
	VIPGreenhouse = 0,
	PetEgg = 0,
	FashionPack = 0,
	SlimeBoost = 0,
}

return Config

