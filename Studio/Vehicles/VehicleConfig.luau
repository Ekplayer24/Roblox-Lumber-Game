--!strict
-- ReplicatedStorage.TimberVehicles.VehicleConfig
-- Every number for vehicle stats, upgrades, overloading and paint lives here.
-- All values are starting points for tuning.

local VehicleConfig = {}

-- PAINT GAMEPASS ----------------------------------------------------------
-- Paste the pass ID here once it exists (Creator Hub > Monetization > Passes).
-- While it is 0 nobody can use paint in the live game.
VehicleConfig.PaintGamepassId = 2133594213
-- Lets everyone try paint in Studio while the ID above is still 0.
VehicleConfig.FreePaintInStudio = true

-- VEHICLES ----------------------------------------------------------------
-- TopSpeed      studs per second (1 stud/s = 0.63 mph, so 90 is about 56 mph)
-- Acceleration  studs per second, per second
-- MaxLoad       log weight carried before the vehicle counts as overloaded
-- PriceScale    multiplies the upgrade prices below
-- Role          what it is best at within its Category: "Speed" or "Capacity"
export type VehicleInfo = {
	DisplayName: string,
	Category: string,
	Role: "Speed" | "Capacity",
	TopSpeed: number,
	Acceleration: number,
	MaxLoad: number,
	PriceScale: number,
}

VehicleConfig.Vehicles = {
	PupPickup = {
		DisplayName = "Pup Pickup", Category = "Pickup", Role = "Speed",
		TopSpeed = 90, Acceleration = 26, MaxLoad = 300, PriceScale = 1,
	},
	RanchPickup = {
		DisplayName = "Ranch Pickup", Category = "Pickup", Role = "Capacity",
		TopSpeed = 70, Acceleration = 19, MaxLoad = 500, PriceScale = 1.5,
	},
	BigHauler = {
		DisplayName = "Big Hauler", Category = "MediumHauler", Role = "Speed",
		TopSpeed = 76, Acceleration = 20, MaxLoad = 600, PriceScale = 2.5,
	},
	FlatbedRunner = {
		DisplayName = "Flatbed Runner", Category = "MediumHauler", Role = "Capacity",
		TopSpeed = 60, Acceleration = 14, MaxLoad = 900, PriceScale = 2.5,
	},
	MuleTruck = {
		DisplayName = "Mule Truck", Category = "MediumHauler", Role = "Capacity",
		TopSpeed = 62, Acceleration = 15, MaxLoad = 860, PriceScale = 2.5,
	},
	CrewHauler = {
		DisplayName = "Crew Hauler", Category = "MediumHauler", Role = "Speed",
		TopSpeed = 82, Acceleration = 22, MaxLoad = 520, PriceScale = 2.5,
	},
	DesertHauler = {
		DisplayName = "Desert Hauler", Category = "MediumHauler", Role = "Speed",
		TopSpeed = 88, Acceleration = 24, MaxLoad = 480, PriceScale = 3,
	},
	OffRoadHauler = {
		DisplayName = "Off-Road Hauler", Category = "MediumHauler", Role = "Capacity",
		TopSpeed = 56, Acceleration = 13, MaxLoad = 1050, PriceScale = 3,
	},
	MammothHauler = {
		DisplayName = "Mammoth Hauler", Category = "BigHauler", Role = "Capacity",
		TopSpeed = 55, Acceleration = 12, MaxLoad = 1200, PriceScale = 4,
	},
	ShadowHauler = {
		DisplayName = "Shadow Hauler", Category = "BigHauler", Role = "Speed",
		TopSpeed = 70, Acceleration = 17, MaxLoad = 850, PriceScale = 4,
	},
	YetiHauler = {
		DisplayName = "Yeti Hauler", Category = "BigHauler", Role = "Capacity",
		TopSpeed = 50, Acceleration = 11, MaxLoad = 1500, PriceScale = 5,
	},
} :: { [string]: VehicleInfo }

-- Height of the load bed floor above the ground, in studs, measured on the model.
-- Vehicles not listed use the bottom of their Bed mesh plus 0.55.
VehicleConfig.BedFloors = {
	PupPickup = 3.17, RanchPickup = 3.53,
	BigHauler = 4.7, FlatbedRunner = 4.25, MuleTruck = 4.27, CrewHauler = 3.97,
	DesertHauler = 4.42, OffRoadHauler = 4.57,
	MammothHauler = 4.74, ShadowHauler = 4.1, YetiHauler = 4.99,
} :: { [string]: number }

-- Studio only: gives each player this vehicle and drops it next to them, for testing.
-- "" turns it off. Does nothing in the live game.
VehicleConfig.StudioTestVehicle = ""

-- UPGRADES ----------------------------------------------------------------
-- Level 0 is stock. Each entry is the total bonus at that level, not an extra step.
-- Every vehicle gets the same bonuses, and they are kept smaller than the gap between
-- a category's speed vehicle and its capacity vehicle, so a maxed Ranch Pickup is still
-- slower than a stock Pup. The server prints a warning at start if an edit breaks that.
export type EngineLevel = { Price: number, TopSpeed: number, Acceleration: number }
export type SuspensionLevel = { Price: number, MaxLoad: number }

VehicleConfig.Upgrades = {
	Engine = {
		{ Price = 1500, TopSpeed = 1.07, Acceleration = 1.10 },
		{ Price = 3500, TopSpeed = 1.14, Acceleration = 1.20 },
		{ Price = 7500, TopSpeed = 1.20, Acceleration = 1.30 },
	} :: { EngineLevel },
	Suspension = {
		{ Price = 1500, MaxLoad = 1.13 },
		{ Price = 3500, MaxLoad = 1.26 },
		{ Price = 7500, MaxLoad = 1.40 },
	} :: { SuspensionLevel },
}

