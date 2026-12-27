-- Edit-mode check: Sheet({ { "HeavyAxe", "Swing", { 0, 0.3 }, 145 }, ... }) shows one row per entry.
-- Returns the clips where a hand misses its handle by more than 0.1 studs.
local s = script.Parent
local RS = game:GetService("ReplicatedStorage")
local function fresh(m) local c = m:Clone() c.Parent = m.Parent local ok, r = pcall(require, c) c:Destroy() assert(ok, r) return r end
return function(rows)
	local B, P, C = fresh(s.ToolAnimBuilder), fresh(s.Preview), fresh(RS.ToolConfig)
	local clips = fresh(s.ToolClips)(B, C)
	local cfg, out, list = {}, {}, {}
	for _, c in C do cfg[c.Model] = c end
	for _, l in clips do
		for _, c in l do
			local r = B.check(c)
			local a, b = r:match("missR=(%S+) missL=(%S+)")
			if tonumber(a) > 0.1 or tonumber(b) > 0.1 then table.insert(out, r) end
		end
	end
	table.sort(out)
	for _, r in rows do
		for _, k in clips[r[1]] do
			if k.name == r[1] .. "_" .. r[2] then
				local times, len = r[3], k.keys[#k.keys].t
				if type(times) == "number" then local n = times times = {} for i = 0, n - 1 do times[i + 1] = len * i / (n - 1) end end
				local c = cfg[r[1]]
				table.insert(list, { clip = k, model = RS.ToolModels[r[1]], cfg = c, times = times, yaw = r[4] or 145, inHand = function(t)
					if r[2] == "Equip" then return t >= c.GrabTime - 1e-3 elseif r[2] == "Unequip" then return t < c.StowTime end
					return true
				end })
			end
		end
	end
	P.sheet(B, list)
	task.wait(1.2)
	return table.concat(out, "\n")
end
