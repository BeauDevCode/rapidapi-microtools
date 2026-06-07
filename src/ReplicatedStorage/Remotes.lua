local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local REMOTE_NAMES = {
	"SelectGame",
	"RequestState",
	"SkyOrchardAction",
	"NightShiftAction",
	"PetArenaAction",
	"RunwayAction",
	"SlimeMarketAction",
	"ServerNotification",
	"StateUpdated",
}

local Remotes = {}

local folder = ReplicatedStorage:FindFirstChild("MoneyGameLabRemotes")
if not folder and RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = "MoneyGameLabRemotes"
	folder.Parent = ReplicatedStorage
end
if not folder then
	folder = ReplicatedStorage:WaitForChild("MoneyGameLabRemotes")
end

for _, remoteName in ipairs(REMOTE_NAMES) do
	local remote = folder:FindFirstChild(remoteName)
	if not remote and RunService:IsServer() then
		remote = Instance.new("RemoteEvent")
		remote.Name = remoteName
		remote.Parent = folder
	end
	if not remote then
		remote = folder:WaitForChild(remoteName)
	end
	Remotes[remoteName] = remote
end

return Remotes
