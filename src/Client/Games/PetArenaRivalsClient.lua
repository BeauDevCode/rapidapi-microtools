local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Remotes)

local PetArenaRivalsClient = {}

function PetArenaRivalsClient.Queue()
	Remotes.PetArenaAction:FireServer({ action = "queue" })
end

function PetArenaRivalsClient.BasicAttack()
	Remotes.PetArenaAction:FireServer({ action = "basicAttack" })
end

function PetArenaRivalsClient.UseAbility()
	Remotes.PetArenaAction:FireServer({ action = "ability" })
end

function PetArenaRivalsClient.HatchEgg()
	Remotes.PetArenaAction:FireServer({ action = "hatchEgg" })
end

return PetArenaRivalsClient

