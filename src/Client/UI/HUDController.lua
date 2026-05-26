local HUDController = {}

local lastState = nil

function HUDController.Init()
	print("[HUD] Minimal HUD controller initialized. Replace prints with Roblox ScreenGui widgets in Studio.")
end

function HUDController.RenderState(payload)
	lastState = payload
	print("[HUD] State update", payload.gameId)
end

function HUDController.GetLastState()
	return lastState
end

return HUDController

