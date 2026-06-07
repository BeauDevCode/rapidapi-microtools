local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameRegistry = require(ReplicatedStorage.GameRegistry)

local PreviewService = {}

local previewPaths = {
	skyOrchardHeist = "assets/previews/sky-orchard-heist.svg",
	nightShiftNeighborhood = "assets/previews/night-shift-neighborhood.svg",
	petArenaRivals = "assets/previews/pet-arena-rivals.svg",
	runwayTycoon = "assets/previews/runway-tycoon.svg",
	slimeStockMarket = "assets/previews/slime-stock-market.svg",
}

function PreviewService.GetPreviews()
	local previews = {}
	for _, gameConfig in ipairs(GameRegistry.Games) do
		table.insert(previews, {
			id = gameConfig.id,
			name = gameConfig.name,
			description = gameConfig.description,
			previewPath = previewPaths[gameConfig.id],
		})
	end
	return previews
end

return PreviewService

