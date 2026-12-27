-- Edit-mode contact sheet: poses one rig per sampled time so a clip can be checked in one picture.
local Preview = {}
local ORIGIN = Vector3.new(0, 503, 2000)

function Preview.clear()
	local old = workspace:FindFirstChild("AnimPreview")
	if old then old:Destroy() end
end

local function holsterPart(cfg) return cfg.Slot == "Back" and "UpperTorso" or "LowerTorso" end

-- opts: {clip, model, cfg, times, inHand = function(t) -> bool, yaw}
function Preview.sheet(Builder, rows)
	Preview.clear()
	local root = Instance.new("Model")
	root.Name = "AnimPreview"
	local base = game.Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	local joints = {}
	for _, d in base:GetDescendants() do
		if d:IsA("AnimationConstraint") then
			joints[d.Attachment1.Parent.Name] = { d.Attachment0.Parent.Name, d.Attachment0.CFrame, d.Attachment1.CFrame }
		end
	end
	local order = { "LowerTorso", "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
	local colors = { Right = Color3.fromRGB(214, 160, 120), Left = Color3.fromRGB(150, 175, 210), Upper = Color3.fromRGB(60, 95, 70), Lower = Color3.fromRGB(60, 60, 75) }
	for r, row in rows do
		for i, t in row.times do
			local rig = base:Clone()
			local pose = Builder.pose(row.clip, t)
			local at = CFrame.new(ORIGIN + Vector3.new((i - 1) * (row.gap or 5), (1 - r) * 8, 0)) * CFrame.Angles(0, math.rad(row.yaw or 150), 0)
			local cf = { HumanoidRootPart = at }
			rig.HumanoidRootPart.CFrame = at
			rig.HumanoidRootPart.Anchored = true
			for _, name in order do
				local j = joints[name]
				local tr = pose[name]
				if not row.clip.stance and (name:find("Leg") or name:find("Foot") or name == "LowerTorso") then tr = CFrame.identity end
				cf[name] = cf[j[1]] * j[2] * tr * j[3]:Inverse()
				local p = rig[name]
				p.Anchored = true
				p.CFrame = cf[name]
				if name ~= "Head" then p.Color = colors[name:match("^Right") or name:match("^Left") or name:match("^Upper") or "Lower"] end
			end
			rig.Humanoid:Destroy()
			if row.model then
				local tool = row.model:Clone()
				local inHand = not row.inHand or row.inHand(t)
				for _, d in tool:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
				tool:PivotTo(inHand and cf.RightHand * Builder.GRIP or cf[holsterPart(row.cfg)] * row.cfg.Holster)
				tool.Parent = rig
			end
			local floor = Instance.new("Part")
			floor.Anchored = true
			floor.Size = Vector3.new(3.6, 0.1, 3.6)
			floor.CFrame = CFrame.new(at.Position - Vector3.new(0, 3.07, 0))
			floor.Color = Color3.fromRGB(110, 110, 110)
			floor.Parent = rig
			rig.Parent = root
		end
	end
	base:Destroy()
	root.Parent = workspace
end
return Preview
