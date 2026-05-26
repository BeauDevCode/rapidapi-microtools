local RateLimiter = {}
RateLimiter.__index = RateLimiter

function RateLimiter.new(defaultCooldown)
	return setmetatable({
		_defaultCooldown = defaultCooldown or 0.5,
		_last = {},
	}, RateLimiter)
end

local function getUserId(playerOrUserId)
	if type(playerOrUserId) == "number" then
		return playerOrUserId
	end
	return playerOrUserId and playerOrUserId.UserId
end

function RateLimiter:CanCall(playerOrUserId, key, cooldown, now)
	local userId = getUserId(playerOrUserId)
	if not userId then
		return false, "missing-player"
	end

	now = now or os.clock()
	cooldown = cooldown or self._defaultCooldown
	local bucketKey = tostring(userId) .. ":" .. tostring(key)
	local lastCall = self._last[bucketKey]

	if lastCall and now - lastCall < cooldown then
		return false, "rate-limited"
	end

	self._last[bucketKey] = now
	return true
end

function RateLimiter:Reset(playerOrUserId, key)
	local userId = getUserId(playerOrUserId)
	if not userId then
		return
	end
	self._last[tostring(userId) .. ":" .. tostring(key)] = nil
end

return RateLimiter

