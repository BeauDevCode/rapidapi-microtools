local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local JobService = require(script.Parent.JobService)
local NightCycleService = require(script.Parent.NightCycleService)
local MonsterService = require(script.Parent.MonsterService)
local HouseService = require(script.Parent.HouseService)

local NeighborhoodService = {}

function NeighborhoodService.GetState(player)
	local profile = DataService.GetProfile(player)
	local phase, remaining = NightCycleService.GetPhase()
	return {
		coins = profile and profile.coins or 0,
		job = JobService.GetJob(player),
		phase = phase,
		secondsRemaining = remaining,
		houseLevel = profile and profile.upgrades.houseLevel or 1,
	}
end

function NeighborhoodService.HandleAction(player, payload)
	if type(payload) ~= "table" then
		return false, "invalid-payload"
	end
	if payload.action == "pickJob" then
		return JobService.PickJob(player, payload.job)
	elseif payload.action == "completeJobAction" then
		return JobService.CompleteJobAction(player)
	elseif payload.action == "upgradeHouse" then
		return HouseService.UpgradeHouse(player)
	elseif payload.action == "nightTick" then
		return MonsterService.ResolveNightTick(player, payload.distanceToLight, payload.insideHouse)
	elseif payload.action == "surviveNight" then
		return NightCycleService.MarkSurvived(player)
	elseif payload.action == "state" then
		return true, NeighborhoodService.GetState(player)
	end
	return false, "unknown-action"
end

return NeighborhoodService

