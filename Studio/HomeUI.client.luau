--[[ HomeUI.client.luau — PROTOTYPE (Baxter), rewritten Dec 23, 2026.
     Claude will REMAKE all of this properly later. Do not polish.
     Matches ekplayer's approved screenshots EXACTLY:
     Assets/reference/ui/home-ui-approved-light.png
     + home-ui-approved-dark.png (Dec 23, 2026).
     Light + Dark themes via the UITheme module (Settings toggles it).
     Close button is RED and works (hides the panel; Home button reopens).
     Sidebar: Home / Contracts / Skills / Badges / Settings / Close (red).
     Default tab: Skills (matches the screenshots). ]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage:WaitForChild("UITheme"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Theme registry: {inst, prop, themeKey} — recolored on theme change.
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

local function pad(inst, px)
	new("UIPadding", {
		PaddingTop = UDim.new(0, px),
		PaddingBottom = UDim.new(0, px),
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
	}, inst)
	return inst
end

local function label(text, size, colorKey, parent, bold)
	return new("TextLabel", {
		Text = text,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextSize = size,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, size + 8),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, parent)
end

-- Root
local gui = new("ScreenGui", {
	Name = "HomePageUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
}, playerGui)

-- Reopen button (bottom-right, shown when the menu is closed)
local openBtn = new("TextButton", {
	Name = "OpenMenuButton",
	Text = "🏠  Home",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	BackgroundColor3 = T().Accent,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Size = UDim2.new(0, 110, 0, 44),
	Position = UDim2.new(1, -130, 1, -64),
	Visible = false,
}, gui)
corner(openBtn, 22)
reg(openBtn, "BackgroundColor3", "Accent")

-- Main window (900x560, centered, rounded 24)
local main = new("Frame", {
	Name = "Main",
	BorderSizePixel = 0,
	Size = UDim2.new(0, 900, 0, 560),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
}, gui)
corner(main, 24)
reg(main, "BackgroundColor3", "Window")

-- Header (76px): house icon + Home / Welcome back! ; Redeem Code + $0 pills
local header = new("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 76),
}, main)
local homeIcon = label("🏠", 30, "Text", header, true)
homeIcon.Size = UDim2.new(0, 44, 0, 44)
homeIcon.Position = UDim2.new(0, 24, 0, 16)
homeIcon.TextXAlignment = Enum.TextXAlignment.Center
reg(homeIcon, "TextColor3", "Text")
local titleLabel = label("Home", 28, "Text", header, true)
titleLabel.Position = UDim2.new(0, 76, 0, 10)
reg(titleLabel, "TextColor3", "Text")
local subLabel = label("Welcome back!", 14, "Muted", header, false)
subLabel.Position = UDim2.new(0, 76, 0, 40)
reg(subLabel, "TextColor3", "Muted")

local redeemBtn = new("TextButton", {
	Text = "🎁  Redeem Code",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	Size = UDim2.new(0, 150, 0, 40),
	Position = UDim2.new(1, -290, 0, 18),
}, header)
corner(redeemBtn, 20)
reg(redeemBtn, "BackgroundColor3", "Pill")
reg(redeemBtn, "TextColor3", "Text")
redeemBtn.MouseButton1Click:Connect(function()
	-- Prototype: no codes yet.
end)

local cashLabel = new("TextLabel", {
	Name = "CashPill",
	Text = "$0",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	BackgroundColor3 = T().Pill,
	Size = UDim2.new(0, 90, 0, 40),
	Position = UDim2.new(1, -120, 0, 18),
	TextXAlignment = Enum.TextXAlignment.Center,
}, header)
corner(cashLabel, 20)
reg(cashLabel, "BackgroundColor3", "Pill")
reg(cashLabel, "TextColor3", "Text")

local function refreshCash()
	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Cash")
	cashLabel.Text = "$" .. tostring(cash and cash.Value or 0)
end
player.ChildAdded:Connect(refreshCash)
refreshCash()

-- Sidebar (210px wide, below header)
local sidebar = new("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(0, 210, 1, -76),
	Position = UDim2.new(0, 0, 0, 76),
}, main)
new("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)
pad(sidebar, 12)

-- Content area (right of sidebar)
local content = new("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -210, 1, -76),
	Position = UDim2.new(0, 210, 0, 76),
}, main)

