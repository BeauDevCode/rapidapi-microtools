local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Remotes)

local SkyOrchardHeistClient = {}

function SkyOrchardHeistClient.Plant(slotIndex)
	Remotes.SkyOrchardAction:FireServer({ action = "plant", slotIndex = slotIndex })
end

function SkyOrchardHeistClient.Collect()
	Remotes.SkyOrchardAction:FireServer({ action = "collect" })
end

function SkyOrchardHeistClient.StartRaid(defenderUserId)
	Remotes.SkyOrchardAction:FireServer({ action = "startRaid", defenderUserId = defenderUserId })
end

function SkyOrchardHeistClient.Steal(cropId)
	Remotes.SkyOrchardAction:FireServer({ action = "steal", cropId = cropId })
end

function SkyOrchardHeistClient.PlaceTrap(slotId)
	Remotes.SkyOrchardAction:FireServer({ action = "placeTrap", slotId = slotId or "front-path" })
end

function SkyOrchardHeistClient.Shield(cropId)
	Remotes.SkyOrchardAction:FireServer({ action = "shield", cropId = cropId })
end

return SkyOrchardHeistClient
