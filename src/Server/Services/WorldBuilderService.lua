local Workspace = game:GetService("Workspace")

local WorldBuilderService = {}

local rootFolder = nil

local function getRoot()
	if rootFolder and rootFolder.Parent then
		return rootFolder
	end

	rootFolder = Workspace:FindFirstChild("MoneyGameLabWorld")
	if not rootFolder then
		rootFolder = Instance.new("Folder")
		rootFolder.Name = "MoneyGameLabWorld"
		rootFolder.Parent = Workspace
	end
	return rootFolder
end

local function part(parent, name, size, position, color, material)
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("BasePart") then
		existing.Size = size
		existing.Position = position
		existing.Color = color
		existing.Material = material or Enum.Material.SmoothPlastic
		existing.Anchored = true
		return existing
	end

	local created = Instance.new("Part")
	created.Name = name
	created.Size = size
	created.Position = position
	created.Color = color
	created.Material = material or Enum.Material.SmoothPlastic
	created.Anchored = true
	created.TopSurface = Enum.SurfaceType.Smooth
	created.BottomSurface = Enum.SurfaceType.Smooth
	created.Parent = parent
	return created
end

local function label(parent, name, text, position)
	local sign = part(parent, name, Vector3.new(14, 7, 1), position, Color3.fromRGB(35, 35, 45), Enum.Material.SmoothPlastic)
	local gui = sign:FindFirstChildOfClass("SurfaceGui")
	if not gui then
		gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(600, 260)
		gui.Parent = sign
	end

	local textLabel = gui:FindFirstChild("Text")
	if not textLabel then
		textLabel = Instance.new("TextLabel")
		textLabel.Name = "Text"
		textLabel.BackgroundTransparency = 1
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextScaled = true
		textLabel.Parent = gui
	end
	textLabel.Text = text
	return sign
end

local function spawnLocation(parent, name, size, position)
	local spawn = parent:FindFirstChild(name)
	if not spawn then
		spawn = Instance.new("SpawnLocation")
		spawn.Name = name
		spawn.Parent = parent
	end
	spawn.Size = size
	spawn.Position = position
	spawn.Color = Color3.fromRGB(105, 185, 255)
	spawn.Material = Enum.Material.Neon
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.AllowTeamChangeOnTouch = false
	return spawn
end

local function clearNamedChild(folder, childName)
	local child = folder:FindFirstChild(childName)
	if child then
		child:Destroy()
	end
end

function WorldBuilderService.BuildStaticWorld()
	local root = getRoot()

	local lobby = root:FindFirstChild("Lobby")
	if not lobby then
		lobby = Instance.new("Folder")
		lobby.Name = "Lobby"
		lobby.Parent = root
	end
	part(lobby, "LobbyBase", Vector3.new(70, 2, 70), Vector3.new(0, 0, 0), Color3.fromRGB(72, 92, 120), Enum.Material.Slate)
	spawnLocation(lobby, "LobbySpawn", Vector3.new(12, 1, 12), Vector3.new(0, 3, 0))
	label(lobby, "LobbySign", "Roblox Money Game Lab", Vector3.new(0, 8, -28))

	local town = root:FindFirstChild("NightShiftTown") or Instance.new("Folder")
	town.Name = "NightShiftTown"
	town.Parent = root
	part(town, "TownGround", Vector3.new(80, 1, 55), Vector3.new(-120, 0, 0), Color3.fromRGB(62, 92, 75), Enum.Material.Grass)
	part(town, "SafeLight", Vector3.new(3, 18, 3), Vector3.new(-120, 9, -8), Color3.fromRGB(255, 237, 152), Enum.Material.Neon)
	part(town, "DeliveryShop", Vector3.new(14, 10, 12), Vector3.new(-145, 5.5, 8), Color3.fromRGB(129, 88, 58), Enum.Material.Wood)
	part(town, "StarterHouse", Vector3.new(16, 10, 16), Vector3.new(-98, 5.5, 10), Color3.fromRGB(86, 125, 160), Enum.Material.WoodPlanks)
	part(town, "MonsterMarker", Vector3.new(5, 8, 5), Vector3.new(-118, 4.5, 20), Color3.fromRGB(42, 30, 48), Enum.Material.SmoothPlastic)
	label(town, "TownSign", "Night Shift Neighborhood", Vector3.new(-120, 8, -24))

	local arena = root:FindFirstChild("PetArena") or Instance.new("Folder")
	arena.Name = "PetArena"
	arena.Parent = root
	part(arena, "ArenaFloor", Vector3.new(58, 1, 58), Vector3.new(120, 0, 0), Color3.fromRGB(95, 79, 128), Enum.Material.Slate)
	part(arena, "BlueSpawn", Vector3.new(10, 1, 10), Vector3.new(100, 1, 0), Color3.fromRGB(80, 150, 255), Enum.Material.Neon)
	part(arena, "RedSpawn", Vector3.new(10, 1, 10), Vector3.new(140, 1, 0), Color3.fromRGB(255, 95, 95), Enum.Material.Neon)
	label(arena, "ArenaSign", "Pet Arena Rivals", Vector3.new(120, 8, -25))

	local runway = root:FindFirstChild("RunwayStage") or Instance.new("Folder")
	runway.Name = "RunwayStage"
	runway.Parent = root
	part(runway, "Runway", Vector3.new(18, 1, 70), Vector3.new(0, 0, 115), Color3.fromRGB(220, 210, 230), Enum.Material.SmoothPlastic)
	part(runway, "Stage", Vector3.new(42, 2, 18), Vector3.new(0, 1, 150), Color3.fromRGB(45, 45, 60), Enum.Material.Slate)
	part(runway, "LeftLight", Vector3.new(2, 18, 2), Vector3.new(-25, 9, 126), Color3.fromRGB(255, 230, 125), Enum.Material.Neon)
	part(runway, "RightLight", Vector3.new(2, 18, 2), Vector3.new(25, 9, 126), Color3.fromRGB(255, 230, 125), Enum.Material.Neon)
	label(runway, "RunwaySign", "Runway Tycoon", Vector3.new(0, 10, 160))

	local lab = root:FindFirstChild("SlimeLab") or Instance.new("Folder")
	lab.Name = "SlimeLab"
	lab.Parent = root
	part(lab, "LabFloor", Vector3.new(68, 1, 54), Vector3.new(0, 0, -120), Color3.fromRGB(65, 88, 90), Enum.Material.Slate)
	part(lab, "GreenSlimePod", Vector3.new(9, 6, 9), Vector3.new(-18, 3.5, -120), Color3.fromRGB(75, 220, 110), Enum.Material.Neon)
	part(lab, "BlueSlimePod", Vector3.new(9, 6, 9), Vector3.new(0, 3.5, -120), Color3.fromRGB(70, 170, 255), Enum.Material.Neon)
	part(lab, "MarketBoard", Vector3.new(28, 14, 1), Vector3.new(20, 8, -144), Color3.fromRGB(35, 45, 45), Enum.Material.SmoothPlastic)
	label(lab, "LabSign", "Slime Stock Market", Vector3.new(0, 8, -95))
