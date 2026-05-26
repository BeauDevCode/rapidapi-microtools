local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local TrapService = {}

local stuns = {}

function TrapService.PlaceTrap(player, slotId)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	if profile.inventory.traps <= 0 then
		return false, "no-traps"
	end

	profile.inventory.traps -= 1
	profile.traps = profile.traps or {}
	table.insert(profile.traps, {
		slotId = slotId or "front-path",
		armed = true,
	})
	return true
end

function TrapService.TriggerTrap(defender, raider, now)
	local defenderProfile = DataService.GetProfile(defender)
	if not defenderProfile or not defenderProfile.traps then
		return false, "no-trap"
	end

	for _, trap in ipairs(defenderProfile.traps) do
		if trap.armed then
			trap.armed = false
			stuns[raider.UserId] = (now or os.time()) + Config.SkyOrchard.TrapStunSeconds
			return true, Config.SkyOrchard.TrapStunSeconds
		end
	end

	return false, "no-armed-trap"
end

function TrapService.IsStunned(player, now)
	local stunUntil = stuns[player.UserId]
	return stunUntil ~= nil and stunUntil > (now or os.time())
end

return TrapService

