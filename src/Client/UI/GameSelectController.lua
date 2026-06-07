local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Remotes)
local GameRegistry = require(ReplicatedStorage.GameRegistry)

local GameSelectController = {}

local gui = nil
local frame = nil
local buttons = {}
local currentGameId = nil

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

local function styleButton(button, selected)
	button.BackgroundColor3 = selected and Color3.fromRGB(64, 130, 94) or Color3.fromRGB(36, 42, 58)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamSemibold
	button.TextScaled = true
end

local function refreshSelection()
	for gameId, button in pairs(buttons) do
		styleButton(button, gameId == currentGameId)
	end
end

function GameSelectController.Init()
	local screenGui = getGui()
	frame = screenGui:FindFirstChild("GameSelectFrame")
	if not frame then
		frame = Instance.new("Frame")
		frame.Name = "GameSelectFrame"
		frame.AnchorPoint = Vector2.new(0, 0)
		frame.Position = UDim2.fromOffset(16, 16)
		frame.Size = UDim2.fromOffset(280, 300)
		frame.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
		frame.BackgroundTransparency = 0.05
		frame.BorderSizePixel = 0
		frame.Parent = screenGui

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Position = UDim2.fromOffset(12, 8)
		title.Size = UDim2.new(1, -24, 0, 32)
		title.Font = Enum.Font.GothamBold
		title.Text = "Roblox Money Game Lab"
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.TextScaled = true
		title.Parent = frame

		local list = Instance.new("Frame")
		list.Name = "ButtonList"
		list.BackgroundTransparency = 1
		list.Position = UDim2.fromOffset(12, 50)
		list.Size = UDim2.new(1, -24, 1, -62)
		list.Parent = frame

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = list

		for index, gameConfig in ipairs(GameRegistry.Games) do
			local button = Instance.new("TextButton")
			button.Name = gameConfig.id .. "Button"
			button.Size = UDim2.new(1, 0, 0, 38)
			button.LayoutOrder = index
			button.Text = gameConfig.name
			button.AutoButtonColor = true
			button.Parent = list
			styleButton(button, false)
			button.MouseButton1Click:Connect(function()
				GameSelectController.Select(gameConfig.id)
			end)
			buttons[gameConfig.id] = button
		end
	else
		local list = frame:FindFirstChild("ButtonList")
		if list then
			for _, gameConfig in ipairs(GameRegistry.Games) do
				local button = list:FindFirstChild(gameConfig.id .. "Button")
				if button then
					buttons[gameConfig.id] = button
				end
			end
		end
	end

	refreshSelection()
end

function GameSelectController.Select(gameId)
	Remotes.SelectGame:FireServer(gameId)
end

function GameSelectController.RenderState(payload)
	if payload.gameId ~= "lobby" then
		currentGameId = payload.gameId
		refreshSelection()
	end
end

return GameSelectController
