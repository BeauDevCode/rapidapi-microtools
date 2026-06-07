local GameRegistry = {}

GameRegistry.Games = {
	{
		id = "skyOrchardHeist",
		name = "Sky Orchard Heist",
		description = "Grow magical fruit-creatures, defend your floating island, and raid rivals.",
		icon = "rbxassetid://0",
		status = "featured-mvp",
		entryRemote = "SkyOrchardAction",
	},
	{
		id = "nightShiftNeighborhood",
		name = "Night Shift Neighborhood",
		description = "Work cozy jobs by day and survive monster events by night.",
		icon = "rbxassetid://0",
		status = "vertical-slice",
		entryRemote = "NightShiftAction",
	},
	{
		id = "petArenaRivals",
		name = "Pet Arena Rivals",
		description = "Queue for pet battles, earn eggs, hatch pets, and climb the ranks.",
		icon = "rbxassetid://0",
		status = "vertical-slice",
		entryRemote = "PetArenaAction",
	},
	{
		id = "runwayTycoon",
		name = "Runway Tycoon",
		description = "Build a fashion studio, create outfits, and win runway votes.",
		icon = "rbxassetid://0",
		status = "vertical-slice",
		entryRemote = "RunwayAction",
	},
	{
		id = "slimeStockMarket",
		name = "Slime Stock Market",
		description = "Collect slimes, merge upgrades, and react to transparent market events.",
		icon = "rbxassetid://0",
		status = "vertical-slice",
		entryRemote = "SlimeMarketAction",
	},
}

function GameRegistry.getById(gameId)
	for _, game in ipairs(GameRegistry.Games) do
		if game.id == gameId then
			return game
		end
	end
	return nil
end

return GameRegistry

