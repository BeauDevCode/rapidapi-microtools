local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)

local JobService = {}
local activeJobs = {}

function JobService.PickJob(player, jobName)
	if not Config.NightShift.JobPay[jobName] then
		return false, "unknown-job"
	end
	activeJobs[player.UserId] = jobName
	return true, jobName
end

function JobService.CompleteJobAction(player)
	local jobName = activeJobs[player.UserId]
	if not jobName then
		return false, "no-active-job"
	end
	local pay = Config.NightShift.JobPay[jobName]
	return EconomyService.AddCurrency(player, pay, "night shift job: " .. jobName)
end

function JobService.GetJob(player)
	return activeJobs[player.UserId]
end

return JobService