local tabs = {}
local tabButtons = {}
local currentTab = "Skills"

local function makeTab(name)
	local frame = new("ScrollingFrame", {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		Visible = false,
	})
	new("UIListLayout", {
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame)
	pad(frame, 16)
	frame.Parent = content
	tabs[name] = frame
	return frame
end

local function showTab(name)
	currentTab = name
	for tabName, frame in pairs(tabs) do
		frame.Visible = (tabName == name)
	end
	for tabName, btn in pairs(tabButtons) do
		local selected = (tabName == name)
		btn.BackgroundColor3 = selected and T().SelectedNav or Color3.fromRGB(0, 0, 0)
		btn.BackgroundTransparency = selected and 0 or 1
		local iconLabel = btn:FindFirstChild("Icon")
		local textLabel = btn:FindFirstChild("Label")
		if iconLabel then
			iconLabel.TextColor3 = selected and T().AccentText or T().Muted
		end
		if textLabel then
			textLabel.TextColor3 = selected and T().AccentText or T().Text
		end
	end
end

local NAV = {
	{ "Home", "🏠" },
	{ "Contracts", "📋" },
	{ "Skills", "📊" },
	{ "Badges", "🏅" },
	{ "Settings", "⚙️" },
}
for _, item in ipairs(NAV) do
	local tabName, icon = item[1], item[2]
	local b = new("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 46),
	}, sidebar)
	corner(b, 12)
	local iconLabel = new("TextLabel", {
		Name = "Icon",
		Text = icon,
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = T().Muted,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 34, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	}, b)
	local textLabel = new("TextLabel", {
		Name = "Label",
		Text = tabName,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = T().Text,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.new(0, 48, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, b)
	b.MouseButton1Click:Connect(function()
		showTab(tabName)
	end)
	tabButtons[tabName] = b
end

-- Close button (RED, bottom of sidebar) — hides the panel; Home button reopens.
local closeBtn = new("TextButton", {
	Text = "",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 46),
}, sidebar)
corner(closeBtn, 12)
local closeIcon = new("TextLabel", {
	Text = "✕",
	Font = Enum.Font.GothamBold,
	TextSize = 20,
	TextColor3 = T().Red,
	BackgroundTransparency = 1,
	Size = UDim2.new(0, 34, 1, 0),
	Position = UDim2.new(0, 10, 0, 0),
	TextXAlignment = Enum.TextXAlignment.Center,
}, closeBtn)
reg(closeIcon, "TextColor3", "Red")
local closeText = new("TextLabel", {
	Text = "Close",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = T().Red,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -52, 1, 0),
	Position = UDim2.new(0, 48, 0, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
}, closeBtn)
reg(closeText, "TextColor3", "Red")
closeBtn.MouseButton1Click:Connect(function()
	main.Visible = false
	openBtn.Visible = true
end)
openBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	openBtn.Visible = false
end)

-- Reopen from the player HUD Menu button (PlayerHUD fires ToggleHomeUI).
local toggleEvent = ReplicatedStorage:FindFirstChild("ToggleHomeUI")
if not toggleEvent then
	toggleEvent = Instance.new("BindableEvent")
	toggleEvent.Name = "ToggleHomeUI"
	toggleEvent.Parent = ReplicatedStorage
end
toggleEvent.Event:Connect(function()
	main.Visible = not main.Visible
	openBtn.Visible = not main.Visible
end)

-- ===== Tab content builders =====
local function sectionTitle(text, parent)
	local l = label(text, 15, "Muted", parent, true)
	reg(l, "TextColor3", "Muted")
	return l
end

local function pageTitle(text, sub, parent)
	local t = label(text, 26, "Text", parent, true)
	reg(t, "TextColor3", "Text")
	local s = label(sub, 14, "Muted", parent, false)
	reg(s, "TextColor3", "Muted")
	return t, s
end

local function rowCard(parent, height)
	local row = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, height),
	}, parent)
	corner(row, 16)
	reg(row, "BackgroundColor3", "Card")
	return row
end

