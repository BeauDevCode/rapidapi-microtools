local DataService = require(script.Parent.DataService)

local EconomyService = {}

local function log(profile, message)
	table.insert(profile.transactionLog, 1, os.date("!%Y-%m-%dT%H:%M:%SZ") .. " " .. message)
	if #profile.transactionLog > 50 then
		table.remove(profile.transactionLog)
	end
end

function EconomyService.AddCurrency(player, amount, reason)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
		return false, "invalid-amount"
	end

	amount = math.floor(amount)
	profile.coins += amount
	log(profile, ("+%d coins: %s"):format(amount, reason or "unspecified"))
	return true, profile.coins
end

function EconomyService.SpendCurrency(player, amount, reason)
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "missing-profile"
	end
	if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
		return false, "invalid-amount"
	end

	amount = math.floor(amount)
	if profile.coins < amount then
		return false, "not-enough-coins"
	end

	profile.coins -= amount
	log(profile, ("-%d coins: %s"):format(amount, reason or "unspecified"))
	return true, profile.coins
end

function EconomyService.CanAfford(player, amount)
	local profile = DataService.GetProfile(player)
	return profile ~= nil and profile.coins >= amount
end

return EconomyService

