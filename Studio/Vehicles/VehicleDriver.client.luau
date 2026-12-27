--!strict
-- StarterPlayerScripts.VehicleDriver
-- Drives the truck the local player is sitting in. The server sets the stats as attributes
-- on the vehicle; this turns them into wheel speed, wheel force and steering.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local VehicleConfig = require(ReplicatedStorage:WaitForChild("TimberVehicles"):WaitForChild("VehicleConfig") :: ModuleScript) :: any
local driving = VehicleConfig.Driving
local player = Players.LocalPlayer

type Truck = {
	model: Model,
	seat: VehicleSeat,
	chassis: BasePart,
	axles: { CylindricalConstraint }, -- the ones that drive and brake
	wheelCount: number,
	steer: { [Attachment]: { rest: CFrame, ahead: number, side: number } },
	angle: number,
}
local truck: Truck? = nil

local function number(model: Model, name: string, default: number): number
	local value = model:GetAttribute(name)
	return if type(value) == "number" then value else default
end

local function setWheels(t: Truck, speed: number, force: number)
	local radius = number(t.model, "WheelRadius", 1.4)
	for _, axle in t.axles do
		axle.AngularVelocity = -speed / radius
		axle.MotorMaxTorque = force * radius / #t.axles
	end
end

-- `degrees` is the angle of the inner front wheel. The others get the angle that rolls around
-- the same centre, otherwise the tyres fight each other and eat the engine power.
local function setSteering(t: Truck, degrees: number)
	t.angle = degrees
	local turn = math.tan(math.rad(degrees))
	local curve = turn / (number(t.model, "WheelBase", 10) + math.abs(turn) * number(t.model, "HalfTrack", 3))
	for attachment, wheel in t.steer do
		attachment.CFrame = wheel.rest * CFrame.Angles(-math.atan(curve * wheel.ahead / (1 - curve * wheel.side)), 0, 0) -- X points up
	end
	t.model:SetAttribute("SteerAngle", degrees)
end

local function leave()
	local t = truck
	truck = nil
	if t and t.model.Parent then
		setSteering(t, 0)
		for _, axle in t.axles do
			axle.AngularVelocity = 0
			axle.MotorMaxTorque = driving.ParkTorque
		end
	end
end

local function enter(seat: VehicleSeat)
	local model = seat:FindFirstAncestorOfClass("Model")
	local chassis = model and model:FindFirstChild("Chassis")
	if not model or not chassis or not chassis:IsA("BasePart") then
		return
	end
	local axles, steer, wheelCount = {}, {}, 0
	for _, d in chassis:GetChildren() do
		if d:IsA("CylindricalConstraint") then
			wheelCount += 1
			if not d:GetAttribute("RollsFree") then
				table.insert(axles, d)
			end
		elseif d:IsA("Attachment") and d:GetAttribute("SteerAhead") then
			steer[d] = {
				rest = d:GetAttribute("Rest") :: CFrame,
				ahead = d:GetAttribute("SteerAhead") :: number,
				side = d:GetAttribute("SteerSide") :: number,
			}
		end
	end
	truck = { model = model, seat = seat, chassis = chassis, axles = axles, wheelCount = wheelCount, steer = steer, angle = 0 }
end

RunService.PreSimulation:Connect(function(dt)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if truck and (truck.seat ~= seat or not truck.model.Parent) then
		leave()
	end
	if not truck then
		if seat and seat:IsA("VehicleSeat") and seat.Name == "DriverSeat" then
			local model = seat:FindFirstAncestorOfClass("Model")
			if model and CollectionService:HasTag(model, "TimberVehicle") then
				enter(seat)
			end
		end
		if not truck then
			return
		end
	end

	local t = truck :: Truck
	local model, chassis = t.model, t.chassis
	local look = chassis.CFrame.LookVector
	local speed = chassis.AssemblyLinearVelocity:Dot(look)
	local throttle, steer = t.seat.ThrottleFloat, t.seat.SteerFloat
	-- Roblox gives 0.71 of each when both are held; undo that so turning costs no speed.
	local largest = math.max(math.abs(throttle), math.abs(steer))
	if largest > 0 then
		local scale = math.sqrt(throttle * throttle + steer * steer) / largest
		throttle = math.clamp(throttle * scale, -1, 1)
		steer = math.clamp(steer * scale, -1, 1)
	end
	local topSpeed = number(model, "CurrentTopSpeed", 0)
	local acceleration = number(model, "CurrentAcceleration", 0)
	local mass = chassis.AssemblyMass + number(model, "CargoMass", 0) + t.wheelCount * driving.WheelMass * 1.5

	-- Engine and brakes
	if math.abs(throttle) < 0.05 then
		-- roll out, then hold still
		setWheels(t, 0, mass * (if math.abs(speed) < 3 then driving.BrakePower else driving.CoastPower))
	elseif speed * throttle < 0 and math.abs(speed) > 3 then
		setWheels(t, 0, mass * driving.BrakePower)
	else
		local direction = math.sign(throttle)
		local limit = if direction > 0 then topSpeed else topSpeed * driving.ReverseSpeed
		-- Enough extra force to hold the truck on a slope, so hills never trap a heavy load.
		local slope = math.max(0, workspace.Gravity * look.Y * direction)
		setWheels(t, limit * throttle, mass * (acceleration + slope))
	end

	-- Steering
	local grip = math.deg(math.atan(number(model, "WheelBase", 10) * driving.CorneringGrip / math.max(1, speed * speed)))
	local limit = math.min(driving.MaxSteerDegrees * number(model, "SteerScale", 1), grip)
	local step = driving.SteerDegreesPerSecond * number(model, "SteerSpeedScale", 1) * dt
	setSteering(t, t.angle + math.clamp(steer * limit - t.angle, -step, step))
end)
