--!strict
-- ServerScriptService.TimberVehicles.VehicleRig
-- Turns an imported vehicle model into a drivable one. It works from the mesh names in the
-- .fbx files (<Model>_Wheel_FL, <Model>_Bed, ...), so every truck uses the same code.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shared = ReplicatedStorage:WaitForChild("TimberVehicles")
local VehicleConfig = require(shared.VehicleConfig)

local VehicleRig = {}

local SPRING_LENGTH = 2 -- studs between the spring mount and the axle at normal height
local SEATED_HEIGHT = 3.75 -- studs from the seat to the top of a sitting player's head

export type Wheel = { code: string, spring: SpringConstraint, axle: CylindricalConstraint }
export type Rig = {
	model: Model,
	chassis: BasePart,
	seat: VehicleSeat,
	prompt: ProximityPrompt,
	loadZone: CFrame, -- relative to the chassis
	loadSize: Vector3,
	exitOffset: CFrame, -- relative to the chassis
	paintParts: { MeshPart | BasePart },
	wheels: { Wheel },
}

type Bounds = { min: Vector3, max: Vector3 }

local function boundsOf(parts: { BasePart }, frame: CFrame): Bounds
	local min, max = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, part in parts do
		local rel = frame:ToObjectSpace(part.CFrame)
		local x, y, z = rel.XVector, rel.YVector, rel.ZVector
		local half = part.Size / 2
		local extent = Vector3.new(
			math.abs(x.X) * half.X + math.abs(y.X) * half.Y + math.abs(z.X) * half.Z,
			math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z,
			math.abs(x.Z) * half.X + math.abs(y.Z) * half.Y + math.abs(z.Z) * half.Z
		)
		min = min:Min(rel.Position - extent)
		max = max:Max(rel.Position + extent)
	end
	return { min = min, max = max }
end

