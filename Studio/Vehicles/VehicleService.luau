--!strict
-- ServerScriptService.TimberVehicles.VehicleService
-- Spawning, load weight, upgrades and paint. Other server scripts use:
--   VehicleService.grant(player, vehicleId)          own it (dealership)
--   VehicleService.spawn(player, vehicleId, cframe)  put an owned vehicle in the world
--   VehicleService.removeAll(player)                 lose every vehicle (rebirth)
-- Models come from ServerStorage.VehicleModels.<vehicleId>.

local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local shared = ReplicatedStorage:WaitForChild("TimberVehicles")
local VehicleConfig = require(shared.VehicleConfig)
local VehicleStats = require(shared.VehicleStats)
local VehicleRig = require(script.Parent.VehicleRig)
local VehicleData = require(script.Parent.VehicleData)
local garageChanged = shared:WaitForChild("Remotes"):WaitForChild("GarageChanged") :: RemoteEvent

local VehicleService = {}

export type Result = { Ok: boolean, Reason: string?, Garage: any }
type Active = { rig: VehicleRig.Rig, id: string, owner: Player }
local active: { [Model]: Active } = {}

-- Gamepass ------------------------------------------------------------------

-- Asked every time, never stored: a free trial or a refund can end ownership.
function VehicleService.ownsPaint(player: Player): boolean
	local passId = VehicleConfig.PaintGamepassId
	if passId == 0 then
		return RunService:IsStudio() and VehicleConfig.FreePaintInStudio
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)
	return ok and owns
end

-- Garage --------------------------------------------------------------------

function VehicleService.garage(player: Player): any
	local garage = VehicleData.garage(player)
	return {
		Ready = garage ~= nil,
		OwnsPaint = VehicleService.ownsPaint(player),
		Vehicles = if garage then garage.Vehicles else {},
	}
end

local function sendGarage(player: Player)
	garageChanged:FireClient(player, VehicleService.garage(player))
end

function VehicleService.grant(player: Player, vehicleId: string): boolean
	local garage = VehicleData.garage(player)
	if not garage or not VehicleConfig.Vehicles[vehicleId] or garage.Vehicles[vehicleId] then
		return false
	end
	garage.Vehicles[vehicleId] = { Engine = 0, Suspension = 0, Paint = VehicleConfig.StockPaint }
	VehicleData.changed(player)
	task.spawn(sendGarage, player)
	return true
end

-- Vehicles in the world -----------------------------------------------------

local function measureLoad(rig: VehicleRig.Rig): (number, number, number)
	local logs = CollectionService:GetTagged("Log")
	if #logs == 0 then
		return 0, 0, 0
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = logs
	local zone = rig.chassis.CFrame * rig.loadZone
	local half = rig.loadSize / 2
	local seen: { [Instance]: boolean } = {}
	local weight, mass, count = 0, 0, 0
	for _, part in workspace:GetPartBoundsInBox(zone, rig.loadSize, params) do
		local log: Instance? = part
		while log and not CollectionService:HasTag(log, "Log") do
			log = log.Parent
		end
		local at = zone:PointToObjectSpace(part.Position)
		local inside = math.abs(at.X) <= half.X and math.abs(at.Y) <= half.Y and math.abs(at.Z) <= half.Z
		if log and inside then
			if part.AssemblyRootPart ~= rig.chassis.AssemblyRootPart then
				mass += part.Mass -- strapped logs already count in the truck's own mass
			end
			if not seen[log] then
				seen[log] = true
				count += 1
				local treeType = log:GetAttribute("TreeType")
				local own = log:GetAttribute("LogWeight")
				weight += if type(own) == "number"
					then own
					else VehicleConfig.LogWeights[treeType :: any] or VehicleConfig.DefaultLogWeight
			end
		end
	end
	return weight, mass, count
end

