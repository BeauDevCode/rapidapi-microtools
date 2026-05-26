local ServerScriptService = game:GetService("ServerScriptService")

local WorldBuilderService = require(ServerScriptService.Services.WorldBuilderService)

local IslandService = {}

local islands = {}
local nextIslandIndex = 0

function IslandService.AssignIsland(player)
	if islands[player.UserId] then
		return islands[player.UserId]
	end

	nextIslandIndex += 1
	local index = nextIslandIndex
	local island = {
		ownerUserId = player.UserId,
		name = player.Name .. "'s Sky Orchard",
		spawnPosition = Vector3.new(index * 90, 55, 80),
		cropSlots = {},
		traps = {},
	}
	islands[player.UserId] = island
	WorldBuilderService.BuildSkyIsland(player, island)
	return island
end

function IslandService.GetIsland(player)
	return islands[player.UserId] or IslandService.AssignIsland(player)
end

function IslandService.GetPublicIsland(player)
	local island = IslandService.GetIsland(player)
	local cropSlots = {}
	for _, slot in ipairs(island.cropSlots) do
		table.insert(cropSlots, {
			slotIndex = slot.slotIndex,
			position = slot.position,
		})
	end

	return {
		ownerUserId = island.ownerUserId,
		name = island.name,
		spawnPosition = island.spawnPosition,
		cropSlots = cropSlots,
		traps = island.traps,
		modelName = island.modelName,
	}
end

function IslandService.ReleaseIsland(player)
	WorldBuilderService.ClearSkyIsland(player)
	islands[player.UserId] = nil
end

function IslandService.GetAllIslands()
	return islands
end

return IslandService