local function weld(chassis: BasePart, part: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Name = "BodyWeld"
	w.Part0 = chassis
	w.Part1 = part
	w.Parent = part
end

local function steers(code: string): boolean
	return code:match("^F") ~= nil or code:match("^M2") ~= nil
end

-- A fixed axle in the middle only carries weight, it does not drive or brake.
local function rollsFree(code: string): boolean
	return code:match("^M") ~= nil and not steers(code)
end

function VehicleRig.build(model: Model, vehicleId: string): Rig
	local driving = VehicleConfig.Driving

	-- 1. Sort the meshes by the part of the name after "<Model>_".
	local byName: { [string]: BasePart } = {}
	local wheelMeshes: { [string]: BasePart } = {}
	local wheelExtras: { [string]: { BasePart } } = {} -- snow chains, turn with their wheel
	local bodyParts: { BasePart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local short = d.Name
			if short:sub(1, #vehicleId + 1) == vehicleId .. "_" then
				short = short:sub(#vehicleId + 2)
			end
			byName[short] = d
			-- FL, MR, ... and M2L/M2R for a second front axle
			local code = short:match("^Wheel_(%u%d?%u)$")
			local extra = short:match("^SnowChain_(%u%d?%u)$")
			if code then
				wheelMeshes[code] = d
			elseif extra then
				local list = wheelExtras[extra] or {}
				table.insert(list, d)
				wheelExtras[extra] = list
			else
				table.insert(bodyParts, d)
			end
		end
	end
	local fl, fr = wheelMeshes.FL, wheelMeshes.FR
	local rl, rr = wheelMeshes.RL, wheelMeshes.RR
	local bed, steeringWheel = byName.Bed, byName.SteeringWheel
	assert(fl and fr and rl and rr, `{vehicleId}: missing Wheel_FL, FR, RL or RR`)
	assert(bed and steeringWheel, `{vehicleId}: missing Bed or SteeringWheel`)
	for code in wheelExtras do
		assert(wheelMeshes[code], `{vehicleId}: SnowChain_{code} has no Wheel_{code}`)
	end

	-- 2. The truck's own frame, taken from the wheels, so the import rotation does not matter.
	local front = (fl.Position + fr.Position) / 2
	local rear = (rl.Position + rr.Position) / 2
	local forward = ((front - rear) * Vector3.new(1, 0, 1)).Unit
	local frame = CFrame.lookAlong((front + rear) / 2, forward)
	local track = math.abs(frame:PointToObjectSpace(fr.Position).X - frame:PointToObjectSpace(fl.Position).X)
	local wheelBase = (front - rear).Magnitude
	local radius = math.max(fl.Size.X, fl.Size.Y, fl.Size.Z) / 2
	local ground = -radius

	-- The truck turns around its fixed axles, mostly the one with the most grip. The driver
	-- script points every steering wheel at the same turning circle, using its place from here.
	local fixedZ, fixedGrip = 0, 0
	for code, mesh in wheelMeshes do
		if not steers(code) then
			local grip = if rollsFree(code) then driving.MiddleWheelFriction else driving.WheelFriction
			fixedZ += frame:PointToObjectSpace(mesh.Position).Z * grip
			fixedGrip += grip
		end
	end
	local pivotZ = fixedZ / fixedGrip
	local steerBase = pivotZ - frame:PointToObjectSpace(front).Z

	-- 3. Chassis: carries all the weight, low down so trucks do not tip.
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(track * 0.6, 0.6, wheelBase)
	chassis.CFrame = frame * CFrame.new(0, 0.4, 0)
	chassis.Transparency = 1
	chassis.CanCollide = false
	chassis.CanTouch = false
	chassis.CanQuery = false
	chassis.RootPriority = 127 -- otherwise sitting down moves the truck to the player
	local volume = chassis.Size.X * chassis.Size.Y * chassis.Size.Z
	chassis.CustomPhysicalProperties = PhysicalProperties.new(math.clamp(driving.ChassisMass / volume, 0.01, 100), 0.5, 0)
	chassis.Parent = model
	model.PrimaryPart = chassis

	for _, part in bodyParts do
		part.Anchored = false
		part.CanCollide = false
		part.CanTouch = false
		part.Massless = true
		weld(chassis, part)
	end

	local boxes: { Part } = {}
	local function box(name: string, min: Vector3, max: Vector3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = (max - min):Max(Vector3.one * 0.1)
		p.CFrame = frame * CFrame.new((min + max) / 2)
		p.Transparency = 1
		p.Massless = true
		p.CanTouch = false
		p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.4, 0, 1, 1)
		weld(chassis, p)
		p.Parent = model
		table.insert(boxes, p)
		return p
	end

	-- 4. Simple collision boxes: lower body, cab, hood and an open load bed.
	local body = boundsOf({ byName.Body_Paint or bed }, frame)
	local bedBox = boundsOf({ bed }, frame)
	local bedFloor = VehicleConfig.BedFloors[vehicleId]
	local floorY = if bedFloor then ground + bedFloor else bedBox.min.Y + 0.55
	box("BodyBox", Vector3.new(body.min.X, 0.5, body.min.Z), Vector3.new(body.max.X, floorY, body.max.Z))
	-- the bed can stick out behind or beside the painted body
	box("BedFloor", Vector3.new(bedBox.min.X, floorY - 0.4, bedBox.min.Z), Vector3.new(bedBox.max.X, floorY, bedBox.max.Z))
	local wall = 0.35
	local top = math.max(bedBox.max.Y, floorY + 0.3)
	box("BedWall_L", Vector3.new(bedBox.min.X, floorY, bedBox.min.Z), Vector3.new(bedBox.min.X + wall, top, bedBox.max.Z))
	box("BedWall_R", Vector3.new(bedBox.max.X - wall, floorY, bedBox.min.Z), Vector3.new(bedBox.max.X, top, bedBox.max.Z))
	box("BedWall_F", Vector3.new(bedBox.min.X, floorY, bedBox.min.Z), Vector3.new(bedBox.max.X, top, bedBox.min.Z + wall))
	if byName.Tailgate then
		local gate = boundsOf({ byName.Tailgate }, frame)
		box("TailgateWall", Vector3.new(gate.min.X, floorY, gate.min.Z), gate.max)
	end
	if byName.Interior then
		local cab = boundsOf({ byName.Interior }, frame)
		box("CabBox", Vector3.new(cab.min.X, floorY, cab.min.Z), cab.max)
	end
	if byName.Hood then
		local hood = boundsOf({ byName.Hood }, frame)
		box("HoodBox", Vector3.new(hood.min.X, math.min(floorY, hood.min.Y), hood.min.Z), hood.max)
	end

	-- "Bed" is the name LogHarness looks for.
	local bedZone = box("Bed", Vector3.new(bedBox.min.X, floorY - 0.1, bedBox.min.Z), Vector3.new(bedBox.max.X, floorY, bedBox.max.Z))
	bedZone.CanCollide = false
	bedZone.CanQuery = false
	local zoneMin = Vector3.new(bedBox.min.X, floorY, bedBox.min.Z)
	local zoneMax = Vector3.new(bedBox.max.X, top + 5, bedBox.max.Z)

	-- 5. Wheels: a cylinder that rolls and slides up and down, with a spring.
	local wheels: { Wheel } = {}
	for code, mesh in wheelMeshes do
		local centre = frame:PointToObjectSpace(mesh.Position)
		local wheelRadius = math.max(mesh.Size.X, mesh.Size.Y, mesh.Size.Z) / 2
		local width = math.min(mesh.Size.X, mesh.Size.Y, mesh.Size.Z)

		local roller = Instance.new("Part")
		roller.Name = "Roller_" .. code
		roller.Shape = Enum.PartType.Cylinder
		roller.Size = Vector3.new(width, wheelRadius * 2, wheelRadius * 2)
		roller.CFrame = frame * CFrame.new(centre)
		roller.Transparency = 1
		roller.CanTouch = false
		local rollerVolume = math.pi * wheelRadius ^ 2 * width
		local grip = if rollsFree(code) then driving.MiddleWheelFriction else driving.WheelFriction
		roller.CustomPhysicalProperties =
			PhysicalProperties.new(math.clamp(driving.WheelMass / rollerVolume, 0.01, 100), grip, 0, 100, 1)
		roller.Parent = model

		local rolling = { mesh }
		for _, extra in wheelExtras[code] or {} do
			table.insert(rolling, extra)
		end
		for _, part in rolling do
			part.Anchored = false
			part.CanCollide = false
			part.CanTouch = false
			part.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Name = "WheelWeld"
			w.Part0 = roller
			w.Part1 = part
			w.Parent = part
		end

		-- the wheels sit inside the body boxes, so they must not push against them
		for _, other in boxes do
			local skip = Instance.new("NoCollisionConstraint")
			skip.Part0 = roller
			skip.Part1 = other
			skip.Parent = roller
		end

		local hub = Instance.new("Attachment")
		hub.Name = "Hub"
		hub.Parent = roller

		-- X axis up (the wheel slides along it), Y axis along the axle.
		local mount = Instance.new("Attachment")
		mount.Name = "Steer_" .. code
		mount.CFrame = chassis.CFrame:ToObjectSpace(
			CFrame.fromMatrix((frame * CFrame.new(centre)).Position, frame.UpVector, frame.RightVector)
		)
		mount:SetAttribute("Rest", mount.CFrame)
		if steers(code) then
			mount:SetAttribute("SteerAhead", pivotZ - centre.Z)
			mount:SetAttribute("SteerSide", centre.X)
		end
		mount.Parent = chassis

		local axle = Instance.new("CylindricalConstraint")
		axle.Name = "Axle_" .. code
		axle.Attachment0 = mount
		axle.Attachment1 = hub
		axle.InclinationAngle = 90
		axle.LimitsEnabled = true
		axle.LowerLimit = -driving.SuspensionTravel
		axle.UpperLimit = driving.SuspensionTravel
		axle.AngularActuatorType = Enum.ActuatorType.Motor
		axle.AngularVelocity = 0
		axle.MotorMaxAngularAcceleration = math.huge
		if rollsFree(code) then
			axle.MotorMaxTorque = 0
			axle:SetAttribute("RollsFree", true)
		end
		axle.Parent = chassis

		local springMount = Instance.new("Attachment")
		springMount.Name = "Spring_" .. code
		springMount.CFrame = chassis.CFrame:ToObjectSpace(frame * CFrame.new(centre + Vector3.new(0, SPRING_LENGTH, 0)))
		springMount.Parent = chassis

		local spring = Instance.new("SpringConstraint")
		spring.Name = "Suspension_" .. code
		spring.Attachment0 = springMount
		spring.Attachment1 = hub
		spring.Parent = chassis

		table.insert(wheels, { code = code, spring = spring, axle = axle })
	end

	-- 6. Driver seat behind the steering wheel.
	local wheelAt = frame:PointToObjectSpace(steeringWheel.Position)
	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriverSeat"
	seat.Size = Vector3.new(1.6, 0.4, 1.6)
	-- low enough that the driver's head stays under the roof
	local seatY = wheelAt.Y - 1.35
	if byName.Headliner then
		local roof = boundsOf({ byName.Headliner }, frame).min.Y
		seatY = math.clamp(roof - SEATED_HEIGHT - seat.Size.Y / 2, seatY - 0.9, seatY)
	end
	seat.CFrame = frame * CFrame.new(wheelAt.X, seatY, wheelAt.Z + 1.7)
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false -- only the prompt seats players
	seat.Massless = true
	seat.HeadsUpDisplay = false
	seat.MaxSpeed = 0
	seat.Torque = 0
	weld(chassis, seat)
	seat.Parent = model

	local promptAt = Instance.new("Attachment")
	promptAt.Name = "DrivePrompt"
	promptAt.CFrame = chassis.CFrame:ToObjectSpace(frame * CFrame.new(body.min.X - 0.3, wheelAt.Y, wheelAt.Z + 1))
	promptAt.Parent = chassis
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Drive"
	prompt.ObjectText = VehicleConfig.Vehicles[vehicleId].DisplayName
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Parent = promptAt

	-- 7. Paint.
	local paintParts = {}
	for short in VehicleConfig.PaintParts do
		if byName[short] then
			table.insert(paintParts, byName[short])
		end
	end

	model:SetAttribute("WheelRadius", radius)
	model:SetAttribute("WheelBase", steerBase)
	model:SetAttribute("HalfTrack", track / 2)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(model, "Truck")
	CollectionService:AddTag(model, "TimberVehicle")

	return {
		model = model,
		chassis = chassis,
		seat = seat,
		prompt = prompt,
		loadZone = chassis.CFrame:ToObjectSpace(frame * CFrame.new((zoneMin + zoneMax) / 2)),
		loadSize = zoneMax - zoneMin,
		exitOffset = chassis.CFrame:ToObjectSpace(frame * CFrame.new(body.min.X - 2.5, ground + 3.2, wheelAt.Z + 1)),
		paintParts = paintParts,
		wheels = wheels,
	}
end

-- Sets the springs so the truck rides `sag` studs lower and `stiffness` times harder.
function VehicleRig.setSuspension(rig: Rig, stiffness: number, sag: number, cargoMass: number)
	local driving = VehicleConfig.Driving
	local share = (driving.ChassisMass + cargoMass) / #rig.wheels
	local base = driving.ChassisMass / #rig.wheels * workspace.Gravity / driving.SpringSag
	local k = base * stiffness
	for _, wheel in rig.wheels do
		wheel.spring.Stiffness = k
		wheel.spring.Damping = 2 * driving.SpringDamping * math.sqrt(k * share)
		wheel.spring.FreeLength = SPRING_LENGTH - sag + share * workspace.Gravity / k
	end
end

-- Parked: wheels held still. The driver's client takes over while someone drives.
function VehicleRig.park(rig: Rig)
	for _, wheel in rig.wheels do
		if not rollsFree(wheel.code) then
			wheel.axle.AngularVelocity = 0
			wheel.axle.MotorMaxTorque = VehicleConfig.Driving.ParkTorque
		end
	end
end

-- nil puts the factory colours back.
function VehicleRig.setPaint(rig: Rig, color: Color3?)
	for _, part in rig.paintParts do
		if part:GetAttribute("StockColor") == nil then
			part:SetAttribute("StockColor", part.Color)
			if part:IsA("MeshPart") then
				part:SetAttribute("StockTexture", part.TextureID)
			end
		end
		local surface = part:FindFirstChildOfClass("SurfaceAppearance")
		if surface and part:GetAttribute("StockTint") == nil then
			part:SetAttribute("StockTint", surface.Color)
		end
		-- The palette texture hides Color, so painted parts drop it.
		if part:IsA("MeshPart") then
			part.TextureID = if color then "" else part:GetAttribute("StockTexture") :: string
		end
		part.Color = color or part:GetAttribute("StockColor") :: Color3
		if surface then
			surface.Color = color or part:GetAttribute("StockTint") :: Color3
		end
	end
end

return VehicleRig
