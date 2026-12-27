--!strict
-- DriveThrough (ServerScriptService)
-- Vehicles drive straight through fences and felled power lines; players on foot are still blocked.
--
-- Obstacles: any Model named in OBSTACLE_NAMES, or anything tagged "DriveThrough".
-- Vehicles:  anything tagged with one of VEHICLE_TAGS, or the Model around a VehicleSeat.
-- Whoever sits in a vehicle, and all logs and crates (the cargo), pass through as well,
-- otherwise the load or the driver would hit the fence while the truck goes through it.

local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

local OBSTACLE_TAG = "DriveThrough"
local OBSTACLE_NAMES = { Fence = true, PowerLineFelled = true }
local VEHICLE_TAGS = { "Truck", "Vehicle", "Trailer", "Log", "Crate" }
-- Wires never collide with anything: a hull around a hanging wire would be a huge invisible wall.
local WIRE_NAMES = { PowerLine_WireSpan = true, PowerLineFelled_Wires = true }

local OBSTACLE_GROUP = "DriveThrough"
local VEHICLE_GROUP = "Vehicles"

for _, group in { OBSTACLE_GROUP, VEHICLE_GROUP } do
	if not PhysicsService:IsCollisionGroupRegistered(group) then
		PhysicsService:RegisterCollisionGroup(group)
	end
end
PhysicsService:CollisionGroupSetCollidable(OBSTACLE_GROUP, VEHICLE_GROUP, false)

local function setGroup(instance: Instance, group: string)
	if instance:IsA("BasePart") then
		instance.CollisionGroup = group
	end
end

-- Puts everything in `root`, now and later, in one collision group.
local assigned: { [Instance]: boolean } = {}
local function assign(root: Instance, group: string)
	if assigned[root] then
		return
	end
	assigned[root] = true
	setGroup(root, group)
	for _, descendant in root:GetDescendants() do
		setGroup(descendant, group)
	end
	root.DescendantAdded:Connect(function(descendant)
		setGroup(descendant, group)
	end)
	root.Destroying:Connect(function()
		assigned[root] = nil
	end)
end

local function onTagged(tag: string, group: string)
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		assign(instance, group)
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		assign(instance, group)
	end
end

onTagged(OBSTACLE_TAG, OBSTACLE_GROUP)
for _, tag in VEHICLE_TAGS do
	onTagged(tag, VEHICLE_GROUP)
end

local function hasVehicleTag(instance: Instance): boolean
	for _, tag in VEHICLE_TAGS do
		if CollectionService:HasTag(instance, tag) then
			return true
		end
	end
	return false
end

local function vehicleOf(part: Instance): Instance?
	local ancestor = part.Parent
	while ancestor and ancestor ~= workspace do
		if hasVehicleTag(ancestor) then
			return ancestor
		end
		ancestor = ancestor.Parent
	end
	return nil
end

local function inspect(instance: Instance)
	if instance:IsA("VehicleSeat") then
		local vehicle = vehicleOf(instance) or instance:FindFirstAncestorOfClass("Model")
		if vehicle and vehicle ~= workspace then
			assign(vehicle, VEHICLE_GROUP)
		end
	elseif instance:IsA("Model") and OBSTACLE_NAMES[instance.Name] then
		assign(instance, OBSTACLE_GROUP)
	elseif instance:IsA("BasePart") and WIRE_NAMES[instance.Name] then
		instance.CanCollide = false
		instance.CanTouch = false
		instance.CanQuery = false
	end
end

workspace.DescendantAdded:Connect(inspect)
for _, descendant in workspace:GetDescendants() do
	inspect(descendant)
end

-- The driver and passengers join the vehicle group while seated and get their own group back after.
local function watchCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	local before: { [BasePart]: string } = {}
	humanoid.Seated:Connect(function(isSeated, seat)
		if isSeated and seat and assigned[vehicleOf(seat) or seat:FindFirstAncestorOfClass("Model") or seat] then
			for _, descendant in character:GetDescendants() do
				if descendant:IsA("BasePart") and not before[descendant] then
					before[descendant] = descendant.CollisionGroup
					descendant.CollisionGroup = VEHICLE_GROUP
				end
			end
		elseif not isSeated then
			for part, group in before do
				part.CollisionGroup = group
			end
			table.clear(before)
		end
	end)
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
end

Players.PlayerAdded:Connect(watchPlayer)
for _, player in Players:GetPlayers() do
	watchPlayer(player)
end