local function refresh(entry: Active, force: boolean?)
	local model, rig = entry.rig.model, entry.rig
	local owned = VehicleData.owned(entry.owner, entry.id)
	if not owned then
		return
	end
	local load, cargoMass, count = measureLoad(rig)
	if not force and load == model:GetAttribute("Load") and math.abs(cargoMass - (model:GetAttribute("CargoMass") :: number)) < 0.1 then
		return
	end
	local stats = VehicleStats.compute(entry.id, owned.Engine, owned.Suspension)
	local effect = VehicleStats.loadEffect(load, stats.MaxLoad)
	model:SetAttribute("EngineLevel", owned.Engine)
	model:SetAttribute("SuspensionLevel", owned.Suspension)
	model:SetAttribute("TopSpeed", stats.TopSpeed)
	model:SetAttribute("Acceleration", stats.Acceleration)
	model:SetAttribute("MaxLoad", stats.MaxLoad)
	model:SetAttribute("Load", load)
	model:SetAttribute("LogCount", count)
	model:SetAttribute("CargoMass", cargoMass)
	model:SetAttribute("LoadRatio", effect.Ratio)
	model:SetAttribute("Overloaded", effect.Ratio > 1)
	model:SetAttribute("CurrentTopSpeed", stats.TopSpeed * effect.Speed)
	model:SetAttribute("CurrentAcceleration", stats.Acceleration * effect.Acceleration)
	model:SetAttribute("SteerScale", effect.SteerAngle)
	model:SetAttribute("SteerSpeedScale", effect.SteerSpeed)
	VehicleRig.setSuspension(rig, effect.Stiffness, effect.Sag, cargoMass)

	local occupant = rig.seat.Occupant
	local driver = occupant and Players:GetPlayerFromCharacter(occupant.Parent :: Model)
	if driver then
		driver:SetAttribute("TruckVolume", load)
		driver:SetAttribute("TruckCapacity", stats.MaxLoad)
		driver:SetAttribute("LogsCarried", count)
	end
end

local function applyPaint(entry: Active, allowed: boolean)
	local owned = VehicleData.owned(entry.owner, entry.id)
	local paint = if owned and allowed then VehicleStats.paint(owned.Paint) else nil
	VehicleRig.setPaint(entry.rig, if paint then paint.Color else nil)
	entry.rig.model:SetAttribute("PaintId", if paint then paint.Id else VehicleConfig.StockPaint)
end

local function eachActive(player: Player, vehicleId: string?, action: (Active) -> ())
	for _, entry in table.clone(active) do
		if entry.owner == player and (vehicleId == nil or entry.id == vehicleId) then
			action(entry)
		end
	end
end

function VehicleService.despawn(model: Model)
	active[model] = nil
	model:Destroy()
end

function VehicleService.spawn(player: Player, vehicleId: string, at: CFrame): Model?
	if not VehicleData.owned(player, vehicleId) then
		return nil
	end
	local models = ServerStorage:FindFirstChild("VehicleModels")
	local template = models and models:FindFirstChild(vehicleId)
	if not template or not template:IsA("Model") then
		warn(`[Vehicles] ServerStorage.VehicleModels.{vehicleId} is missing`)
		return nil
	end
	eachActive(player, vehicleId, function(entry)
		VehicleService.despawn(entry.rig.model)
	end)

	local model = template:Clone()
	local rig = VehicleRig.build(model, vehicleId)
	local entry: Active = { rig = rig, id = vehicleId, owner = player }
	model.Name = vehicleId
	model:SetAttribute("VehicleId", vehicleId)
	model:SetAttribute("OwnerUserId", player.UserId)
	VehicleRig.park(rig)
	model:PivotTo(at)
	model.Parent = workspace
	active[model] = entry
	refresh(entry, true)
	applyPaint(entry, VehicleService.ownsPaint(player))
	model.Destroying:Once(function()
		active[model] = nil
	end)

	rig.prompt.Triggered:Connect(function(who)
		local character = who.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 or humanoid.SeatPart or rig.seat.Occupant then
			return
		end
		if VehicleConfig.Driving.OnlyOwnerCanDrive and who ~= player then
			return
		end
		rig.seat:Sit(humanoid)
	end)

	local lastDriver: Player? = nil
	rig.seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = rig.seat.Occupant
		rig.prompt.Enabled = occupant == nil
		if lastDriver then
			lastDriver:SetAttribute("TruckVolume", nil)
			lastDriver:SetAttribute("TruckCapacity", nil)
			lastDriver:SetAttribute("LogsCarried", nil)
			-- Step out beside the door instead of inside the cab.
			local character = lastDriver.Character
			if character and character.PrimaryPart and character.Parent then
				local out = rig.chassis.CFrame * rig.exitOffset
				task.delay(0.1, function()
					if character.Parent and rig.chassis.Parent then
						character:PivotTo(CFrame.new(out.Position) * CFrame.Angles(0, select(2, out:ToOrientation()), 0))
					end
				end)
			end
		end
		lastDriver = if occupant then Players:GetPlayerFromCharacter(occupant.Parent :: Model) else nil
		if lastDriver then
			rig.seat:SetNetworkOwner(lastDriver)
			for _, wheel in rig.wheels do
				local roller = wheel.axle.Attachment1 and wheel.axle.Attachment1.Parent
				if roller and roller:IsA("BasePart") then
					roller:SetNetworkOwner(lastDriver)
				end
			end
		elseif rig.chassis:IsDescendantOf(workspace) then
			rig.seat:SetNetworkOwnershipAuto()
		end
		refresh(entry, true)
	end)
	return model
