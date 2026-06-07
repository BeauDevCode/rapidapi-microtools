local QuestService = {}

local dailyQuests = {
	{ id = "plant-three", game = "skyOrchardHeist", description = "Plant 3 magical seeds.", rewardCoins = 25 },
	{ id = "survive-night", game = "nightShiftNeighborhood", description = "Survive one night event.", rewardCoins = 40 },
	{ id = "win-arena", game = "petArenaRivals", description = "Win one pet arena match.", rewardCoins = 50 },
	{ id = "enter-runway", game = "runwayTycoon", description = "Enter a runway round.", rewardCoins = 30 },
	{ id = "merge-slime", game = "slimeStockMarket", description = "Merge three matching slimes.", rewardCoins = 35 },
}

function QuestService.GetDailyQuests()
	return table.clone(dailyQuests)
end

return QuestService

