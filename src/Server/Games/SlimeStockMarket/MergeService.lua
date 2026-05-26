local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local SlimeService = require(script.Parent.SlimeService)

local MergeService = {}

function MergeService.Merge(player, kind)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	local resultKind = Config.SlimeMarket.MergeRecipes[kind]
	if not resultKind then
		return false, "no-recipe"
	end

	local matchingIndexes = {}
	for index, slime in ipairs(profile.slimes) do
		if slime.kind == kind then
			table.insert(matchingIndexes, index)
		end
	end
	if #matchingIndexes < 3 then
		return false, "need-three-matching-slimes"
	end

	for i = 3, 1, -1 do
		table.remove(profile.slimes, matchingIndexes[i])
	end

	return SlimeService.AddSlime(player, resultKind)
end

return MergeService