end

-- Upgrades and paint --------------------------------------------------------

local function result(player: Player, reason: string?): Result
	return { Ok = reason == nil, Reason = reason, Garage = VehicleService.garage(player) }
end

function VehicleService.buyUpgrade(player: Player, vehicleId: string, kind: VehicleStats.Kind, expectedLevel: number): Result
	local owned = VehicleData.owned(player, vehicleId)
	if not VehicleData.isReady(player) then
		return result(player, "NotReady")
	elseif not owned then
		return result(player, "NotOwned")
	end
	local level = if kind == "Engine" then owned.Engine else owned.Suspension
	local price = VehicleStats.nextPrice(vehicleId, kind, level)
	if not price then
		return result(player, "MaxLevel")
	elseif expectedLevel ~= level + 1 then
		return result(player, "Changed")
	end
	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Cash")
	if not cash or not cash:IsA("IntValue") or cash.Value < price then
		return result(player, "NotEnoughCash")
	end
	-- Nothing above waits, so the check and the payment cannot be split by a second request.
	cash.Value -= price
	if kind == "Engine" then
		owned.Engine += 1
	else
		owned.Suspension += 1
	end
	VehicleData.changed(player)
	eachActive(player, vehicleId, function(entry)
		refresh(entry, true)
	end)
	task.spawn(sendGarage, player)
	return result(player)
end

function VehicleService.setPaint(player: Player, vehicleId: string, paintId: string): Result
	local paint = VehicleStats.paint(paintId)
	if paint then
		paintId = paint.Id -- custom colours always in capitals
	end
	if paintId ~= VehicleConfig.StockPaint and not paint then
		return result(player, "BadRequest")
	elseif not VehicleData.isReady(player) then
		return result(player, "NotReady")
	end
	local ownsPaint = VehicleService.ownsPaint(player)
	if paintId ~= VehicleConfig.StockPaint and not ownsPaint then
		return result(player, "NeedsGamepass")
	end
	local owned = VehicleData.owned(player, vehicleId)
	if not owned then
		return result(player, "NotOwned")
	end
	if owned.Paint ~= paintId then
		owned.Paint = paintId
		VehicleData.changed(player)
		eachActive(player, vehicleId, function(entry)
			applyPaint(entry, ownsPaint)
		end)
		task.spawn(sendGarage, player)
	end
	return result(player)
end

function VehicleService.removeAll(player: Player)
	local garage = VehicleData.garage(player)
	if not garage then
		return
	end
	garage.Era += 1
	garage.Vehicles = {}
	VehicleData.changed(player)
	eachActive(player, nil, function(entry)
		VehicleService.despawn(entry.rig.model)
	end)
	task.spawn(sendGarage, player)
end

-- Player and pass events ----------------------------------------------------

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
	if bought and passId == VehicleConfig.PaintGamepassId then
		eachActive(player, nil, function(entry)
			applyPaint(entry, true)
		end)
		sendGarage(player)
	end
end)

function VehicleService.playerJoined(player: Player)
	if VehicleData.load(player) then
		sendGarage(player)
	end
end

function VehicleService.playerLeft(player: Player)
	eachActive(player, nil, function(entry)
		VehicleService.despawn(entry.rig.model)
	end)
	VehicleData.unload(player)
end

function VehicleService.start()
	for _, problem in VehicleStats.checkRoles() do
		warn("[Vehicles] VehicleConfig breaks the category rule:", problem)
	end
	task.spawn(function()
		while true do
			task.wait(VehicleConfig.LoadCheckSeconds)
			for _, entry in table.clone(active) do
				if entry.rig.chassis:IsDescendantOf(workspace) then
					refresh(entry)
				end
			end
		end
	end)
end

return VehicleService
