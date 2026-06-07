local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(game:GetService("ServerScriptService").Services.DataService)
local EconomyService = require(game:GetService("ServerScriptService").Services.EconomyService)
local PetService = require(script.Parent.PetService)
local CombatService = require(script.Parent.CombatService)
local MatchmakingService = require(script.Parent.MatchmakingService)
local RankingService = require(script.Parent.RankingService)

local ArenaService = {}
local matches = {}

local function publicMatchFor(player)
	local match = matches[player.UserId]
	if not match then
		return nil
	end

	local combatants = {}
	for userId, combatant in pairs(match.combatants) do
		table.insert(combatants, {
			userId = userId,
			name = combatant.player.Name,
			petId = combatant.petId,
			petName = combatant.petName,
			hp = combatant.hp,
			maxHp = combatant.maxHp,
			abilityReadyAt = combatant.lastAbilityAt + Config.PetArena.AbilityCooldownSeconds,
		})
	end

	return {
		id = match.id,
		combatants = combatants,
		winnerUserId = match.winner and match.winner.UserId or nil,
	}
end

function ArenaService.StartMatch(playerA, playerB)
	local petA = PetService.GetActivePet(playerA)
	local petB = PetService.GetActivePet(playerB)
	if not petA or not petB then
		return false, "missing-pet"
	end

	local match = {
		id = tostring(playerA.UserId) .. "_" .. tostring(playerB.UserId) .. "_" .. tostring(os.time()),
		combatants = {
			[playerA.UserId] = CombatService.CreateCombatant(playerA, petA),
			[playerB.UserId] = CombatService.CreateCombatant(playerB, petB),
		},
		players = { playerA, playerB },
		winner = nil,
	}
	matches[playerA.UserId] = match
	matches[playerB.UserId] = match
	return true, match
end

function ArenaService.Queue(player)
	local queued, result = MatchmakingService.Enqueue(player)
	if queued and type(result) == "table" then
		return ArenaService.StartMatch(result[1], result[2])
	end
	return queued, result
end

function ArenaService.ResolveAction(player, payload)
	local match = matches[player.UserId]
	if not match then
		return false, "no-match"
	end

	local actor = match.combatants[player.UserId]
	local target
	for userId, combatant in pairs(match.combatants) do
		if userId ~= player.UserId then
			target = combatant
			break
		end
	end

	local ok, result
	if payload.action == "basicAttack" then
		ok, result = CombatService.BasicAttack(actor, target)
	elseif payload.action == "ability" then
		ok, result = CombatService.UseAbility(actor, target)
	else
		return false, "unknown-combat-action"
	end

	if ok and target.hp <= 0 then
		match.winner = player
		EconomyService.AddCurrency(player, Config.PetArena.MatchRewardCoins, "pet arena win")
		local profile = DataService.GetProfile(player)
		profile.inventory.eggPoints += Config.PetArena.MatchRewardEggPoints
		RankingService.RecordWin(player)
	end

	return ok, result
end

function ArenaService.HandleAction(player, payload)
	if type(payload) ~= "table" then
		return false, "invalid-payload"
	end
	if payload.action == "queue" then
		return ArenaService.Queue(player)
	elseif payload.action == "basicAttack" or payload.action == "ability" then
		return ArenaService.ResolveAction(player, payload)
	elseif payload.action == "hatchEgg" then
		return PetService.HatchEgg(player)
	elseif payload.action == "state" then
		return true, ArenaService.GetState(player)
	end
	return false, "unknown-action"
end

function ArenaService.GetState(player)
	local profile = DataService.GetProfile(player)
	return {
		coins = profile and profile.coins or 0,
		eggPoints = profile and profile.inventory.eggPoints or 0,
		rankPoints = profile and profile.inventory.rankPoints or 0,
		activePet = PetService.GetActivePet(player),
		match = publicMatchFor(player),
	}
end

function ArenaService._getMatches()
	return matches
end

return ArenaService
