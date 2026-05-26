local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RateLimiter = require(ReplicatedStorage.Shared.RateLimiter)
local Remotes = require(ReplicatedStorage.Remotes)
local GameRegistry = require(ReplicatedStorage.GameRegistry)

local DataService = require(script.Parent.Services.DataService)
local PlayerStateService = require(script.Parent.Services.PlayerStateService)
local WorldBuilderService = require(script.Parent.Services.WorldBuilderService)

local SkyOrchardService = require(script.Parent.Games.SkyOrchardHeist.SkyOrchardService)
local NeighborhoodService = require(script.Parent.Games.NightShiftNeighborhood.NeighborhoodService)
local ArenaService = require(script.Parent.Games.PetArenaRivals.ArenaService)
local FashionService = require(script.Parent.Games.RunwayTycoon.FashionService)
local SlimeStockMarketService = require(script.Parent.Games.SlimeStockMarket.SlimeStockMarketService)

local limiter = RateLimiter.new(0.5)

local handlers = {
	skyOrchardHeist = SkyOrchardService,
	nightShiftNeighborhood = NeighborhoodService,
	petArenaRivals = ArenaService,
	runwayTycoon = FashionService,
	slimeStockMarket = SlimeStockMarketService,
}

local remoteToGame = {
	SkyOrchardAction = "skyOrchardHeist",
	NightShiftAction = "nightShiftNeighborhood",
	PetArenaAction = "petArenaRivals",
	RunwayAction = "runwayTycoon",
	SlimeMarketAction = "slimeStockMarket",
}

local function notify(player, message, payload)
	Remotes.ServerNotification:FireClient(player, {
		message = message,
		payload = payload,
	})
end

local function sendState(player, gameId, payload)
	Remotes.StateUpdated:FireClient(player, {
		gameId = gameId,
		state = payload,
	})
end

local function getServiceState(player, gameId)
	local service = handlers[gameId]
	if not service then
		return nil
	end
	if service.GetState then
		return service.GetState(player)
	end

	local ok, state = service.HandleAction(player, {
		action = "state",
	})
	if ok then
		return state
	end
	return nil
end

local function sendFreshState(player, gameId, actionResult)
	local state = getServiceState(player, gameId) or {}
	state.lastAction = actionResult
	sendState(player, gameId, state)
end

local function handleGameAction(remoteName, player, payload)
	local ok = limiter:CanCall(player, remoteName, Config.RemoteCooldowns[remoteName])
	if not ok then
		notify(player, "Slow down before sending another action.")
		return
	end

	local gameId = remoteToGame[remoteName]
	local selectedGame = PlayerStateService.GetSelectedGame(player)
	if selectedGame ~= gameId then
		notify(player, "Select this game from the lobby before using its actions.")
		return
	end

	local service = handlers[gameId]
	local success, result = service.HandleAction(player, payload)
	if not success then
		notify(player, tostring(result))
		sendFreshState(player, gameId, {
			ok = false,
			action = type(payload) == "table" and payload.action or "unknown",
			reason = tostring(result),
		})
		return
	end

	sendFreshState(player, gameId, {
		ok = true,
		action = type(payload) == "table" and payload.action or "unknown",
		detail = type(result) == "table" and "updated" or result,
	})
end

WorldBuilderService.BuildStaticWorld()

Players.PlayerAdded:Connect(function(player)
	local profile = DataService.LoadProfile(player)
	SkyOrchardService.InitPlayer(player)
	sendState(player, "lobby", {
		games = GameRegistry.Games,
		profile = PlayerStateService.BuildPublicSnapshot(player, profile),
	})
end)

Players.PlayerRemoving:Connect(function(player)
	SkyOrchardService.ReleasePlayer(player)
	DataService.ReleaseProfile(player)
	PlayerStateService.Clear(player)
end)

Remotes.SelectGame.OnServerEvent:Connect(function(player, gameId)
	local ok = limiter:CanCall(player, "SelectGame", Config.RemoteCooldowns.SelectGame)
	if not ok then
		return
	end
	local selected, gameConfig = PlayerStateService.SelectGame(player, gameId)
	if selected then
		sendFreshState(player, gameId, {
			ok = true,
			action = "selectGame",
			selected = gameConfig,
		})
	else
		notify(player, "Unknown game selection.")
	end
end)

Remotes.RequestState.OnServerEvent:Connect(function(player)
	local gameId = PlayerStateService.GetSelectedGame(player)
	if not gameId then
		sendState(player, "lobby", {
			games = GameRegistry.Games,
		})
		return
	end
	local state = getServiceState(player, gameId)
	if state then
		sendState(player, gameId, state)
	end
end)

for remoteName in pairs(remoteToGame) do
	Remotes[remoteName].OnServerEvent:Connect(function(player, payload)
		handleGameAction(remoteName, player, payload)
	end)
end

print("[RobloxMoneyGameLab] Server systems ready.")
