local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)

local NightCycleService = {}

local cycleStartedAt = os.time()
local survivors = {}

function NightCycleService.GetPhase(now)
	now = now or os.time()
	local cycleLength = Config.NightShift.DaySeconds + Config.NightShift.NightSeconds
	local elapsed = (now - cycleStartedAt) % cycleLength
	if elapsed < Config.NightShift.DaySeconds then
		return "day", Config.NightShift.DaySeconds - elapsed
	end
	return "night", cycleLength - elapsed
end

function NightCycleService.MarkSurvived(player)
	survivors[player.UserId] = true
	return EconomyService.AddCurrency(player, Config.NightShift.SurviveReward, "survived night event")
end

function NightCycleService.HasSurvived(player)
	return survivors[player.UserId] == true
end

function NightCycleService.ResetSurvivors()
	table.clear(survivors)
end

return NightCycleService