end

function WorldBuilderService.BuildSkyIsland(player, island)
	local root = getRoot()
	clearNamedChild(root, "SkyIsland_" .. tostring(player.UserId))

	local model = Instance.new("Model")
	model.Name = "SkyIsland_" .. tostring(player.UserId)
	model.Parent = root

	local origin = island.spawnPosition
	part(model, "IslandBase", Vector3.new(56, 4, 56), origin, Color3.fromRGB(91, 150, 92), Enum.Material.Grass)
	part(model, "CloudBase", Vector3.new(62, 2, 62), origin - Vector3.new(0, 4, 0), Color3.fromRGB(232, 242, 255), Enum.Material.SmoothPlastic)
	part(model, "SpawnPad", Vector3.new(10, 1, 10), origin + Vector3.new(0, 3, -18), Color3.fromRGB(105, 185, 255), Enum.Material.Neon)
	part(model, "RaidDock", Vector3.new(12, 1, 18), origin + Vector3.new(0, 3, 30), Color3.fromRGB(120, 88, 62), Enum.Material.Wood)
	part(model, "TrapPad", Vector3.new(8, 1, 8), origin + Vector3.new(18, 3, 20), Color3.fromRGB(215, 90, 80), Enum.Material.Neon)
	label(model, "IslandSign", island.name, origin + Vector3.new(0, 12, -29))

	island.cropSlots = {}
	local slotPositions = {
		Vector3.new(-18, 3, -4),
		Vector3.new(0, 3, -4),
		Vector3.new(18, 3, -4),
		Vector3.new(-18, 3, 12),
		Vector3.new(0, 3, 12),
		Vector3.new(18, 3, 12),
	}

	for slotIndex, offset in ipairs(slotPositions) do
		local slot = part(model, "CropSlot" .. tostring(slotIndex), Vector3.new(10, 1, 10), origin + offset, Color3.fromRGB(84, 58, 35), Enum.Material.Ground)
		slot:SetAttribute("CropSlot", slotIndex)
		island.cropSlots[slotIndex] = {
			slotIndex = slotIndex,
			position = slot.Position,
		}
	end

	island.traps = {
		{
			slotId = "front-path",
			position = origin + Vector3.new(18, 3, 20),
		},
	}
	island.modelName = model.Name
	return model
end

function WorldBuilderService.ClearSkyIsland(player)
	local root = getRoot()
	clearNamedChild(root, "SkyIsland_" .. tostring(player.UserId))
end

return WorldBuilderService