-- LOAD AND OVERLOAD -------------------------------------------------------
-- Load ratio = weight on board / MaxLoad. Nothing stops a player going past 1.
-- Values are blended between the three points and stay at the last one after that.
--   Speed, Acceleration   share of the normal value that is left
--   SteerAngle            share of the normal steering angle
--   SteerSpeed            how quickly the wheels follow the steering
--   Stiffness             how hard the springs are
--   Sag                   studs the body sits lower
export type LoadPoint = {
	Ratio: number, Speed: number, Acceleration: number,
	SteerAngle: number, SteerSpeed: number, Stiffness: number, Sag: number,
}
VehicleConfig.LoadCurve = {
	{ Ratio = 0, Speed = 1.00, Acceleration = 1.00, SteerAngle = 1.00, SteerSpeed = 1.00, Stiffness = 1.0, Sag = 0.00 },
	{ Ratio = 1, Speed = 0.60, Acceleration = 0.70, SteerAngle = 1.00, SteerSpeed = 0.85, Stiffness = 1.2, Sag = 0.20 },
	{ Ratio = 2, Speed = 0.25, Acceleration = 0.30, SteerAngle = 0.60, SteerSpeed = 0.30, Stiffness = 2.2, Sag = 0.45 },
} :: { LoadPoint }

-- Weight of one log piece, by tree name (same names as Config.Trees).
VehicleConfig.LogWeights = {
	["Pine (small)"] = 40, ["Dead Snag"] = 50, ["Oak"] = 60, ["Birch"] = 70,
	["Pine (medium)"] = 80, ["Shumard Oak"] = 90, ["Cedar"] = 100, ["Sakura"] = 110,
	["Pine (large)"] = 120, ["Ash"] = 130, ["Amur Cork"] = 140, ["Osakazuki"] = 160,
	["Hardwood"] = 170, ["Jacaranda"] = 200, ["Redwood"] = 300, ["Golden"] = 350,
	["Overwood"] = 500,
} :: { [string]: number }
VehicleConfig.DefaultLogWeight = 60
VehicleConfig.LoadCheckSeconds = 0.5

-- PAINT -------------------------------------------------------------------
-- Id is what gets saved, so never reuse or rename one. Name and Color are free to change.
export type Paint = { Id: string, Name: string, Color: Color3 }
VehicleConfig.StockPaint = "Stock"
VehicleConfig.Paints = {
	{ Id = "Cream", Name = "Cream", Color = Color3.fromRGB(226, 221, 205) },
	{ Id = "Graphite", Name = "Graphite", Color = Color3.fromRGB(58, 62, 68) },
	{ Id = "Black", Name = "Midnight Black", Color = Color3.fromRGB(24, 25, 28) },
	{ Id = "Silver", Name = "Silver", Color = Color3.fromRGB(158, 163, 168) },
	{ Id = "Red", Name = "Barn Red", Color = Color3.fromRGB(140, 38, 34) },
	{ Id = "Orange", Name = "Burnt Orange", Color = Color3.fromRGB(186, 92, 36) },
	{ Id = "Yellow", Name = "Work Yellow", Color = Color3.fromRGB(212, 164, 48) },
	{ Id = "Green", Name = "Forest Green", Color = Color3.fromRGB(38, 82, 58) },
	{ Id = "Olive", Name = "Olive", Color = Color3.fromRGB(96, 100, 62) },
	{ Id = "Teal", Name = "Teal", Color = Color3.fromRGB(38, 108, 112) },
	{ Id = "Blue", Name = "Lake Blue", Color = Color3.fromRGB(44, 84, 142) },
	{ Id = "Brown", Name = "Bark Brown", Color = Color3.fromRGB(92, 62, 42) },
} :: { Paint }

-- Meshes that count as body paint, after the "<Model>_" part of the name.
VehicleConfig.PaintParts = {
	Body_Paint = true, Hood = true, Tailgate = true, Tailgate_Accent = true,
	Door_L = true, Door_R = true, Door_RL = true, Door_RR = true,
	DropSide_L1 = true, DropSide_L2 = true, DropSide_L3 = true,
	DropSide_R1 = true, DropSide_R2 = true, DropSide_R3 = true,
} :: { [string]: boolean }

-- DRIVING FEEL ------------------------------------------------------------
VehicleConfig.Driving = {
	OnlyOwnerCanDrive = true,
	ReverseSpeed = 0.35, -- share of top speed
	BrakePower = 90, -- studs per second, per second
	CoastPower = 10,
	MaxSteerDegrees = 25, -- the models collide past this
	SteerDegreesPerSecond = 90,
	CorneringGrip = 70, -- sideways studs/s², limits steering at speed so trucks do not roll
	SuspensionTravel = 0.6, -- studs up and down
	SpringSag = 0.45, -- studs the springs squash under the empty truck
	SpringDamping = 0.7, -- 1 stops bouncing completely
	ChassisMass = 400,
	WheelMass = 20,
	WheelFriction = 1.8,
	-- Middle axles roll freely with little grip. With full grip a truck with two rear axles
	-- cannot pull away while its steering is turned.
	MiddleWheelFriction = 0.05,
	ParkTorque = 1e6, -- locks the wheels of an empty seat, so loaded trucks stay put on hills
}

return VehicleConfig
