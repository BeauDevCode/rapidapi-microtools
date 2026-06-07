local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local RateLimiter = require(ReplicatedStorage.Shared.RateLimiter)
local DataService = require(ServerScriptService.Services.DataService)
local EconomyService = require(ServerScriptService.Services.EconomyService)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local EconomyAndRateLimiterSpec = {}

function EconomyAndRateLimiterSpec.run()
	local player = TestSupport.fakePlayer(1001, "EconomyTester")
	DataService.LoadProfile(player)

	local added, coins = EconomyService.AddCurrency(player, 25, "test add")
	TestSupport.assertTrue(added, "add currency")
	TestSupport.assertEqual(coins, 125, "coins after add")

	local spent, remaining = EconomyService.SpendCurrency(player, 50, "test spend")
	TestSupport.assertTrue(spent, "spend currency")
	TestSupport.assertEqual(remaining, 75, "coins after spend")

	local overspent, reason = EconomyService.SpendCurrency(player, 9999, "test overspend")
	TestSupport.assertFalse(overspent, "overspend blocked")
	TestSupport.assertEqual(reason, "not-enough-coins", "overspend reason")

	local limiter = RateLimiter.new(1)
	local first = limiter:CanCall(player, "remote", 1, 10)
	local second, rateReason = limiter:CanCall(player, "remote", 1, 10.5)
	local third = limiter:CanCall(player, "remote", 1, 11.1)
	TestSupport.assertTrue(first, "first remote allowed")
	TestSupport.assertFalse(second, "second remote blocked")
	TestSupport.assertEqual(rateReason, "rate-limited", "rate reason")
	TestSupport.assertTrue(third, "third remote allowed after cooldown")
end

return EconomyAndRateLimiterSpec

