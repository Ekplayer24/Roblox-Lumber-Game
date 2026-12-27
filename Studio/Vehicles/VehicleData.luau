--!strict
-- ServerScriptService.TimberVehicles.VehicleData
-- Which vehicles a player owns, with their upgrades and paint. Saved per player.
-- Levels only ever go up, so two servers saving at once cannot lose an upgrade: the higher
-- level wins. Removing every vehicle (rebirth) raises Era, and the newer Era wins outright.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local VehicleData = {}

export type Owned = { Engine: number, Suspension: number, Paint: string }
export type Garage = { Version: number, Era: number, Vehicles: { [string]: Owned } }

local STORE = "TimberVehicles"
local RETRIES = 4
local AUTOSAVE_SECONDS = 180

type Session = { garage: Garage, loaded: boolean, dirty: boolean, saving: boolean }
local sessions: { [Player]: Session } = {}

local store: DataStore? = nil
local storeOk, storeError = pcall(function()
	store = DataStoreService:GetDataStore(STORE)
end)
if not storeOk then
	warn("[Vehicles] saving is unavailable:", storeError)
end

local function keyFor(player: Player): string
	return "User_" .. player.UserId
end

local function retry(what: string, action: () -> ()): boolean
	local lastError
	for attempt = 1, RETRIES do
		local ok, err = pcall(action)
		if ok then
			return true
		end
		lastError = err
		if RunService:IsStudio() then
			break -- Studio without API access fails every time
		end
		if attempt < RETRIES then
			task.wait(2 ^ attempt)
		end
	end
	warn(`[Vehicles] {what} failed:`, lastError)
	return false
end

local function merge(saved: Garage?, live: Garage): Garage
	if not saved or live.Era > saved.Era then
		return live
	elseif saved.Era > live.Era then
		return saved
	end
	local vehicles = table.clone(saved.Vehicles)
	for id, mine in live.Vehicles do
		local theirs = vehicles[id]
		vehicles[id] = {
			Engine = math.max(mine.Engine, if theirs then theirs.Engine else 0),
			Suspension = math.max(mine.Suspension, if theirs then theirs.Suspension else 0),
			Paint = mine.Paint,
		}
	end
	return { Version = 1, Era = live.Era, Vehicles = vehicles }
end

function VehicleData.load(player: Player): boolean
	local session: Session = {
		garage = { Version = 1, Era = 0, Vehicles = {} },
		loaded = false, dirty = false, saving = false,
	}
	sessions[player] = session
	local saved: Garage? = nil
	local ok = retry("load", function()
		saved = if store then (store :: DataStore):GetAsync(keyFor(player)) else nil
	end)
	if sessions[player] ~= session then
		return false -- left while loading
	end
	if ok and saved then
		session.garage = saved
	end
	-- Without a good load nothing can be bought or saved, so real progress is never overwritten.
	-- Studio is the exception, so the game can be tested without API access.
	session.loaded = ok or RunService:IsStudio()
	return session.loaded
end

function VehicleData.isReady(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and session.loaded
end

function VehicleData.garage(player: Player): Garage?
	local session = sessions[player]
	return if session and session.loaded then session.garage else nil
end

function VehicleData.owned(player: Player, vehicleId: string): Owned?
	local garage = VehicleData.garage(player)
	return if garage then garage.Vehicles[vehicleId] else nil
end

function VehicleData.save(player: Player)
	local session = sessions[player]
	if not session or not session.loaded or not store then
		return
	end
	while session.saving do
		task.wait(0.2)
	end
	if not session.dirty then
		return
	end
	session.saving = true
	session.dirty = false
	local ok = retry("save", function()
		(store :: DataStore):UpdateAsync(keyFor(player), function(old)
			return merge(old :: Garage?, session.garage), { player.UserId }
		end)
	end)
	if not ok then
		session.dirty = true
	end
	session.saving = false
end

-- Marks a change and saves it straight away.
function VehicleData.changed(player: Player)
	local session = sessions[player]
	if session then
		session.dirty = true
		task.spawn(VehicleData.save, player)
	end
end

function VehicleData.unload(player: Player)
	VehicleData.save(player)
	sessions[player] = nil
end

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_SECONDS)
		for player in sessions do
			task.spawn(VehicleData.save, player)
		end
	end
end)

game:BindToClose(function()
	local waiting = 0
	for _, player in Players:GetPlayers() do
		waiting += 1
		task.spawn(function()
			VehicleData.save(player)
			waiting -= 1
		end)
	end
	local deadline = os.clock() + (if RunService:IsStudio() then 3 else 25)
	while waiting > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)

return VehicleData
