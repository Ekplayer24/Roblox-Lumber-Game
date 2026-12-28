--!strict
-- ReplicatedStorage.TimberVehicles.VehicleStats
-- Pure maths on VehicleConfig. Used by the server, the driver and the upgrade screen,
-- so all three always show the same numbers.

local VehicleConfig = require(script.Parent.VehicleConfig)

local VehicleStats = {}

export type Stats = { TopSpeed: number, Acceleration: number, MaxLoad: number }
export type Kind = "Engine" | "Suspension"

function VehicleStats.maxLevel(kind: Kind): number
	return if kind == "Engine" then #VehicleConfig.Upgrades.Engine else #VehicleConfig.Upgrades.Suspension
end

function VehicleStats.compute(vehicleId: string, engineLevel: number, suspensionLevel: number): Stats
	local info = VehicleConfig.Vehicles[vehicleId]
	assert(info, `Unknown vehicle {vehicleId}`)
	local engine = VehicleConfig.Upgrades.Engine[engineLevel]
	local suspension = VehicleConfig.Upgrades.Suspension[suspensionLevel]
	return {
		TopSpeed = info.TopSpeed * (if engine then engine.TopSpeed else 1),
		Acceleration = info.Acceleration * (if engine then engine.Acceleration else 1),
		MaxLoad = math.round(info.MaxLoad * (if suspension then suspension.MaxLoad else 1)),
	}
end

-- Price of the level after `currentLevel`, or nil when already maxed.
function VehicleStats.nextPrice(vehicleId: string, kind: Kind, currentLevel: number): number?
	local info = VehicleConfig.Vehicles[vehicleId]
	if not info then
		return nil
	end
	local price: number?
	if kind == "Engine" then
		local level = VehicleConfig.Upgrades.Engine[currentLevel + 1]
		price = level and level.Price
	else
		local level = VehicleConfig.Upgrades.Suspension[currentLevel + 1]
		price = level and level.Price
	end
	return if price then math.round(price * info.PriceScale) else nil
end

-- What the given load does to the vehicle.
function VehicleStats.loadEffect(load: number, maxLoad: number): VehicleConfig.LoadPoint
	local curve = VehicleConfig.LoadCurve
	local ratio = math.max(0, load) / math.max(1, maxLoad)
	local from, to = curve[#curve], curve[#curve]
	for i = 2, #curve do
		if ratio <= curve[i].Ratio then
			from, to = curve[i - 1], curve[i]
			break
		end
	end
	local span = to.Ratio - from.Ratio
	local t = if span > 0 then (ratio - from.Ratio) / span else 0
	local function mix(a: number, b: number): number
		return a + (b - a) * t
	end
	return {
		Ratio = ratio,
		Speed = mix(from.Speed, to.Speed),
		Acceleration = mix(from.Acceleration, to.Acceleration),
		SteerAngle = mix(from.SteerAngle, to.SteerAngle),
		SteerSpeed = mix(from.SteerSpeed, to.SteerSpeed),
		Stiffness = mix(from.Stiffness, to.Stiffness),
		Sag = mix(from.Sag, to.Sag),
	}
end

-- A paint is one of the quick picks in the config, or any colour written as "#RRGGBB".
function VehicleStats.paint(paintId: string): VehicleConfig.Paint?
	if paintId:match("^#%x%x%x%x%x%x$") then
		return { Id = paintId:upper(), Name = "Custom", Color = Color3.fromHex(paintId) }
	end
	for _, paint in VehicleConfig.Paints do
		if paint.Id == paintId then
			return paint
		end
	end
	return nil
end

-- Lists every place where upgrades would let a vehicle take over another one's role.
function VehicleStats.checkRoles(): { string }
	local problems = {}
	local maxEngine, maxSuspension = VehicleStats.maxLevel("Engine"), VehicleStats.maxLevel("Suspension")
	for fastId, fast in VehicleConfig.Vehicles do
		for strongId, strong in VehicleConfig.Vehicles do
			if fast.Category == strong.Category and fast.Role == "Speed" and strong.Role == "Capacity" then
				local fastStock = VehicleStats.compute(fastId, 0, 0)
				local fastMax = VehicleStats.compute(fastId, maxEngine, maxSuspension)
				local strongStock = VehicleStats.compute(strongId, 0, 0)
				local strongMax = VehicleStats.compute(strongId, maxEngine, maxSuspension)
				if strongMax.TopSpeed >= fastStock.TopSpeed then
					table.insert(problems, `{strongId} fully upgraded is as fast as a stock {fastId}`)
				end
				if strongMax.Acceleration >= fastStock.Acceleration then
					table.insert(problems, `{strongId} fully upgraded accelerates as hard as a stock {fastId}`)
				end
				if fastMax.MaxLoad >= strongStock.MaxLoad then
					table.insert(problems, `{fastId} fully upgraded carries as much as a stock {strongId}`)
				end
			end
		end
	end
	return problems
end

return VehicleStats
