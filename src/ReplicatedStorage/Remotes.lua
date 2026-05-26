local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "MoneyGameLabRemotes"
	folder.Parent = ReplicatedStorage
end

for _, remoteName in ipairs(REMOTE_NAMES) do
	local remote = folder:FindFirstChild(remoteName)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = remoteName
		remote.Parent = folder
	end
	Remotes[remoteName] = remote
end

return Remotes

