local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameRegistry = require(ReplicatedStorage.GameRegistry)

local PlayerStateService = {}

local selectedGames = {}

function PlayerStateService.SelectGame(player, gameId)
	local gameConfig = GameRegistry.getById(gameId)
	if not gameConfig then
		return false, "unknown-game"
	end

	selectedGames[player.UserId] = gameId
	return true, gameConfig
end

function PlayerStateService.GetSelectedGame(player)
	return selectedGames[player.UserId]
end

function PlayerStateService.Clear(player)
	selectedGames[player.UserId] = nil
end

function PlayerStateService.BuildPublicSnapshot(player, profile)
	return {
		userId = player.UserId,
		selectedGame = selectedGames[player.UserId],
		coins = profile and profile.coins or 0,
		inventory = profile and profile.inventory or {},
		upgrades = profile and profile.upgrades or {},
	}
end

return PlayerStateService

