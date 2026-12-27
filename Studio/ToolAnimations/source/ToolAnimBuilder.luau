--!strict
-- Bakes key poses into R15 KeyframeSequences.
-- A key says where the tool is (root space: -Z forward, +X right, ground y = -3)
-- and how the body leans. The arms are solved so both hands really hold the tool,
-- and the legs are solved so the feet stay planted.
--
-- Tool frame: origin at the grip, +Y along the shaft / up, -Z towards the blade.

local Builder = {}

local FPS = 30
local GRIP = CFrame.new(0, -0.1578, 0) * CFrame.fromMatrix(Vector3.zero, Vector3.xAxis, Vector3.new(0, 0, -1), Vector3.new(0, 1, 0))
local WAIST = Vector3.new(0, -0.5997, 0)
local UPPER_ARM = Vector3.new(0.5005, -0.7739, 0)
local FOREARM = 0.8069
local WRIST = Vector3.new(0, 0.1316, 0)
local THIGH = 0.9206
local SHIN = 1.0099

export type Key = {
	t: number,
	tool: CFrame,
	waist: Vector3?, -- degrees
	head: Vector3?, -- degrees
	ease: string?, -- easing used to ARRIVE at this key
	left: CFrame?, -- left hand frame relative to the tool, nil = free arm
	leftFree: { Vector3 }?, -- shoulder, elbow degrees when the left arm is free
	lw: number?, -- 1 = left hand on the tool, 0 = free
	pole: Vector3?, -- right elbow direction
	leftPole: Vector3?,
	hip: Vector3?, -- lower torso offset (studs)
	hipRot: Vector3?, -- lower torso degrees
	feet: { Vector3 }?, -- left, right foot offsets from rest
}
export type Clip = {
	name: string,
	keys: { Key },
	loop: boolean?,
	priority: Enum.AnimationPriority?,
	markers: { [string]: number }?,
	stance: boolean?,
	jitter: { number }?, -- shake size (studs), shakes per second
	parts: { [string]: (number) -> CFrame }?, -- moving parts of the tool itself
	smooth: { number }?, -- average the holding arm, except at these times
}

local function rot(v: Vector3): CFrame
	return CFrame.fromEulerAnglesYXZ(math.rad(v.X), math.rad(v.Y), math.rad(v.Z))
end

function Builder.tool(pos: Vector3, up: Vector3, front: Vector3): CFrame
	local y = up.Unit
	local z = -(front - y * front:Dot(y)).Unit
	return CFrame.fromMatrix(pos, y:Cross(z), y, z)
end

local EASE: { [string]: (number) -> number } = {
	linear = function(a) return a end,
	inout = function(a) return a * a * (3 - 2 * a) end,
	["in"] = function(a) return a * a end,
	in3 = function(a) return a * a * a end,
	out = function(a) return 1 - (1 - a) * (1 - a) end,
	out3 = function(a) return 1 - (1 - a) ^ 3 end,
}

-- Rotation that turns direction a onto direction b.
local function align(a: Vector3, b: Vector3): CFrame
	local axis = a:Cross(b)
	if axis.Magnitude < 1e-5 then
		if a:Dot(b) > 0 then return CFrame.identity end
		axis = math.abs(a.X) < 0.9 and a:Cross(Vector3.xAxis) or a:Cross(Vector3.yAxis)
		return CFrame.fromAxisAngle(axis.Unit, math.pi)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(a.Unit:Dot(b.Unit), -1, 1)))
end

local function flat(v: Vector3, n: Vector3): Vector3
	return v - n * v:Dot(n)
end

