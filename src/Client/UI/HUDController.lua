local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Remotes)

local HUDController = {}

local ACTION_REMOTES = {
	skyOrchardHeist = Remotes.SkyOrchardAction,
	nightShiftNeighborhood = Remotes.NightShiftAction,
	petArenaRivals = Remotes.PetArenaAction,
	runwayTycoon = Remotes.RunwayAction,
	slimeStockMarket = Remotes.SlimeMarketAction,
}

local gui = nil
local frame = nil
local titleLabel = nil
local summaryLabel = nil
local actionList = nil
local localMessageLabel = nil
local buttons = {}
local lastPayload = nil
local lastGameId = nil

local function getGui()
	if gui and gui.Parent then
		return gui
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = playerGui:FindFirstChild("MoneyGameLabGui")
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "MoneyGameLabGui"
		gui.ResetOnSpawn = false
		gui.Parent = playerGui
	end
	return gui
end

local function sendAction(gameId, payload)
	local remote = ACTION_REMOTES[gameId]
	if not remote then
		return
	end
	remote:FireServer(payload)
end

local function showLocalMessage(message)
	if localMessageLabel then
		localMessageLabel.Text = message
	end
end

local function firstEmptyCropSlot(state)
	local occupied = {}
	for _, crop in ipairs(state.crops or {}) do
		occupied[crop.slotIndex] = true
	end
	for slotIndex = 1, state.cropSlots or 0 do
		if not occupied[slotIndex] then
			return slotIndex
		end
	end
	return nil
end

local function firstOwnFruit(state)
	for _, crop in ipairs(state.crops or {}) do
		if crop.stage == "fruit-creature" and not crop.shielded then
			return crop
		end
	end
	return nil
end

local function firstRaidTarget(state)
	local fallback = nil
	for _, target in ipairs(state.raidTargets or {}) do
		if not fallback then
			fallback = target
		end
		if target.stealableCount and target.stealableCount > 0 then
			return target
		end
	end
	return fallback
end

local function firstRaidCrop(state)
	local raid = state.raid or {}
	for _, crop in ipairs(raid.stealableCrops or {}) do
		if not crop.shielded then
			return crop
		end
	end
	return nil
end

local function firstOutfit(state)
	local outfits = state.outfits or {}
	return outfits[1]
end

local function firstVoteTarget(state)
	local localUserId = Players.LocalPlayer.UserId
	local round = state.round or {}
	for _, entry in ipairs(round.entries or {}) do
		if entry.userId ~= localUserId then
			return entry
		end
	end
	return nil
end

local function addActionButton(id, gameId, text, callback)
	local button = Instance.new("TextButton")
	button.Name = id
	button.Size = UDim2.new(1, 0, 0, 34)
	button.Text = text
	button.Font = Enum.Font.GothamSemibold
	button.TextScaled = true
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.BackgroundColor3 = Color3.fromRGB(52, 82, 112)
	button.BorderSizePixel = 0
	button.Visible = false
	button.Parent = actionList
	button.MouseButton1Click:Connect(function()
		callback(lastPayload and lastPayload.state or {})
	end)
	buttons[#buttons + 1] = {
		gameId = gameId,
		button = button,
	}
	return button
end

local function updateVisibleButtons(gameId)
	for _, entry in ipairs(buttons) do
		entry.button.Visible = entry.gameId == gameId
	end
end

local function cropSummary(crops)
	local lines = {}
	for _, crop in ipairs(crops or {}) do
		local shield = crop.shielded and " shielded" or ""
		table.insert(lines, ("Slot %s: %s%s"):format(tostring(crop.slotIndex), crop.stage or "unknown", shield))
	end
	if #lines == 0 then
		return "No crops planted."
	end
	return table.concat(lines, "\n")
end

local function marketSummary(market)
	local pieces = {}
	for kind, multiplier in pairs(market or {}) do
		table.insert(pieces, kind .. " x" .. tostring(multiplier))
	end
	if #pieces == 0 then
		return "No market data."
	end
	table.sort(pieces)
	return table.concat(pieces, ", ")
