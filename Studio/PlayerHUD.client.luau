--[[ PlayerHUD.client.luau — PROTOTYPE (Baxter), Dec 23, 2026.
     Claude will REMAKE all of this properly later. Do not polish.
     The normal player UI, in the approved TimberWorks look
     (UITheme module — same colors/corners as the Home Page UI).
     Cash + level/XP top-left, ship progress top-center,
     tool slots + tree health bar bottom-center, Menu button bottom-right.
     Wiring (chop health, XP, ship fill) is Claude's job — the bars exist
     and are hidden/shown by the functions at the bottom. ]]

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
	Name = "PlayerHUD",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 5,
}, playerGui)

local function pill(text, size, pos, anchor)
	local p = new("TextLabel", {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = size,
		BackgroundColor3 = T().Pill,
		Size = UDim2.new(0, 150, 0, 40),
		Position = pos,
		AnchorPoint = anchor or Vector2.new(0, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	}, gui)
	corner(p, 20)
	reg(p, "BackgroundColor3", "Pill")
	reg(p, "TextColor3", "Text")
	return p
end

-- Top-left: cash + level/XP
local cashPill = pill("🪙  $0", 16, UDim2.new(0, 16, 0, 16))
local levelPill = pill("Level 1", 14, UDim2.new(0, 16, 0, 64))
levelPill.Size = UDim2.new(0, 150, 0, 34)
local xpBg = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(0, 150, 0, 8),
	Position = UDim2.new(0, 16, 0, 102),
}, gui)
corner(xpBg, 4)
reg(xpBg, "BackgroundColor3", "Track")
local xpFill = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(0, 0, 1, 0),
}, xpBg)
corner(xpFill, 4)
reg(xpFill, "BackgroundColor3", "Accent")

-- Top-center: ship progress (fills as crates load; full ship = bonus)
local shipFrame = new("Frame", {
	BackgroundColor3 = T().Pill,
	Size = UDim2.new(0, 320, 0, 44),
	Position = UDim2.new(0.5, 0, 0, 16),
	AnchorPoint = Vector2.new(0.5, 0),
}, gui)
corner(shipFrame, 22)
reg(shipFrame, "BackgroundColor3", "Pill")
local shipLabel = new("TextLabel", {
	Text = "🚢  Ship  0%",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 22),
	Position = UDim2.new(0, 0, 0, 2),
	TextXAlignment = Enum.TextXAlignment.Center,
}, shipFrame)
reg(shipLabel, "TextColor3", "Text")
local shipBg = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(1, -32, 0, 8),
	Position = UDim2.new(0, 16, 0, 28),
}, shipFrame)
corner(shipBg, 4)
reg(shipBg, "BackgroundColor3", "Track")
local shipFill = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(0, 0, 1, 0),
}, shipBg)
corner(shipFill, 4)
reg(shipFill, "BackgroundColor3", "Accent")

-- Bottom-center: tool slots + tree health bar
local toolsFrame = new("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(0, 220, 0, 52),
	Position = UDim2.new(0.5, 0, 1, -70),
	AnchorPoint = Vector2.new(0.5, 0),
}, gui)
local function toolSlot(emoji, name, x)
	local slot = new("TextLabel", {
		Text = emoji .. "  " .. name,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		BackgroundColor3 = T().Pill,
		Size = UDim2.new(0, 104, 0, 44),
		Position = UDim2.new(0, x, 0, 4),
		TextXAlignment = Enum.TextXAlignment.Center,
	}, toolsFrame)
	corner(slot, 14)
	reg(slot, "BackgroundColor3", "Pill")
	reg(slot, "TextColor3", "Text")
	return slot
end
toolSlot("🪓", "Axe", 0)
toolSlot("🪚", "Saw", 116)

local treeHealth = new("Frame", {
	BackgroundColor3 = T().Pill,
	Size = UDim2.new(0, 220, 0, 44),
	Position = UDim2.new(0.5, 0, 1, -122),
	AnchorPoint = Vector2.new(0.5, 0),
	Visible = false,
}, gui)
corner(treeHealth, 14)
reg(treeHealth, "BackgroundColor3", "Pill")
local treeLabel = new("TextLabel", {
	Text = "Oak  0/0",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.new(0, 0, 0, 2),
	TextXAlignment = Enum.TextXAlignment.Center,
}, treeHealth)
reg(treeLabel, "TextColor3", "Text")
local treeBg = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(1, -24, 0, 8),
	Position = UDim2.new(0, 12, 0, 28),
}, treeHealth)
corner(treeBg, 4)
reg(treeBg, "BackgroundColor3", "Track")
local treeFill = new("Frame", {
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 1, 0),
}, treeBg)
corner(treeFill, 4)
reg(treeFill, "BackgroundColor3", "Accent")

-- Bottom-right: Menu button (opens the Home Page UI)
local menuBtn = new("TextButton", {
	Text = "🏠  Menu",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Size = UDim2.new(0, 110, 0, 44),
	Position = UDim2.new(1, -126, 1, -60),
}, gui)
corner(menuBtn, 22)
reg(menuBtn, "BackgroundColor3", "Accent")
menuBtn.MouseButton1Click:Connect(function()
	local ev = ReplicatedStorage:FindFirstChild("ToggleHomeUI")
	if ev then
		ev:Fire()
	end
end)

-- Live values (cash + level from leaderstats; rest wired by Claude later)
local function refreshStats()
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		return
	end
	local cash = stats:FindFirstChild("Cash")
	if cash then
		cashPill.Text = "🪙  $" .. tostring(cash.Value)
	end
end
player.ChildAdded:Connect(refreshStats)
refreshStats()

UITheme.Changed:Connect(function()
	applyTheme()
	refreshStats()
end)

-- Helpers for Claude's systems (prototype stubs — visible, not wired yet).
-- TreeChop calls these through a BindableEvent when chopping starts/ends.
local healthEvent = ReplicatedStorage:FindFirstChild("TreeHealthEvent")
if not healthEvent then
	healthEvent = Instance.new("BindableEvent")
	healthEvent.Name = "TreeHealthEvent"
	healthEvent.Parent = ReplicatedStorage
end
healthEvent.Event:Connect(function(name, hp, max)
	if max <= 0 then
		treeHealth.Visible = false
		return
	end
	treeHealth.Visible = true
	treeLabel.Text = name .. "  " .. tostring(hp) .. "/" .. tostring(max)
	treeFill.Size = UDim2.new(math.clamp(hp / max, 0, 1), 0, 1, 0)
end)

local shipEvent = ReplicatedStorage:FindFirstChild("ShipFillEvent")
if not shipEvent then
	shipEvent = Instance.new("BindableEvent")
	shipEvent.Name = "ShipFillEvent"
	shipEvent.Parent = ReplicatedStorage
end
shipEvent.Event:Connect(function(frac)
	frac = math.clamp(frac, 0, 1)
	shipFill.Size = UDim2.new(frac, 0, 1, 0)
	shipLabel.Text = "🚢  Ship  " .. tostring(math.floor(frac * 100)) .. "%"
end)