local function solveArm(torso: CFrame, side: number, frame: CFrame, pole: Vector3, stats: any)
	local hand = frame * GRIP:Inverse()
	local wrist = hand * WRIST
	local shoulder = torso * Vector3.new(side * 0.9716, 0.5975, 0)
	local u = Vector3.new(side * UPPER_ARM.X, UPPER_ARM.Y, 0)
	local reach = wrist - shoulder
	local d = math.clamp(reach.Magnitude, 0.64, 1.655)
	if stats then
		local off = math.abs(reach.Magnitude - d)
		if side > 0 then stats.right = math.max(stats.right, off) else stats.left = math.max(stats.left, off) end
		if stats.push then stats.push += reach.Unit * (math.clamp(reach.Magnitude, 0.74, 1.63) - reach.Magnitude) end
	end
	local dir = reach.Unit
	local c = math.clamp((d * d - u:Dot(u) - FOREARM * FOREARM) / (2 * FOREARM * 0.7739), -1, 1)
	local bend = math.acos(c)
	local v = u + FOREARM * Vector3.new(0, -math.cos(bend), -math.sin(bend))
	local base = align(v.Unit, dir)
	local elbow = flat(base * u, dir)
	local want = flat(pole, dir)
	local upper = base
	if elbow.Magnitude > 1e-4 and want.Magnitude > 1e-4 then
		local a = math.atan2(dir:Dot(elbow:Cross(want)), elbow:Dot(want))
		upper = CFrame.fromAxisAngle(dir, a) * base
	end
	local lower = upper * CFrame.Angles(bend, 0, 0)
	local wristCF = lower:Inverse() * hand.Rotation
	if stats then
		local _, ang = wristCF:ToAxisAngle()
		stats.wrist = math.max(stats.wrist, math.deg(math.abs(ang)))
	end
	return torso.Rotation:Inverse() * upper, CFrame.Angles(bend, 0, 0), wristCF
end

local function solveLeg(hips: CFrame, side: number, foot: Vector3)
	local hip = hips * Vector3.new(side * 0.4979, -0.2002, 0)
	local ankle = Vector3.new(side * 0.4979, -2.9303, 0) + foot
	local reach = ankle - hip
	local d = math.clamp(reach.Magnitude, 0.5, THIGH + SHIN - 0.002)
	local bend = math.acos(math.clamp((d * d - THIGH * THIGH - SHIN * SHIN) / (2 * THIGH * SHIN), -1, 1))
	local v = Vector3.new(0, -THIGH, 0) + SHIN * Vector3.new(0, -math.cos(bend), math.sin(bend))
	local upper = align(v.Unit, reach.Unit)
	local lower = upper * CFrame.Angles(-bend, 0, 0)
	return hips.Rotation:Inverse() * upper, CFrame.Angles(-bend, 0, 0), lower:Inverse()
end

