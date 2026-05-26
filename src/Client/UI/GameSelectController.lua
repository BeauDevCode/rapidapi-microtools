local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Remotes)
local GameRegistry = require(ReplicatedStorage.GameRegistry)

local GameSelectController = {}

function GameSelectController.Init()
	print("[GameSelect] Available prototypes:")
	for _, gameConfig in ipairs(GameRegistry.Games) do
		print(("- %s (%s)"):format(gameConfig.name, gameConfig.status))
	end
end

function GameSelectController.Select(gameId)
	Remotes.SelectGame:FireServer(gameId)
end

function GameSelectController.RenderState(payload)
	if payload.gameId == "lobby" then
		print("[GameSelect] Lobby ready. Build buttons that call GameSelectController.Select(gameId).")
	end
end

return GameSelectController

