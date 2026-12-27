--!strict
-- ServerScriptService.TimberVehicles.VehicleServer
-- Starts the vehicle system and checks every request the client sends.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local shared = ReplicatedStorage:WaitForChild("TimberVehicles")
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(className: string, name: string): any
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotes
	return r
end
local getGarage: RemoteFunction = remote("RemoteFunction", "GetGarage")
local buyUpgrade: RemoteFunction = remote("RemoteFunction", "BuyUpgrade")
local setPaint: RemoteFunction = remote("RemoteFunction", "SetPaint")
remote("RemoteEvent", "GarageChanged")
remotes.Parent = shared

local VehicleConfig = require(shared.VehicleConfig)
local VehicleService = require(script.Parent.VehicleService)

-- 6 requests at once, then 2 a second.
local buckets: { [Player]: { tokens: number, at: number } } = {}
local function allowed(player: Player): boolean
	local now = os.clock()
	local bucket = buckets[player] or { tokens = 6, at = now }
	bucket.tokens = math.min(6, bucket.tokens + (now - bucket.at) * 2)
	bucket.at = now
	buckets[player] = bucket
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

getGarage.OnServerInvoke = function(player: Player)
	return if allowed(player) then VehicleService.garage(player) else nil
end

buyUpgrade.OnServerInvoke = function(player: Player, vehicleId: unknown, kind: unknown, expectedLevel: unknown)
	if not allowed(player) then
		return { Ok = false, Reason = "TooFast" }
	elseif type(vehicleId) ~= "string" or (kind ~= "Engine" and kind ~= "Suspension") or type(expectedLevel) ~= "number" then
		return { Ok = false, Reason = "BadRequest" }
	end
	return VehicleService.buyUpgrade(player, vehicleId, kind :: any, expectedLevel)
end

setPaint.OnServerInvoke = function(player: Player, vehicleId: unknown, paintId: unknown)
	if not allowed(player) then
		return { Ok = false, Reason = "TooFast" }
	elseif type(vehicleId) ~= "string" or type(paintId) ~= "string" then
		return { Ok = false, Reason = "BadRequest" }
	end
	return VehicleService.setPaint(player, vehicleId, paintId)
end

local function joined(player: Player)
	VehicleService.playerJoined(player)
	local test = VehicleConfig.StudioTestVehicle
	if RunService:IsStudio() and test ~= "" then
		VehicleService.grant(player, test)
		local character = player.Character or player.CharacterAdded:Wait()
		local root = character:WaitForChild("HumanoidRootPart") :: BasePart
		task.wait(1)
		VehicleService.spawn(player, test, CFrame.new(root.Position + Vector3.new(14, 1, 0)))
	end
end

Players.PlayerAdded:Connect(joined)
for _, player in Players:GetPlayers() do
	task.spawn(joined, player)
end
Players.PlayerRemoving:Connect(function(player)
	buckets[player] = nil
	VehicleService.playerLeft(player)
end)

VehicleService.start()
