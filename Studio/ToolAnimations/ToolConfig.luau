--!strict
-- Where each tool sits when it is put away, and when in the equip / unequip clip
-- the hand takes it or lets go. No prices or stats in here.
-- Holster is the grip frame relative to UpperTorso (Back) or LowerTorso (Waist, Belt).
-- Tilt turns the grip frame to follow a slanted handle (degrees).

local function frame(pos: Vector3, up: Vector3, front: Vector3): CFrame
	local y = up.Unit
	local z = -(front - y * front:Dot(y)).Unit
	return CFrame.fromMatrix(pos, y:Cross(z), y, z)
end

export type ToolInfo = {
	Model: string,
	Kind: string, -- Axe | Saw | Chainsaw | Dynamite
	Slot: string, -- Back | Waist | Belt
	Holster: CFrame,
	GrabTime: number,
	StowTime: number,
	Tilt: number?,
}

local BACK = frame(Vector3.new(0.74, 0.95, 0.78), Vector3.new(-0.5, -0.87, 0), Vector3.new(-0.87, 0.5, 0))

local function axe(model: string, slow: number): ToolInfo
	return { Model = model, Kind = "Axe", Slot = "Back", Holster = BACK, GrabTime = 0.23 * slow, StowTime = 0.43 * slow }
end
-- Saws hang at the right hip with the blade pointing down and back, clear of the arm.
local function saw(model: string, tilt: number, drop: number, slow: number, out: number?): ToolInfo
	local y, z = -math.sin(math.rad(drop)), math.cos(math.rad(drop))
	local holster = frame(Vector3.new(out or 0.82, 0.15, 0.66), Vector3.new(0, -z, y), Vector3.new(0, y, z)) * CFrame.Angles(math.rad(tilt), 0, 0)
	return { Model = model, Kind = "Saw", Slot = "Waist", Holster = holster, GrabTime = 0.2 * slow, StowTime = 0.4 * slow, Tilt = tilt }
end

local Config: { [string]: ToolInfo } = {
	["Twig Axe"] = axe("TwigAxe", 1),
	["Ironwood Axe"] = axe("IronwoodAxe", 1.05),
	["Heavy Axe"] = axe("HeavyAxe", 1.4),
	["Frostbite Axe"] = axe("FrostbiteAxe", 0.95),
	["Arctic Axe"] = axe("ArcticAxe", 1),
	["Ridgeline Axe"] = axe("RidgelineAxe", 1.05),
	["Scrap Saw"] = saw("ScrapSaw", -45, 42, 1),
	["Ripsaw"] = saw("Ripsaw", 0, 35, 1),
	["Emberjaw Saw"] = saw("EmberjawSaw", 0, 35, 1),
	["Grovekeeper Saw"] = saw("GrovekeeperSaw", 0, 35, 1),
	["Stormtooth Saw"] = saw("StormtoothSaw", 0, 32, 0.9),
	["Old Growth Crosscut"] = saw("OldGrowthCrosscut", 0, 24, 1.25),
	["Kerf Runner"] = saw("KerfRunner", -45, 60, 1.1, 0.7),
	["Limb Shuttle"] = saw("LimbShuttle", -10, 42, 1.05, 0.75),
	["High Reach Saw"] = saw("HighReachSaw", -60, 20, 1.25, 0.75),
	["Riverbend Band Saw"] = saw("RiverbendBandSaw", -45, 55, 1.15, 0.7),
	["Timber Chainsaw"] = {
		Model = "TimberChainsaw", Kind = "Chainsaw", Slot = "Back", GrabTime = 0.3, StowTime = 0.56, Tilt = -25,
		Holster = frame(Vector3.new(0.6, 1.05, 1.05), Vector3.new(0.87, -0.5, 0), Vector3.new(-0.5, -0.87, 0)) * CFrame.Angles(math.rad(-25), 0, 0),
	},
	["Dynamite"] = {
		Model = "Dynamite", Kind = "Dynamite", Slot = "Belt", GrabTime = 0.18, StowTime = 0.32,
		Holster = frame(Vector3.new(0.6, 0.1, -0.74), Vector3.new(0.1, 1, 0), Vector3.new(-1, 0, -0.3)),
	},
}

return Config
