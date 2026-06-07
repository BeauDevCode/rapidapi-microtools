local MatchmakingService = {}

local queue = {}

function MatchmakingService.Enqueue(player)
	for _, queued in ipairs(queue) do
		if queued == player then
			return false, "already-queued"
		end
	end
	table.insert(queue, player)
	if #queue >= 2 then
		local a = table.remove(queue, 1)
		local b = table.remove(queue, 1)
		return true, { a, b }
	end
	return true, "queued"
end

function MatchmakingService.Clear(player)
	for index, queued in ipairs(queue) do
		if queued == player then
			table.remove(queue, index)
			return true
		end
	end
	return false
end

return MatchmakingService

