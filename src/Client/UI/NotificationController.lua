local Players = game:GetService("Players")

local NotificationController = {}

local gui = nil
local label = nil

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

function NotificationController.Init()
	local screenGui = getGui()
	label = screenGui:FindFirstChild("NotificationToast")
	if label then
		return
	end

	label = Instance.new("TextLabel")
	label.Name = "NotificationToast"
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.new(0.5, 0, 1, -26)
	label.Size = UDim2.fromOffset(540, 44)
	label.BackgroundColor3 = Color3.fromRGB(26, 31, 42)
	label.BackgroundTransparency = 0.08
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamSemibold
	label.Text = ""
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Visible = false
	label.Parent = screenGui
end

function NotificationController.Show(message, payload)
	if not label then
		NotificationController.Init()
	end

	label.Text = tostring(message)
	label.Visible = true

	delay(4, function()
		if label and label.Text == tostring(message) then
			label.Visible = false
		end
	end)
end

return NotificationController
