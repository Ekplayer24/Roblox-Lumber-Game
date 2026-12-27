-- Builds ReplicatedStorage.ToolModels: every tool with an invisible "Grip" part where the
-- right hand holds it. Uses the imported Blender model from ServerStorage.ImportedTools when
-- it is there; until then a block stand-in with the same measurements (attribute StandIn).
-- Numbers are Blender hundredths of a stud: x0,x1, y0,y1, z0,z1, colour.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local COLORS = {
	w = Color3.fromRGB(120, 82, 50), s = Color3.fromRGB(165, 170, 175), d = Color3.fromRGB(55, 57, 60), g = Color3.fromRGB(45, 110, 65),
	b = Color3.fromRGB(45, 70, 110), i = Color3.fromRGB(170, 215, 240), r = Color3.fromRGB(150, 45, 40), o = Color3.fromRGB(255, 140, 50),
}
local DATA = {
	IronwoodAxe = { grip = { 0, 1.22 }, parts = { Handle = "-17,17,-15,35,0,60,w;-18,18,-22,27,60,196,w;-14,14,-10,31,196,383,w", Head = "-20,20,-25,45,275,374,s;-5,5,45,105,225,374,s" } },
	HeavyAxe = { grip = { 0.05, 1.35 }, parts = { Handle = "-17,17,-25,25,0,65,d;-16,16,-14,32,65,448,w", Head = "-32,32,-52,45,330,440,d;-10,10,45,104,317,450,s" } },
	FrostbiteAxe = { grip = { 0.02, 1.27 }, parts = { Handle = "-16,16,-38,13,0,55,b;-17,17,-20,28,55,200,b;-14,14,-17,23,200,397,w", Head = "-22,22,-35,60,303,404,d", Ice = "-12,12,60,119,225,417,i" } },
	ArcticAxe = { grip = { -0.11, 1.05 }, parts = { Handle = "-17,17,-28,20,0,50,b;-18,18,-33,13,50,160,d;-13,13,-24,10,160,413,w", Head = "-20,20,-40,30,335,400,b;-7,7,-101,-40,292,443,i;-7,7,30,87,292,443,i" } },
	RidgelineAxe = { grip = { -0.06, 1.07 }, parts = { Handle = "-16,16,-26,18,0,210,d;-13,13,-14,22,210,435,d", Head = "-18,18,-40,40,340,430,s;-6,6,40,104,314,445,s;-46,46,-101,-40,320,400,s" } },
	ScrapSaw = { grip = { -1.41, 0.35 }, parts = { Handle = "-16,16,-181,-131,0,60,w;-16,16,-131,-81,20,85,w;-16,16,-81,-31,51,95,w", Blade = "-3,3,-60,60,30,100,s;-3,3,60,165,30,86,s" } },
	Ripsaw = { grip = { -1.80, 0.60 }, parts = { Handle = "-15,15,-205,-165,5,118,w;-13,13,-165,-90,85,110,w;-13,13,-165,-90,8,35,w;-17,17,50,94,78,114,w", Blade = "-4,4,-90,30,0,84,s;-4,4,30,212,0,62,s" } },
	EmberjawSaw = { grip = { -1.87, 0.64 }, parts = { Handle = "-17,17,-223,-165,5,115,w;-14,14,-165,-88,90,120,w;-14,14,-165,-88,19,45,w", Blade = "-8,8,-98,38,30,115,d;-7,7,38,219,14,108,d", Glow = "-9,9,-60,199,10,40,o" } },
	GrovekeeperSaw = { grip = { -1.87, 0.90 }, parts = { Frame = "-18,18,-208,-165,36,170,w;-18,18,-165,-59,140,191,w;-15,15,-59,60,145,195,w;-12,12,60,140,100,165,w;-11,11,140,190,30,105,w", Blade = "-3,3,-191,199,0,40,s" } },
	StormtoothSaw = { grip = { -1.93, 0.74 }, parts = { Handle = "-16,16,-230,-165,0,152,w;-14,14,-165,-105,82,134,w", Blade = "-6,6,-107,26,70,149,b;-6,6,26,115,45,135,b;-5,5,115,248,12,90,b" } },
	OldGrowthCrosscut = { grip = { -2.50, 1.46 }, parts = { Blade = "-4,4,-248,-62,10,98,s;-4,4,-62,62,0,93,s;-4,4,62,248,10,98,s", Handle = "-17,17,-267,-233,42,202,w;-17,17,233,267,42,202,w" } },
	KerfRunner = { grip = { -0.45, 1.52 }, pivots = { Blade = { 0.22, 0.45, 0.65 } }, parts = { Body = "-20,19,-130,-85,27,154,g;-15,15,-85,5,140,175,d;-30,9,5,108,50,130,g", Trim = "-42,45,-75,131,30,36,s;-14,14,95,125,95,147,d", Blade = "19,25,-20,110,8,122,s;17,27,0,90,50,80,d" } },
	LimbShuttle = { grip = { -1.65, 0.72 }, pivots = { Blade = { 0, 0.12, 0.81 } }, parts = { Body = "-20,20,-180,-150,20,115,d;-28,28,-150,-97,85,118,g;-28,28,-97,-13,45,121,g", Trim = "-32,32,-177,-82,0,28,d;-30,30,-13,20,50,125,d", Blade = "-3,3,12,180,67,97,s" } },
	HighReachSaw = { grip = { -2.27, 0.66 }, pivots = { Chain = { -0.3, 1.47, 0.46 } }, parts = { Body = "-22,22,-320,-255,17,88,g;-12,12,-255,-185,50,80,g;-41,32,83,207,25,86,g", Trim = "-14,14,-185,90,52,80,d", Bar = "-33,-28,147,310,20,55,s", Chain = "-35,-25,180,322,8,52,d" } },
	RiverbendBandSaw = { grip = { -0.74, 1.33 }, pivots = { Blade = { 0, 0, 0.1 }, WheelRear = { 0, -0.61, 0.525 }, WheelFront = { 0, 1.12, 0.525 } }, parts = { Body = "-25,25,-158,-115,17,130,g;-15,15,-115,-20,122,147,d;-20,30,-68,68,75,110,g;-26,25,68,159,20,102,g", Trim = "-15,15,40,120,112,135,d", Blade = "-8,0,-99,150,3,15,s", WheelRear = "-12,7,-95,-27,18,87,d", WheelFront = "-12,7,78,146,18,87,d" } },
	TimberChainsaw = { grip = { -1.58, 0.78 }, pivots = { Chain = { 0.28, 0, 0.42 } }, parts = { Body = "-12,12,-219,-190,20,89,d;-12,12,-190,-125,65,93,d;-12,12,-190,-125,0,20,d;-40,42,-125,16,5,100,g", Trim = "-48,48,-50,-34,128,144,d;-48,-38,-50,-34,10,130,d;38,48,-50,-34,10,130,d", Bar = "25,32,16,205,26,58,s", Chain = "23,34,10,219,16,26,d;23,34,10,219,58,68,d" } },
	Dynamite = { grip = { 0, 0.88 }, parts = { Stick = "-24,24,-24,24,0,176,r", Fuse = "-5,5,-5,8,176,212,w", Glow = "-5,5,3,13,205,215,o" } },
}

