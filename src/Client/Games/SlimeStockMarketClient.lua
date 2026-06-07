local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Remotes)

local SlimeStockMarketClient = {}

function SlimeStockMarketClient.Collect()
	Remotes.SlimeMarketAction:FireServer({ action = "collect" })
end

function SlimeStockMarketClient.Merge(kind)
	Remotes.SlimeMarketAction:FireServer({ action = "merge", kind = kind })
end

function SlimeStockMarketClient.RefreshMarket()
	Remotes.SlimeMarketAction:FireServer({ action = "marketEvent" })
end

function SlimeStockMarketClient.ProposeTrade(toPlayer, offeredSlimeId, requestedSlimeId)
	Remotes.SlimeMarketAction:FireServer({
		action = "trade",
		toPlayer = toPlayer,
		offeredSlimeId = offeredSlimeId,
		requestedSlimeId = requestedSlimeId,
	})
end

return SlimeStockMarketClient