end

local function summarize(gameId, state)
	if gameId == "skyOrchardHeist" then
		local raid = state.raid or {}
		local raidLine = raid.active
			and ("Raid: %ss vs %s"):format(tostring(math.floor(raid.secondsRemaining or 0)), raid.defenderName or "target")
			or ("Raid cooldown: %ss"):format(tostring(math.floor(raid.cooldownRemaining or 0)))
		return table.concat({
			("Coins: %s  Seeds: %s  Traps: %s"):format(tostring(state.coins or 0), tostring(state.seeds or 0), tostring(state.traps or 0)),
			("Crop slots: %s  Online: %s"):format(tostring(state.cropSlots or 0), tostring(state.onlinePlayers or 1)),
			raidLine,
			("Shield cooldown: %ss"):format(tostring(math.floor(state.shieldCooldownRemaining or 0))),
			cropSummary(state.crops),
		}, "\n")
	elseif gameId == "nightShiftNeighborhood" then
		return ("Coins: %s\nJob: %s\nPhase: %s (%ss)\nHouse level: %s"):format(
			tostring(state.coins or 0),
			tostring(state.job or "none"),
			tostring(state.phase or "day"),
			tostring(math.floor(state.secondsRemaining or 0)),
			tostring(state.houseLevel or 1)
		)
	elseif gameId == "petArenaRivals" then
		local match = state.match
		local matchLine = match and ("Match: " .. match.id) or "No active match."
		return ("Coins: %s\nEgg points: %s\nRank points: %s\nActive pet: %s\n%s"):format(
			tostring(state.coins or 0),
			tostring(state.eggPoints or 0),
			tostring(state.rankPoints or 0),
			state.activePet and state.activePet.name or "none",
			matchLine
		)
	elseif gameId == "runwayTycoon" then
		local round = state.round or {}
		return ("Coins: %s\nStudio level: %s\nCosmetic points: %s\nOutfits: %s\nRound entries: %s"):format(
			tostring(state.coins or 0),
			tostring(state.studioLevel or 1),
			tostring(state.cosmeticPoints or 0),
			tostring(#(state.outfits or {})),
			tostring(#(round.entries or {}))
		)
	elseif gameId == "slimeStockMarket" then
		local market = state.market or {}
		return ("Coins: %s\nSlimes: %s\nMarket: %s"):format(
			tostring(state.coins or 0),
			tostring(#(state.slimes or {})),
			marketSummary(market)
		)
	end
	return "Select a prototype from the left."
end

local function setupActions()
	addActionButton("PlantButton", "skyOrchardHeist", "Plant Next Seed", function(state)
		local slotIndex = firstEmptyCropSlot(state)
		if not slotIndex then
			showLocalMessage("No empty crop slot.")
			return
		end
		sendAction("skyOrchardHeist", {
			action = "plant",
			slotIndex = slotIndex,
		})
	end)
	addActionButton("CollectButton", "skyOrchardHeist", "Collect Fruit Coins", function()
		sendAction("skyOrchardHeist", {
			action = "collect",
		})
	end)
	addActionButton("TrapButton", "skyOrchardHeist", "Place Trap", function()
		sendAction("skyOrchardHeist", {
			action = "placeTrap",
			slotId = "front-path",
		})
	end)
	addActionButton("ShieldButton", "skyOrchardHeist", "Shield Fruit", function(state)
		local crop = firstOwnFruit(state)
		if not crop then
			showLocalMessage("Grow an unshielded fruit-creature first.")
			return
		end
		sendAction("skyOrchardHeist", {
			action = "shield",
			cropId = crop.id,
		})
	end)
	addActionButton("RaidButton", "skyOrchardHeist", "Raid First Target", function(state)
		local target = firstRaidTarget(state)
		if not target then
			showLocalMessage("Need another online player.")
			return
		end
		sendAction("skyOrchardHeist", {
			action = "startRaid",
			defenderUserId = target.userId,
		})
	end)
	addActionButton("StealButton", "skyOrchardHeist", "Steal Raid Fruit", function(state)
		local crop = firstRaidCrop(state)
		if not crop then
			showLocalMessage("No unshielded fruit in the active raid.")
			return
		end
		sendAction("skyOrchardHeist", {
			action = "steal",
			cropId = crop.id,
		})
	end)

	addActionButton("PickJobButton", "nightShiftNeighborhood", "Pick Delivery Job", function()
		sendAction("nightShiftNeighborhood", {
			action = "pickJob",
			job = "delivery",
		})
	end)
	addActionButton("JobActionButton", "nightShiftNeighborhood", "Complete Job Action", function()
		sendAction("nightShiftNeighborhood", {
			action = "completeJobAction",
		})
	end)
	addActionButton("HouseButton", "nightShiftNeighborhood", "Upgrade House", function()
		sendAction("nightShiftNeighborhood", {
			action = "upgradeHouse",
		})
	end)
	addActionButton("NightSafeButton", "nightShiftNeighborhood", "Night Safe Tick", function()
		sendAction("nightShiftNeighborhood", {
			action = "nightTick",
			distanceToLight = 10,
			insideHouse = true,
		})
	end)
	addActionButton("SurviveNightButton", "nightShiftNeighborhood", "Claim Survive Reward", function()
		sendAction("nightShiftNeighborhood", {
			action = "surviveNight",
		})
	end)

	addActionButton("QueueButton", "petArenaRivals", "Queue Match", function()
		sendAction("petArenaRivals", {
			action = "queue",
		})
	end)
	addActionButton("AttackButton", "petArenaRivals", "Basic Attack", function()
		sendAction("petArenaRivals", {
			action = "basicAttack",
		})
	end)
	addActionButton("AbilityButton", "petArenaRivals", "Use Ability", function()
		sendAction("petArenaRivals", {
			action = "ability",
		})
	end)
	addActionButton("EggButton", "petArenaRivals", "Hatch Egg", function()
		sendAction("petArenaRivals", {
			action = "hatchEgg",
		})
	end)

	addActionButton("OutfitButton", "runwayTycoon", "Create Outfit", function()
		sendAction("runwayTycoon", {
			action = "createOutfit",
			outfit = {
				color = "sky",
				theme = "streetwear",
				accessory = "hat",
				rarity = "common",
			},
		})
	end)
	addActionButton("StoreButton", "runwayTycoon", "Collect Store", function()
		sendAction("runwayTycoon", {
			action = "collectStore",
		})
	end)
	addActionButton("StudioButton", "runwayTycoon", "Upgrade Studio", function()
		sendAction("runwayTycoon", {
			action = "upgradeStudio",
		})
	end)
	addActionButton("EnterRunwayButton", "runwayTycoon", "Enter Latest Outfit", function(state)
		local outfit = firstOutfit(state)
		if not outfit then
			showLocalMessage("Create an outfit first.")
			return
		end
		sendAction("runwayTycoon", {
			action = "enterRunway",
			outfitId = outfit.id,
		})
	end)
	addActionButton("VoteRunwayButton", "runwayTycoon", "Vote First Entry", function(state)
		local entry = firstVoteTarget(state)
		if not entry then
			showLocalMessage("Need another player's runway entry.")
			return
		end
		sendAction("runwayTycoon", {
			action = "vote",
			targetUserId = entry.userId,
		})
	end)

	addActionButton("SlimeAddButton", "slimeStockMarket", "Add Green Slime", function()
		sendAction("slimeStockMarket", {
			action = "addSlime",
			kind = "green",
		})
	end)
	addActionButton("SlimeCollectButton", "slimeStockMarket", "Collect Slime Coins", function()
		sendAction("slimeStockMarket", {
			action = "collect",
		})
	end)
	addActionButton("SlimeMergeButton", "slimeStockMarket", "Merge Green Slimes", function()
		sendAction("slimeStockMarket", {
			action = "merge",
			kind = "green",
		})
	end)
	addActionButton("MarketButton", "slimeStockMarket", "Trigger Market Event", function()
		sendAction("slimeStockMarket", {
			action = "marketEvent",
		})
	end)
end

function HUDController.Init()
	local screenGui = getGui()
	frame = screenGui:FindFirstChild("HUDFrame")
	if frame then
		titleLabel = frame:FindFirstChild("Title")
		summaryLabel = frame:FindFirstChild("Summary")
		localMessageLabel = frame:FindFirstChild("LocalMessage")
		actionList = frame:FindFirstChild("ActionList")
		return
	end

	frame = Instance.new("Frame")
	frame.Name = "HUDFrame"
	frame.AnchorPoint = Vector2.new(1, 0)
	frame.Position = UDim2.new(1, -16, 0, 16)
	frame.Size = UDim2.fromOffset(340, 610)
	frame.BackgroundColor3 = Color3.fromRGB(20, 25, 34)
	frame.BackgroundTransparency = 0.04
	frame.BorderSizePixel = 0
	frame.Parent = screenGui

	titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.BackgroundTransparency = 1
	titleLabel.Position = UDim2.fromOffset(14, 10)
	titleLabel.Size = UDim2.new(1, -28, 0, 30)
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Text = "Select a prototype"
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.TextScaled = true
	titleLabel.Parent = frame

	summaryLabel = Instance.new("TextLabel")
	summaryLabel.Name = "Summary"
	summaryLabel.BackgroundColor3 = Color3.fromRGB(29, 35, 48)
	summaryLabel.BorderSizePixel = 0
	summaryLabel.Position = UDim2.fromOffset(14, 50)
	summaryLabel.Size = UDim2.new(1, -28, 0, 170)
	summaryLabel.Font = Enum.Font.Gotham
	summaryLabel.Text = "Choose a game on the left."
	summaryLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
	summaryLabel.TextSize = 16
	summaryLabel.TextWrapped = true
	summaryLabel.TextXAlignment = Enum.TextXAlignment.Left
	summaryLabel.TextYAlignment = Enum.TextYAlignment.Top
	summaryLabel.Parent = frame

	localMessageLabel = Instance.new("TextLabel")
	localMessageLabel.Name = "LocalMessage"
	localMessageLabel.BackgroundTransparency = 1
	localMessageLabel.Position = UDim2.fromOffset(14, 226)
	localMessageLabel.Size = UDim2.new(1, -28, 0, 36)
	localMessageLabel.Font = Enum.Font.GothamSemibold
	localMessageLabel.Text = ""
	localMessageLabel.TextColor3 = Color3.fromRGB(255, 222, 140)
	localMessageLabel.TextScaled = true
	localMessageLabel.Parent = frame

	actionList = Instance.new("Frame")
	actionList.Name = "ActionList"
	actionList.BackgroundTransparency = 1
	actionList.Position = UDim2.fromOffset(14, 270)
	actionList.Size = UDim2.new(1, -28, 1, -284)
	actionList.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 7)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = actionList

	setupActions()
	updateVisibleButtons(nil)
end

function HUDController.RenderState(payload)
	if not titleLabel or not summaryLabel or not localMessageLabel then
		HUDController.Init()
	end

	lastPayload = payload
	lastGameId = payload.gameId
	local state = payload.state or {}
	localMessageLabel.Text = ""

	if payload.gameId == "lobby" then
		titleLabel.Text = "Lobby"
		summaryLabel.Text = "Pick a prototype from the selector."
		updateVisibleButtons(nil)
		return
	end

	titleLabel.Text = payload.gameId
	summaryLabel.Text = summarize(payload.gameId, state)
	updateVisibleButtons(payload.gameId)

	local lastAction = state.lastAction
	if lastAction then
		if lastAction.ok then
			showLocalMessage("Action accepted: " .. tostring(lastAction.action))
		else
			showLocalMessage("Action blocked: " .. tostring(lastAction.reason))
		end
	end
end

function HUDController.GetLastState()
	return lastPayload
end

function HUDController.GetLastGameId()
	return lastGameId
end

return HUDController
