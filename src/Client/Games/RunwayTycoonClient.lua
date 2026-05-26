local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Remotes)

local RunwayTycoonClient = {}

function RunwayTycoonClient.CreateOutfit(outfit)
	Remotes.RunwayAction:FireServer({ action = "createOutfit", outfit = outfit })
end

function RunwayTycoonClient.CollectStore()
	Remotes.RunwayAction:FireServer({ action = "collectStore" })
end

function RunwayTycoonClient.UpgradeStudio()
	Remotes.RunwayAction:FireServer({ action = "upgradeStudio" })
end

function RunwayTycoonClient.EnterRunway(outfitId)
	Remotes.RunwayAction:FireServer({ action = "enterRunway", outfitId = outfitId })
end

function RunwayTycoonClient.Vote(targetUserId)
	Remotes.RunwayAction:FireServer({ action = "vote", targetUserId = targetUserId })
end

return RunwayTycoonClient

