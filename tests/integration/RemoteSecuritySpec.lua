local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Remotes)
local TestSupport = require(ServerStorage.Tests.TestSupport)

local RemoteSecuritySpec = {}

function RemoteSecuritySpec.run()
	for remoteName, cooldown in pairs(Config.RemoteCooldowns) do
		TestSupport.assertTrue(Remotes[remoteName] ~= nil, "remote exists: " .. remoteName)
		TestSupport.assertTrue(type(cooldown) == "number" and cooldown > 0, "cooldown configured: " .. remoteName)
	end
end

return RemoteSecuritySpec

