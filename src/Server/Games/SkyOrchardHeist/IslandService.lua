local IslandService = {}

local islands = {}

function IslandService.AssignIsland(player)
	local index = #islands + 1
	local island = {
		ownerUserId = player.UserId,
		name = player.Name .. "'s Sky Orchard",
		spawnPosition = Vector3.new(index * 90, 80, 0),
		cropSlots = {},
		traps = {},
	}
	islands[player.UserId] = island
	return island
end

function IslandService.GetIsland(player)
	return islands[player.UserId] or IslandService.AssignIsland(player)
end

function IslandService.ReleaseIsland(player)
	islands[player.UserId] = nil
end

function IslandService.GetAllIslands()
	return islands
end

return IslandService