local function sample(keys: { Key }, t: number)
	local i = 1
	while i < #keys - 1 and t >= keys[i + 1].t do i += 1 end
	local a, b = keys[math.min(i, #keys)], keys[math.min(i + 1, #keys)]
	local span = b.t - a.t
	local al = span > 0 and math.clamp((t - a.t) / span, 0, 1) or 0
	al = EASE[b.ease or "inout"](al)
	local function v3(name: string, default: Vector3): Vector3
		local x: Vector3 = (a :: any)[name] or default
		local y: Vector3 = (b :: any)[name] or default
		return x:Lerp(y, al)
	end
	local p0 = keys[math.max(i - 1, 1)].tool.Position
	local p1, p2 = a.tool.Position, b.tool.Position
	local p3 = keys[math.min(i + 2, #keys)].tool.Position
	local m1, m2 = (p2 - p0) * 0.35, (p3 - p1) * 0.35
	local a2, a3 = al * al, al * al * al
	local pos = p1 * (2 * a3 - 3 * a2 + 1) + m1 * (a3 - 2 * a2 + al) + p2 * (3 * a2 - 2 * a3) + m2 * (a3 - a2)
	local freeA = a.leftFree or { Vector3.new(5, 0, -6), Vector3.new(15, 0, 0) }
	local freeB = b.leftFree or { Vector3.new(5, 0, -6), Vector3.new(15, 0, 0) }
	local la = a.left or b.left
	local lb = b.left or a.left
	local wa = a.lw or (a.left and 1 or 0)
	local wb = b.lw or (b.left and 1 or 0)
	local feetA = a.feet or { Vector3.zero, Vector3.zero }
	local feetB = b.feet or { Vector3.zero, Vector3.zero }
	return {
		tool = CFrame.new(pos) * a.tool.Rotation:Lerp(b.tool.Rotation, al),
		waist = v3("waist", Vector3.zero),
		head = v3("head", Vector3.zero),
		pole = v3("pole", Vector3.new(0.5, -1, 0.35)),
		leftPole = v3("leftPole", Vector3.new(-0.5, -1, 0.35)),
		hip = v3("hip", Vector3.zero),
		hipRot = v3("hipRot", Vector3.zero),
		feet = { feetA[1]:Lerp(feetB[1], al), feetA[2]:Lerp(feetB[2], al) },
		free = { freeA[1]:Lerp(freeB[1], al), freeA[2]:Lerp(freeB[2], al) },
		left = la and lb and (la :: CFrame):Lerp(lb :: CFrame, al) or nil,
		lw = wa + (wb - wa) * al,
	}
end

-- The left hand may spin round the handle to keep the wrist straight.
local function leftFrame(torso: CFrame, tool: CFrame, left: CFrame): CFrame
	local frame = tool * left
	local shoulder = torso * Vector3.new(-0.9716, 0.5975, 0)
	local front = flat(frame.Position - shoulder, frame.UpVector)
	if front.Magnitude > 0.05 then return Builder.tool(frame.Position, frame.UpVector, front) end
	return frame
end

local function short(torso: CFrame, side: number, frame: CFrame): Vector3
	local reach = frame * GRIP:Inverse() * WRIST - torso * Vector3.new(side * 0.9716, 0.5975, 0)
	return reach.Unit * (math.clamp(reach.Magnitude, 0.66, 1.64) - reach.Magnitude)
end

-- Slides the tool until the hands reach their handles, so they never slip off between keys.
local function reachable(torso: CFrame, tool: CFrame, left: CFrame?): CFrame
	for _ = 1, 40 do
		local push = short(torso, 1, tool)
		if left then push += short(torso, -1, leftFrame(torso, tool, left)) end
		if push.Magnitude < 0.002 then break end
		tool = CFrame.new(push * 0.5) * tool
	end
	return tool
end

-- Joint transforms (by part name) for one moment of a clip.
local function rawPose(clip: Clip, t: number, stats: any?): { [string]: CFrame }
	local s = sample(clip.keys, t)
	if clip.jitter then
		local size, w = clip.jitter[1], t * clip.jitter[2] * math.pi * 2
		s.tool = s.tool * CFrame.new(size * 0.5 * math.sin(w), size * math.cos(w), size * 0.6 * math.sin(w + 1)) * CFrame.Angles(size * 0.35 * math.sin(w), 0, 0)
	end
	local waist = rot(s.waist)
	local torso = CFrame.new(WAIST) * waist * CFrame.new(0, 0.849, 0)
	if not (stats and stats.push) then
		local one = reachable(torso, s.tool, nil)
		local both = s.left and s.lw > 0 and reachable(torso, s.tool, s.left) or one
		s.tool = one:Lerp(both, s.lw)
		if s.lw < 1 then s.tool = reachable(torso, s.tool, nil) end
	end
	local out: { [string]: CFrame } = {}
	out.UpperTorso = waist
	out.Head = rot(s.head)
	out.RightUpperArm, out.RightLowerArm, out.RightHand = solveArm(torso, 1, s.tool, s.pole, stats)
	local fu, fl, fh = rot(s.free[1]), rot(s.free[2]), CFrame.identity
	if s.left and s.lw > 0 then
		local frame = leftFrame(torso, s.tool, s.left)
		local u, l, h = solveArm(torso, -1, frame, s.leftPole, s.lw > 0.98 and stats or nil)
		fu, fl, fh = fu:Lerp(u, s.lw), fl:Lerp(l, s.lw), fh:Lerp(h, s.lw)
	end
	out.LeftUpperArm, out.LeftLowerArm, out.LeftHand = fu, fl, fh
	local hipT = CFrame.new(s.hip) * rot(s.hipRot)
	local hips = CFrame.new(0, -1, 0) * hipT * CFrame.new(0, 0.2002, 0)
	out.LowerTorso = hipT
	out.LeftUpperLeg, out.LeftLowerLeg, out.LeftFoot = solveLeg(hips, -1, s.feet[1])
	out.RightUpperLeg, out.RightLowerLeg, out.RightFoot = solveLeg(hips, 1, s.feet[2])
	if clip.parts then
		for name, move in clip.parts do out[name] = move(t) end
	end
	return out
end

-- Clips with smooth = { times } get the holding arm averaged over a few frames, so the shoulder and
-- wrist never whip round when the tool passes close to the body. The tool is fixed to that hand, so
-- the grip stays exact. The window closes at the listed times and at both ends of the clip.
function Builder.pose(clip: Clip, t: number, stats: any?): { [string]: CFrame }
	local out = rawPose(clip, t, stats)
	if not clip.smooth then return out end
	local h = math.min(0.09, t, clip.keys[#clip.keys].t - t)
	for _, at in clip.smooth do h = math.min(h, math.abs(t - at)) end
	if h <= 0.001 then return out end
	local sum: { [string]: CFrame } = {}
	for i = 1, 9 do
		local p = rawPose(clip, t + h * (i - 5) / 4)
		for _, n in { "RightUpperArm", "RightLowerArm", "RightHand" } do
			sum[n] = i == 1 and p[n] or sum[n]:Lerp(p[n], 1 / i)
		end
	end
	for n, cf in sum do out[n] = cf end
	return out
end

-- Nudges each key's tool position until both arms can reach their handles.
-- Keys marked fixed (hand meets the holster) are left alone.
function Builder.fit(clip: Clip)
	local keys = clip.keys
	for i, key in keys do
		if (key :: any).fixed then continue end
		local single = table.clone(key)
		single.t = 0
		single.lw = key.lw or (key.left and 1 or 0)
		for _ = 1, 60 do
			local stats = { right = 0, left = 0, wrist = 0, push = Vector3.zero }
			Builder.pose({ name = "", keys = { single } }, 0, stats)
			if stats.push.Magnitude < 0.002 then break end
			single.tool = CFrame.new(stats.push * 0.5) * single.tool
		end
		keys[i] = table.clone(key)
		keys[i].tool = single.tool
	end
end

local UPPER = { "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand" }
local LOWER = { "LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local PARENT = {
	LowerTorso = "HumanoidRootPart", UpperTorso = "LowerTorso", Head = "UpperTorso",
	RightUpperArm = "UpperTorso", RightLowerArm = "RightUpperArm", RightHand = "RightLowerArm",
	LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm",
	LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg",
	RightUpperLeg = "LowerTorso", RightLowerLeg = "RightUpperLeg", RightFoot = "RightLowerLeg",
	Grip = "RightHand", Blade = "Grip", Chain = "Grip", WheelRear = "Grip", WheelFront = "Grip",
} :: { [string]: string }

local function bakeSet(clip: Clip, name: string, parts: { string }, withMarkers: boolean): KeyframeSequence
	local seq = Instance.new("KeyframeSequence")
	seq.Name = name
	seq.Loop = clip.loop == true
	seq.Priority = clip.priority or Enum.AnimationPriority.Action
	local length = clip.keys[#clip.keys].t
	local frames = math.max(1, math.round(length * FPS))
	local byFrame: { [number]: Keyframe } = {}
	for f = 0, frames do
		local kf = Instance.new("Keyframe")
		kf.Time = length * f / frames
		local pose = Builder.pose(clip, kf.Time)
		local made: { [string]: Pose } = {}
		local function get(part: string): Pose
			if made[part] then return made[part] end
			local p = Instance.new("Pose")
			p.Name = part
			p.Weight = 0
			made[part] = p
			if PARENT[part] then get(PARENT[part]):AddSubPose(p) else kf:AddPose(p) end
			return p
		end
		for _, part in parts do
			local p = get(part)
			p.CFrame = pose[part]
			p.Weight = 1
			p.EasingStyle = Enum.PoseEasingStyle.Linear
		end
		seq:AddKeyframe(kf)
		byFrame[f] = kf
	end
	if withMarkers and clip.markers then
		for marker, at in clip.markers do
			local m = Instance.new("KeyframeMarker")
			m.Name = marker
			byFrame[math.clamp(math.round(at / length * frames), 0, frames)]:AddMarker(m)
		end
	end
	return seq
end

-- Upper body clip, plus a "_Stance" legs clip that only plays while standing still.
function Builder.bake(clip: Clip): { KeyframeSequence }
	local upper = table.clone(UPPER)
	if clip.parts then
		for name in clip.parts do table.insert(upper, name) end
	end
	local out = { bakeSet(clip, clip.name, upper, true) }
	if clip.stance then
		table.insert(out, bakeSet(clip, clip.name .. "_Stance", LOWER, false))
	end
	return out
end

function Builder.check(clip: Clip): string
	local stats = { right = 0, left = 0, wrist = 0 }
	local length = clip.keys[#clip.keys].t
	for i = 0, 40 do Builder.pose(clip, length * i / 40, stats) end
	return string.format("%s len=%.2f missR=%.2f missL=%.2f wrist=%d", clip.name, length, stats.right, stats.left, stats.wrist)
end

Builder.PARENT = PARENT
Builder.GRIP = GRIP
return Builder
