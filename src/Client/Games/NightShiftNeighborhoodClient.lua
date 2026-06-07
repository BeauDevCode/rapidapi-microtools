local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Remotes)

local NightShiftNeighborhoodClient = {}

function NightShiftNeighborhoodClient.PickJob(job)
	Remotes.NightShiftAction:FireServer({ action = "pickJob", job = job })
end

function NightShiftNeighborhoodClient.CompleteJobAction()
	Remotes.NightShiftAction:FireServer({ action = "completeJobAction" })
end

function NightShiftNeighborhoodClient.UpgradeHouse()
	Remotes.NightShiftAction:FireServer({ action = "upgradeHouse" })
end

function NightShiftNeighborhoodClient.ReportNightTick(distanceToLight, insideHouse)
	Remotes.NightShiftAction:FireServer({
		action = "nightTick",
		distanceToLight = distanceToLight,
		insideHouse = insideHouse,
	})
end

return NightShiftNeighborhoodClient