local function progressBar(parent, pos, width, fill)
	local bg = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(width, 0, 0, 8),
		Position = pos,
	}, parent)
	corner(bg, 4)
	reg(bg, "BackgroundColor3", "Track")
	local f = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(fill, 0, 1, 0),
	}, bg)
	corner(f, 4)
	reg(f, "BackgroundColor3", "Accent")
	return bg
end

local function pillButton(text, size, parent, onClick)
	local b = new("TextButton", {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = size,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(0, 90, 0, 32),
	}, parent)
	corner(b, 16)
	reg(b, "BackgroundColor3", "Accent")
	if onClick then
		b.MouseButton1Click:Connect(onClick)
	end
	return b
end

-- ===== Store =====
local store = makeTab("Store")
pageTitle("Store", "Boosts and gamepasses", store)
sectionTitle("XP BOOSTS", store)
for _, boost in ipairs({
	{ "30 Minute XP Boost", "25 R$" },
	{ "60 Minute XP Boost", "45 R$" },
	{ "180 Minute XP Boost", "110 R$" },
}) do
	local row = rowCard(store, 52)
	local l = label(boost[1], 16, "Text", row, true)
	l.Position = UDim2.new(0, 16, 0, 8)
	reg(l, "TextColor3", "Text")
	local buy = pillButton(boost[2], 14, row)
	buy.Size = UDim2.new(0, 90, 0, 32)
	buy.Position = UDim2.new(1, -102, 0, 10)
end
sectionTitle("GAMEPASSES", store)
for _, gp in ipairs({
	{ "Golden Axe", "A golden axe that chops faster", "499 R$" },
	{ "2x Cash", "Double cash from everything you sell", "299 R$" },
	{ "VIP Flatbed", "A VIP flatbed truck, yours forever", "799 R$" },
}) do
	local card = rowCard(store, 64)
	local l = label(gp[1], 16, "Text", card, true)
	l.Position = UDim2.new(0, 16, 0, 6)
	reg(l, "TextColor3", "Text")
	local d = label(gp[2], 12, "Muted", card, false)
	d.Position = UDim2.new(0, 16, 0, 32)
	reg(d, "TextColor3", "Muted")
	local buy = pillButton(gp[3], 14, card)
	buy.Size = UDim2.new(0, 90, 0, 32)
	buy.Position = UDim2.new(1, -102, 0, 16)
end

-- ===== Contracts =====
local contracts = makeTab("Contracts")
pageTitle("Contracts", "Daily and weekly jobs — money + XP", contracts)
sectionTitle("DAILY CONTRACTS", contracts)
local function contractCard(title, task, reward, progress, done)
	local card = rowCard(contracts, 96)
	local l = label(title, 15, "Text", card, true)
	l.Position = UDim2.new(0, 16, 0, 6)
	reg(l, "TextColor3", "Text")
	local t = label(task, 13, "Muted", card, false)
	t.Position = UDim2.new(0, 16, 0, 28)
	reg(t, "TextColor3", "Muted")
	progressBar(card, UDim2.new(0, 16, 0, 56), 0, progress).Size = UDim2.new(1, -140, 0, 8)
	local r = label(reward, 13, "Gold", card, true)
	r.Position = UDim2.new(0, 16, 0, 72)
	reg(r, "TextColor3", "Gold")
	local collect = pillButton("COLLECT!", 13, card)
	collect.Size = UDim2.new(0, 100, 0, 32)
	collect.Position = UDim2.new(1, -116, 0, 52)
	if not done then
		collect.TextColor3 = T().Muted
	end
end
contractCard("Easy — Morning Shift", "Chop down 5 trees", "$400 + 100 XP", 0, false)
contractCard("Medium — Full Load", "Deliver 3 crates to the cargo ship", "$1,200 + 250 XP", 0, false)
contractCard("Hard — Big Timber", "Chop down 1 Redwood tree", "$2,500 + 500 XP", 0, false)
local resetLabel = label("New contracts in 12:00:00  •  RESET CONTRACTS", 12, "Muted", contracts, false)
reg(resetLabel, "TextColor3", "Muted")

