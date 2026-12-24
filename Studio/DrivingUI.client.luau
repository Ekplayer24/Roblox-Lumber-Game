--[[ DrivingUI.client.luau — PROTOTYPE (Baxter), Dec 23, 2026.
     Claude will REMAKE all of this properly later. Do not polish.
     The driving UI, in the approved TimberWorks look (UITheme module).
     Speedometer + gear bottom-right, lights / horn / exit bottom-left,
     truck-bed log count + harness status bottom-center.
     Hidden until driving. Claude wires SetDriving to the seat events
     and the speed/gear/bed values to the vehicle system. ]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage:WaitForChild("UITheme"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local themed = {}
local function T()
	return UITheme.Get()
end
local function reg(inst, prop, key)
	table.insert(themed, { inst = inst, prop = prop, key = key })
	inst[prop] = T()[key]
	return inst
end
local function applyTheme()
	for _, e in ipairs(themed) do
		e.inst[e.prop] = T()[e.key]
	end
end

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(inst, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, inst)
	return inst
end

local gui = new("ScreenGui", {
	Name = "DrivingUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 6,
	Enabled = false,
}, playerGui)

-- Bottom-right: speedometer card
local speedCard = new("Frame", {
	BackgroundColor3 = T().Pill,
	Size = UDim2.new(0, 170, 0, 92),
	Position = UDim2.new(1, -186, 1, -108),
}, gui)
corner(speedCard, 18)
reg(speedCard, "BackgroundColor3", "Pill")
local speedLabel = new("TextLabel", {
	Text = "0",
	Font = Enum.Font.GothamBold,
	TextSize = 40,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 52),
	Position = UDim2.new(0, 0, 0, 4),
	TextXAlignment = Enum.TextXAlignment.Center,
}, speedCard)
reg(speedLabel, "TextColor3", "Text")
local mphLabel = new("TextLabel", {
	Text = "MPH",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 18),
	Position = UDim2.new(0, 0, 0, 52),
	TextXAlignment = Enum.TextXAlignment.Center,
}, speedCard)
reg(mphLabel, "TextColor3", "Muted")
local speedBg = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(1, -28, 0, 6),
	Position = UDim2.new(0, 14, 0, 76),
}, speedCard)
corner(speedBg, 3)
reg(speedBg, "BackgroundColor3", "Track")
local speedFill = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(0, 0, 1, 0),
}, speedBg)
corner(speedFill, 3)
reg(speedFill, "BackgroundColor3", "Accent")

-- Gear pill (above the speedometer)
local gearPill = new("TextLabel", {
	Text = "D",
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	BackgroundColor3 = T().Pill,
	Size = UDim2.new(0, 56, 0, 40),
	Position = UDim2.new(1, -186, 1, -158),
	TextXAlignment = Enum.TextXAlignment.Center,
}, gui)
corner(gearPill, 20)
reg(gearPill, "BackgroundColor3", "Pill")
reg(gearPill, "TextColor3", "Text")

-- Bottom-left: lights / horn / exit
local function roundBtn(text, x, red)
	local b = new("TextButton", {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(0, 96, 0, 44),
		Position = UDim2.new(0, x, 1, -60),
	}, gui)
	corner(b, 22)
	if red then
		reg(b, "BackgroundColor3", "RedDark")
	else
		reg(b, "BackgroundColor3", "Accent")
	end
	return b
end
local lightsBtn = roundBtn("💡  Lights", 16, false)
local hornBtn = roundBtn("📣  Horn", 124, false)
local exitBtn = roundBtn("🚪  Exit", 232, true)
lightsBtn.MouseButton1Click:Connect(function()
	-- Prototype: Claude wires to the vehicle lights.
end)
hornBtn.MouseButton1Click:Connect(function()
	-- Prototype: Claude wires to the vehicle horn.
end)
exitBtn.MouseButton1Click:Connect(function()
	gui.Enabled = false
end)

-- Bottom-center: truck-bed status (logs + harness)
local bedPill = new("TextLabel", {
	Text = "Logs: 0  •  Harness: OFF",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	BackgroundColor3 = T().Pill,
	Size = UDim2.new(0, 260, 0, 40),
	Position = UDim2.new(0.5, 0, 1, -60),
	AnchorPoint = Vector2.new(0.5, 0),
	TextXAlignment = Enum.TextXAlignment.Center,
}, gui)
corner(bedPill, 20)
reg(bedPill, "BackgroundColor3", "Pill")
reg(bedPill, "TextColor3", "Text")

UITheme.Changed:Connect(applyTheme)

-- Claude wires this to the seat events: fire true when the player sits,
-- false when they get out. Prototype: hidden by default.
local setDriving = ReplicatedStorage:FindFirstChild("SetDriving")
if not setDriving then
	setDriving = Instance.new("BindableEvent")
	setDriving.Name = "SetDriving"
	setDriving.Parent = ReplicatedStorage
end
setDriving.Event:Connect(function(driving)
	gui.Enabled = driving == true
end)

-- Claude wires these to the vehicle system (prototype stubs).
local speedEvent = ReplicatedStorage:FindFirstChild("VehicleSpeedEvent")
if not speedEvent then
	speedEvent = Instance.new("BindableEvent")
	speedEvent.Name = "VehicleSpeedEvent"
	speedEvent.Parent = ReplicatedStorage
end
speedEvent.Event:Connect(function(mph, gear, maxMph)
	maxMph = maxMph or 80
	speedLabel.Text = tostring(math.floor(mph))
	speedFill.Size = UDim2.new(math.clamp(mph / maxMph, 0, 1), 0, 1, 0)
	if gear then
		gearPill.Text = gear
	end
end)

local bedEvent = ReplicatedStorage:FindFirstChild("TruckBedEvent")
if not bedEvent then
	bedEvent = Instance.new("BindableEvent")
	bedEvent.Name = "TruckBedEvent"
	bedEvent.Parent = ReplicatedStorage
end
bedEvent.Event:Connect(function(logCount, harnessOn)
	bedPill.Text = "Logs: " .. tostring(logCount) .. "  •  Harness: " .. (harnessOn and "ON" or "OFF")
end)
