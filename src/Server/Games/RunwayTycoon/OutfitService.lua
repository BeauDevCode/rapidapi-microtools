local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local OutfitService = {}

local function contains(list, value)
	for _, item in ipairs(list) do
		if item == value then
			return true
		end
	end
	return false
end

function OutfitService.CreateOutfit(player, options)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	if not contains(Config.Runway.Colors, options.color) then
		return false, "invalid-color"
	end
	if not contains(Config.Runway.Themes, options.theme) then
		return false, "invalid-theme"
	end
	if not contains(Config.Runway.Accessories, options.accessory) then
		return false, "invalid-accessory"
	end
	if not contains(Config.Runway.Rarities, options.rarity) then
		return false, "invalid-rarity"
	end

	local outfit = {
		id = HttpService:GenerateGUID(false),
		color = options.color,
		theme = options.theme,
		accessory = options.accessory,
		rarity = options.rarity,
		createdAt = os.time(),
	}
	profile.outfits[outfit.id] = outfit
	return true, outfit
end

return OutfitService

