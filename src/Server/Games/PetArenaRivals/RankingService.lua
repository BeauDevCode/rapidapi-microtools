local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local RankingService = {}

function RankingService.RecordWin(player)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	profile.inventory.rankPoints = (profile.inventory.rankPoints or 0) + Config.PetArena.RankWinPoints
	return true, profile.inventory.rankPoints
end

return RankingService