local function tidy(p)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
end
local function join(class, a, b, name, c0, c1)
	local w = Instance.new(class)
	w.Name = name or class
	w.Part0, w.Part1 = a, b
	w.C0 = c0 or a.CFrame:ToObjectSpace(b.CFrame)
	if c1 then w.C1 = c1 end
	w.Parent = b
end

return function(Config)
	local folder = RS:FindFirstChild("ToolModels") or Instance.new("Folder")
	folder.Name = "ToolModels"
	folder.Parent = RS
	local imported = SS:FindFirstChild("ImportedTools")
	local report = {}
	for _, cfg in Config do
		local data = DATA[cfg.Model]
		if not data then continue end -- the Twig Axe is made from the Test Axe and stays as it is
		local old = folder:FindFirstChild(cfg.Model)
		if old then old:Destroy() end
		local model = Instance.new("Model")
		model.Name = cfg.Model
		local grip = Instance.new("Part")
		grip.Name = "Grip"
		grip.Size = Vector3.one * 0.2
		grip.Transparency = 1
		tidy(grip)
		grip.Parent = model
		model.PrimaryPart = grip
		-- Blender (x, y, z) -> tool space (x, z, -y) -> relative to the tilted grip
		local toGrip = (CFrame.new(0, data.grip[2], -data.grip[1]) * CFrame.Angles(math.rad(cfg.Tilt or 0), 0, 0)):Inverse()
		local source = imported and imported:FindFirstChild(cfg.Model)
		local groups = {}
		if source then
			for _, d in source:GetDescendants() do
				if d:IsA("MeshPart") then
					local c = d:Clone()
					c.Name = d.Name:match("_(%a+)$") or d.Name
					c.CFrame = toGrip * d.CFrame
					groups[c.Name] = { c }
				end
			end
		else
			model:SetAttribute("StandIn", true)
			for name, text in data.parts do
				groups[name] = {}
				for box in text:gmatch("[^;]+") do
					local n = box:split(",")
					local v = {}
					for i = 1, 6 do v[i] = tonumber(n[i]) / 100 end
					local p = Instance.new("Part")
					p.Name = name
					p.Size = Vector3.new(v[2] - v[1], v[6] - v[5], v[4] - v[3])
					p.CFrame = toGrip * CFrame.new((v[1] + v[2]) / 2, (v[5] + v[6]) / 2, -(v[3] + v[4]) / 2)
					p.Color = COLORS[n[7]]
					p.Material = Enum.Material.SmoothPlastic
					table.insert(groups[name], p)
				end
			end
		end
		for name, list in groups do
			local pivot = data.pivots and data.pivots[name]
			for i, p in list do
				tidy(p)
				if name == "Glow" then p.Material = Enum.Material.Neon end
				p.Parent = model
				if i > 1 and pivot then
					p.Name = name .. "Extra"
					join("Weld", list[1], p)
				elseif pivot then
					-- moving part: animated by the Cut clip around its own axle
					local axle = toGrip * CFrame.new(pivot[1], pivot[3], -pivot[2])
					join("Motor6D", grip, p, name, axle, p.CFrame:ToObjectSpace(axle))
				else
					join("Weld", grip, p)
				end
			end
		end
		model.Parent = folder
		table.insert(report, cfg.Model .. (source and " mesh" or " stand-in"))
	end
	table.sort(report)
	return table.concat(report, ", ")
end