-- ===== Skills (the approved screenshot, exact) =====
local skills = makeTab("Skills")
pageTitle("Skills", "Level up by doing the work", skills)
for _, skill in ipairs({
	{ "✂️", "Cutting", 1, 0.25 },
	{ "🌱", "Sawing", 1, 0.10 },
	{ "⚒️", "Haulers", 1, 0.0 },
	{ "🐾", "Scouts", 1, 0.0 },
	{ "🚚", "Dispatchers", 1, 0.0 },
}) do
	local icon, name, level, progress = skill[1], skill[2], skill[3], skill[4]
	local row = rowCard(skills, 64)
	local iconBg = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(0, 44, 0, 44),
		Position = UDim2.new(0, 12, 0, 10),
	}, row)
	corner(iconBg, 12)
	reg(iconBg, "BackgroundColor3", "Panel")
	local iconLabel = new("TextLabel", {
		Text = icon,
		Font = Enum.Font.GothamBold,
		TextSize = 22,
		TextColor3 = T().Text,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	}, iconBg)
	reg(iconLabel, "TextColor3", "Text")
	local nameLabel = label(name .. " — Level " .. level, 16, "Text", row, true)
	nameLabel.Position = UDim2.new(0, 68, 0, 8)
	nameLabel.Size = UDim2.new(1, -140, 0, 22)
	reg(nameLabel, "TextColor3", "Text")
	progressBar(row, UDim2.new(0, 68, 0, 40), 1, progress).Size = UDim2.new(1, -140, 0, 8)
	local chevron = new("TextLabel", {
		Text = "›",
		Font = Enum.Font.GothamBold,
		TextSize = 24,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 30, 1, 0),
		Position = UDim2.new(1, -40, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	}, row)
	reg(chevron, "TextColor3", "Muted")
end

-- ===== Badges =====
local badges = makeTab("Badges")
pageTitle("Badges", "Earn them by playing", badges)
for _, badge in ipairs({
	{ "First Chop", "Chop your first tree" },
	{ "Timber Tycoon", "Earn $10,000 from selling wood" },
	{ "Rainbow Hunter", "Chop the Rainbow Tree" },
	{ "Ship It", "Deliver 25 crates to the cargo ship" },
}) do
	local row = rowCard(badges, 56)
	local iconBg = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(0, 36, 0, 36),
		Position = UDim2.new(0, 12, 0, 10),
	}, row)
	corner(iconBg, 10)
	reg(iconBg, "BackgroundColor3", "Gold")
	local l = label(badge[1], 15, "Text", row, true)
	l.Position = UDim2.new(0, 60, 0, 6)
	reg(l, "TextColor3", "Text")
	local d = label(badge[2], 12, "Muted", row, false)
	d.Position = UDim2.new(0, 60, 0, 28)
	reg(d, "TextColor3", "Muted")
end

-- ===== Settings (includes Dark / Light mode) =====
local togglePainters = {}
local settings = makeTab("Settings")
pageTitle("Settings", "Make the game yours", settings)
local function settingRow(text, initial, onToggle)
	local row = rowCard(settings, 48)
	local l = label(text, 15, "Text", row, true)
	l.Position = UDim2.new(0, 16, 0, 8)
	reg(l, "TextColor3", "Text")
	local state = initial
	local toggle = new("TextButton", {
		Text = state and "ON" or "OFF",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(0, 80, 0, 32),
		Position = UDim2.new(1, -96, 0, 8),
	}, row)
	corner(toggle, 16)
	local function paint()
		toggle.BackgroundColor3 = state and T().Accent or T().Track
	end
	paint()
	toggle.MouseButton1Click:Connect(function()
		state = not state
		toggle.Text = state and "ON" or "OFF"
		paint()
		if onToggle then
			onToggle(state)
		end
	end)
	table.insert(togglePainters, paint)
	return toggle
end
settingRow("Show Nametag", true)
settingRow("Truck Doors locked at spawn", true)
settingRow("Wood Access — Everyone can move your wood", true)
-- Dark / Light mode: ON = Dark, OFF = Light. Switches EVERY UI at once.
settingRow("Dark Mode", UITheme.Current == "Dark", function(state)
	UITheme.Set(state and "Dark" or "Light")
end)

-- Theme change: recolor everything, re-paint toggles, refresh the nav highlight.
UITheme.Changed:Connect(function()
	applyTheme()
	for _, paint in ipairs(togglePainters) do
		paint()
	end
	showTab(currentTab)
	refreshCash()
end)

showTab("Skills")
