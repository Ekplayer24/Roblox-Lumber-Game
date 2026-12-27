-- Writes posed part positions as text, so clips can be drawn in Blender with the real tool meshes.
-- Dump({ { "HeavyAxe", "Swing", 7 }, ... })
local s = script.Parent
local RS = game:GetService("ReplicatedStorage")
local function fresh(m) local c = m:Clone() c.Parent = m.Parent local ok, r = pcall(require, c) c:Destroy() assert(ok, r) return r end
local ORDER = { "LowerTorso", "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
return function(rows)
	local B, C = fresh(s.ToolAnimBuilder), fresh(RS.ToolConfig)
	local clips = fresh(s.ToolClips)(B, C)
	local cfg, out, joints = {}, {}, {}
	for _, c in C do cfg[c.Model] = c end
	local base = game.Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	for _, d in base:GetDescendants() do
		if d:IsA("AnimationConstraint") then joints[d.Attachment1.Parent.Name] = { d.Attachment0.Parent.Name, d.Attachment0.CFrame, d.Attachment1.CFrame } end
	end
	local function text(cf)
		local axis, a = cf:ToAxisAngle()
		local r = axis * a
		return string.format("%.3f,%.3f,%.3f,%.3f,%.3f,%.3f", cf.X, cf.Y, cf.Z, r.X, r.Y, r.Z)
	end
	local sizes = {}
	for _, n in ORDER do local z = base[n].Size table.insert(sizes, string.format("%.2f,%.2f,%.2f", z.X, z.Y, z.Z)) end
	table.insert(out, "SIZES " .. table.concat(sizes, " "))
	for _, row in rows do
		for _, k in clips[row[1]] do
			if k.name ~= row[1] .. "_" .. row[2] then continue end
			local c, len = cfg[row[1]], k.keys[#k.keys].t
			local times = row[3]
			if type(times) == "number" then local n = times times = {} for i = 0, n - 1 do times[i + 1] = n > 1 and len * i / (n - 1) or 0 end end
			for _, t in times do
				local pose = B.pose(k, t)
				local cf, parts = { HumanoidRootPart = CFrame.identity }, {}
				for _, n in ORDER do
					local j, tr = joints[n], pose[n]
					if not k.stance and (n:find("Leg") or n:find("Foot") or n == "LowerTorso") then tr = CFrame.identity end
					cf[n] = cf[j[1]] * j[2] * tr * j[3]:Inverse()
					table.insert(parts, text(cf[n]))
				end
				local held = true
				if row[2] == "Equip" then held = t >= c.GrabTime - 1e-3 elseif row[2] == "Unequip" then held = t < c.StowTime end
				local grip = held and cf.RightHand * B.GRIP or cf[c.Slot == "Back" and "UpperTorso" or "LowerTorso"] * c.Holster
				table.insert(out, string.format("POSE %s %s %.2f %s %d %s", row[1], row[2], t, text(grip), c.Tilt or 0, table.concat(parts, " ")))
			end
		end
	end
	base:Destroy()
	local r = table.concat(out, "\n")
	return r .. string.rep("\n-", math.max(0, (62000 - #r) // 2))
end
