local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataSchema = require(ReplicatedStorage.Shared.DataSchema)

local DataService = {}

local STORE_NAME = "RobloxMoneyGameLabProfiles_v1"
local profiles = {}
local memoryStore = {}
local dataStore = nil

local ok, storeOrError = pcall(function()
	return DataStoreService:GetDataStore(STORE_NAME)
end)

if ok then
	dataStore = storeOrError
else
	warn("[DataService] DataStore unavailable; using in-memory profiles for local testing.", storeOrError)
end

local function keyFor(player)
	return "player_" .. tostring(player.UserId)
end

function DataService.LoadProfile(player)
	local key = keyFor(player)
	local loaded

	if dataStore then
		local success, result = pcall(function()
			return dataStore:GetAsync(key)
		end)
		if success then
			loaded = result
		else
			warn("[DataService] GetAsync failed; using fallback profile.", result)
		end
	end

	loaded = loaded or memoryStore[key] or DataSchema.defaultProfile(os.time())
	local profile = DataSchema.reconcile(loaded, os.time())
	profile.timestamps.lastJoin = os.time()
	profiles[player.UserId] = profile
	return profile
end

function DataService.GetProfile(player)
	return profiles[player.UserId]
end

function DataService.SaveProfile(player)
	local profile = profiles[player.UserId]
	if not profile then
		return false, "missing-profile"
	end

	profile.timestamps.lastSave = os.time()
	local key = keyFor(player)
	memoryStore[key] = profile

	if dataStore then
		local success, result = pcall(function()
			dataStore:SetAsync(key, profile)
		end)
		if not success then
			warn("[DataService] SetAsync failed; memory fallback retained.", result)
			return false, "datastore-failed"
		end
	end

	return true
end

function DataService.ReleaseProfile(player)
	DataService.SaveProfile(player)
	profiles[player.UserId] = nil
end

function DataService._getMemoryStore()
	return memoryStore
end

return DataService

