-- Checks every clip: hands on their handles, tool above the floor, no joint snapping between frames.
-- Returns only the problems. Floor is y = -3.19 under the HumanoidRootPart.
local s = script.Parent
local RS = game:GetService("ReplicatedStorage")
local function fresh(m) local c = m:Clone() c.Parent = m.Parent local ok, r = pcall(require, c) c:Destroy() assert(ok, r) return r end
return function()
	local B, C = fresh(s.ToolAnimBuilder), fresh(RS.ToolConfig)
	local clips = fresh(s.ToolClips)(B, C)
	local out, j = {}, {}
	local d = game.Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	for _, x in d:GetDescendants() do
		if x:IsA("AnimationConstraint") then j[x.Attachment1.Parent.Name] = { x.Attachment0.Parent.Name, x.Attachment0.CFrame, x.Attachment1.CFrame } end
	end
	d:Destroy()
	for _, cf in C do
		local model = RS.ToolModels[cf.Model]
		local g = model.PrimaryPart
		for _, k in clips[cf.Model] do
			local r = B.check(k)
			local a, b = r:match("missR=(%S+) missL=(%S+)")
			if tonumber(a) > 0.1 or tonumber(b) > 0.1 then table.insert(out, "MISS " .. r) end
			local low, at, len, last = 9, 0, k.keys[#k.keys].t, nil
			local frames = math.round(len * 30)
			local turn, joint, when = 0, "", 0
			for i = 0, frames do
				local t = len * i / frames
				local p = B.pose(k, t)
				if last then
					for n in j do
						if p[n] then
							local _, ang = (last[n]:Inverse() * p[n]):ToAxisAngle()
							if math.abs(ang) > turn then turn, joint, when = math.abs(ang), n, t end
						end
					end
				end
				last = p
				local function get(n)
					if n == "HumanoidRootPart" then return CFrame.identity end
					local q, tr = j[n], p[n]
					if n == "LowerTorso" and not k.stance then tr = CFrame.identity end
					return get(q[1]) * q[2] * tr * q[3]:Inverse()
				end
				local held = true
				if k.name:find("_Equip") then held = t >= cf.GrabTime - 1e-3 elseif k.name:find("_Unequip") then held = t < cf.StowTime end
				local gr = held and get("RightHand") * B.GRIP or get(cf.Slot == "Back" and "UpperTorso" or "LowerTorso") * cf.Holster
				for _, part in model:GetDescendants() do
					if part:IsA("BasePart") then
						local w, z = gr * g.CFrame:ToObjectSpace(part.CFrame), part.Size / 2
						local y = w.Y - math.abs(w.RightVector.Y) * z.X - math.abs(w.UpVector.Y) * z.Y - math.abs(w.LookVector.Y) * z.Z
						if y < low then low, at = y, t end
					end
				end
			end
			if low < -3.24 then table.insert(out, string.format("FLOOR %s %.2f at %.2f", k.name, low + 3.19, at)) end
			if math.deg(turn) > 70 then table.insert(out, string.format("SNAP %s %s %d deg in one frame at %.2f", k.name, joint, math.deg(turn), when)) end
		end
	end
	table.sort(out)
	return #out > 0 and table.concat(out, "\n") or "all clips fine"
end
