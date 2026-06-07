local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Remotes)
local GameSelectController = require(script.Parent.UI.GameSelectController)
local HUDController = require(script.Parent.UI.HUDController)
local NotificationController = require(script.Parent.UI.NotificationController)
local PreviewController = require(script.Parent.UI.PreviewController)

GameSelectController.Init()
HUDController.Init()
NotificationController.Init()
PreviewController.Init()

Remotes.StateUpdated.OnClientEvent:Connect(function(payload)
	HUDController.RenderState(payload)
	GameSelectController.RenderState(payload)
end)

Remotes.ServerNotification.OnClientEvent:Connect(function(payload)
	NotificationController.Show(payload.message, payload.payload)
end)

Remotes.RequestState:FireServer()

print("[RobloxMoneyGameLab] Client controllers ready.")

