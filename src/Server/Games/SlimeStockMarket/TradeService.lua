local DataService = require(game:GetService("ServerScriptService").Services.DataService)

local TradeService = {}

local pendingTrades = {}

function TradeService.ProposeTrade(fromPlayer, toPlayer, offeredSlimeId, requestedSlimeId)
	if not fromPlayer or not toPlayer or fromPlayer == toPlayer then
		return false, "invalid-players"
	end
	local fromProfile = DataService.GetProfile(fromPlayer)
	local toProfile = DataService.GetProfile(toPlayer)
	if not fromProfile or not toProfile then
		return false, "missing-profile"
	end

	local ownsOffer = false
	local ownsRequest = false
	for _, slime in ipairs(fromProfile.slimes) do
		if slime.id == offeredSlimeId then
			ownsOffer = true
			break
		end
	end
	for _, slime in ipairs(toProfile.slimes) do
		if slime.id == requestedSlimeId then
			ownsRequest = true
			break
		end
	end

	if not ownsOffer or not ownsRequest then
		return false, "invalid-ownership"
	end

	local tradeId = tostring(fromPlayer.UserId) .. "_" .. tostring(toPlayer.UserId) .. "_" .. tostring(os.time())
	pendingTrades[tradeId] = {
		fromPlayer = fromPlayer,
		toPlayer = toPlayer,
		offeredSlimeId = offeredSlimeId,
		requestedSlimeId = requestedSlimeId,
		status = "pending",
	}
	return true, pendingTrades[tradeId]
end

function TradeService.GetPendingTrades()
	return pendingTrades
end

return TradeService

