--!strict
-- The Home page: Home, Contracts, Skills, Badges and Settings in the approved
-- dark/light look. Opens with ReplicatedStorage.ToggleHomeUI, M or D-pad up.
-- It only shows attributes on the player (names are in UIContent) and asks the
-- server through UIKit.request; nothing is decided here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local UITheme = require(ReplicatedStorage:WaitForChild("UITheme")) :: any
local UIKit = require(ReplicatedStorage:WaitForChild("UIKit")) :: any
local UIContent = require(ReplicatedStorage:WaitForChild("UIContent")) :: any
local new, text, icon = UIKit.new, UIKit.text, UIKit.icon

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("HomePage") then
	return -- StarterGui scripts run again on respawn; the page stays.
end

local refreshers: { () -> () } = {}
-- Descriptions wrap onto a second line on narrow screens, and their card grows with them.
local wrapping: { { card: Frame, label: TextLabel, height: number } } = {}
local function wrap(card: Frame, label: TextLabel)
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Top
	table.insert(wrapping, { card = card, label = label, height = card.Size.Y.Offset })
end
local function number(name: string, fallback: number): number
	local value = player:GetAttribute(name)
	return if type(value) == "number" then value else fallback
end

local gui = new("ScreenGui", nil, {
	Name = "HomePage",
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	DisplayOrder = 10,
	Enabled = false,
})
local main = new("CanvasGroup", gui, { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, { BackgroundColor3 = "Window" })
UIKit.corner(main, 26)
UIKit.edge(main, 0.1)
UIKit.shade(main)
local mainScale = new("UIScale", main)

-- Header ---------------------------------------------------------------------
local header = new("Frame", main, { Size = UDim2.new(1, 0, 0, 96) })
local homeIcon = icon(header, "home", 36, "Text", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 41, 0.5, 0) })
local titles = new("Frame", header, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 104, 0.5, 0), Size = UDim2.new(0.4, 0, 0, 58) })
text(titles, "Home", 32, "Text", UIKit.Bold)
local welcome = text(titles, "Welcome back!", 18, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(0, 36) })

local pills = new("Frame", header, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -26, 0.5, 0), Size = UDim2.new(0.5, 0, 0, 44) })
UIKit.list(pills, 12, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right })

local redeem = new("TextButton", pills, { Text = "", Size = UDim2.fromOffset(162, 44), LayoutOrder = 1 }, { BackgroundColor3 = "Pill" })
UIKit.corner(redeem, 22)
UIKit.edge(redeem, 0.2)
icon(redeem, "gift", 22, "Text", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0) })
local redeemLabel = text(redeem, "Redeem Code", 17, "Text", UIKit.Medium, { Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -56, 1, 0) })

local cash = new("TextLabel", pills, {
	TextSize = 18,
	FontFace = UIKit.Bold,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 44),
	LayoutOrder = 2,
}, { BackgroundColor3 = "Pill", TextColor3 = "Text" })
UIKit.corner(cash, 22)
UIKit.edge(cash, 0.2)
UIKit.pad(cash, 16, 0)

-- Sidebar and pages ------------------------------------------------------------
local sidebar = new("Frame", main, { Name = "Sidebar" })
UIKit.list(sidebar, 6)
UIKit.pad(sidebar, 18, 16)
local panel = new("Frame", main, { Name = "Panel" }, { BackgroundColor3 = "Panel" })
UIKit.corner(panel, 20)
UIKit.edge(panel, 0.5)

local pages: { [string]: ScrollingFrame } = {}
local navs: { [string]: { button: TextButton, icon: Frame, label: TextLabel } } = {}
local current = ""

local function page(name: string, heading: string, subtitle: string): ScrollingFrame
	local frame = new("ScrollingFrame", panel, {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		Visible = false,
	}, { ScrollBarImageColor3 = "Edge" })
	UIKit.list(frame, 11)
	local function bar()
		frame.ScrollBarThickness = if frame.AbsoluteCanvasSize.Y > frame.AbsoluteWindowSize.Y + 8 then 4 else 0
	end
	frame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(bar)
	frame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(bar)
	UIKit.pad(frame, 28, 16)
	local top = new("Frame", frame, { Size = UDim2.new(1, 0, 0, 60), LayoutOrder = -100 })
	text(top, heading, 30, "Text", UIKit.Bold)
	text(top, subtitle, 18, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(0, 35) })
	pages[name] = frame
	return frame
end

local function show(name: string)
	current = name
	for key, frame in pages do
		frame.Visible = key == name
	end
	for key, nav in navs do
		local on = key == name
		nav.button.BackgroundTransparency = if on then 0 else 1
		UIKit.tint(nav.icon, if on then "AccentText" else "Muted")
		UIKit.bind(nav.label, "TextColor3", if on then "AccentText" else "Muted")
	end
end

local function navButton(name: string, iconName: string, order: number, key: string, onActivated: () -> ())
	local button = new("TextButton", sidebar, { Name = name, Text = "", Size = UDim2.new(1, 0, 0, 50), LayoutOrder = order }, { BackgroundColor3 = "SelectedNav" })
	button.BackgroundTransparency = 1
	UIKit.corner(button, 20)
	local picture = icon(button, iconName, 24, key, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 22, 0.5, 0) })
	local label = text(button, name, 19, key, UIKit.Medium, { Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -66, 1, 0) })
	UIKit.pressable(button, nil, nil, onActivated)
	return { button = button, icon = picture, label = label }
end
for i, item in { { "Home", "home" }, { "Contracts", "contract" }, { "Skills", "skills" }, { "Badges", "award" }, { "Settings", "settings" } } do
	navs[item[1]] = navButton(item[1], item[2], i, "Muted", function()
		show(item[1])
	end)
end

-- Skills -------------------------------------------------------------------------
local selectSkill: (any) -> ()

local function skillState(skill: any): (number, number, number)
	local goal = math.max(1, number(`Skill_{skill.Id}_Goal`, 1))
	return number(`Skill_{skill.Id}_Level`, 1), number(`Skill_{skill.Id}_XP`, 0), goal
end

local function skillRow(parent: Instance, skill: any, order: number)
	local row = new("TextButton", parent, { Text = "", Size = UDim2.new(1, 0, 0, 68), LayoutOrder = order }, { BackgroundColor3 = "Card" })
	UIKit.corner(row, 20)
	UIKit.edge(row, 0.45)
	local tile = new("Frame", row, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.fromOffset(48, 48) }, { BackgroundColor3 = "Tile" })
	UIKit.corner(tile, 13)
	icon(tile, skill.Icon, 28, "Icon", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	local name = text(row, "", 19, "Text", UIKit.Medium, { Position = UDim2.fromOffset(84, 13), Size = UDim2.new(1, -150, 0, 24) })
	local _, setBar = UIKit.bar(row, { Position = UDim2.fromOffset(84, 43), Size = UDim2.new(1, -140, 0, 9) })
	icon(row, "chevron", 22, "Icon", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0) })
	UIKit.pressable(row, "Card", "CardHover", function()
		selectSkill(skill)
		show("Skills")
	end)
	table.insert(refreshers, function()
		local level, xp, goal = skillState(skill)
		name.Text = `{skill.Name} — Level {level}`
		setBar(xp / goal)
	end)
end

local home = page("Home", "Skills", "Level up by doing the work")
for i, skill in UIContent.Skills do
	skillRow(home, skill, i)
end

local skills = page("Skills", "Skills", "Level up by doing the work")
local detail = UIKit.card(skills, UDim2.new(1, 0, 0, 156), 20)
detail.LayoutOrder = 0
local detailTile = new("Frame", detail, { Position = UDim2.fromOffset(20, 20), Size = UDim2.fromOffset(72, 72) }, { BackgroundColor3 = "SelectedNav" })
UIKit.corner(detailTile, 18)
local detailName = text(detail, "", 26, "Text", UIKit.Bold, { Position = UDim2.fromOffset(112, 22), Size = UDim2.new(1, -230, 0, 32) })
local detailText = text(detail, "", 17, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(112, 58), Size = UDim2.new(1, -132, 0, 24) })
local detailLevel = text(detail, "", 19, "AccentText", UIKit.Bold, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -22, 0, 26), Size = UDim2.fromOffset(110, 24), TextXAlignment = Enum.TextXAlignment.Right })
local _, setDetail = UIKit.bar(detail, { Position = UDim2.fromOffset(20, 110), Size = UDim2.new(1, -40, 0, 10) })
local detailXP = text(detail, "", 15, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(20, 126), Size = UDim2.new(1, -40, 0, 20) })
local chosen = UIContent.Skills[1]
local function paintDetail()
	local level, xp, goal = skillState(chosen)
	detailName.Text = chosen.Name
	detailText.Text = chosen.Text
	detailLevel.Text = `Level {level}`
	setDetail(xp / goal)
	detailXP.Text = if player:GetAttribute(`Skill_{chosen.Id}_Goal`) then `{UIKit.comma(xp)} / {UIKit.comma(goal)} XP` else "No XP earned yet"
end
function selectSkill(skill: any)
	chosen = skill
	detailTile:ClearAllChildren()
	UIKit.corner(detailTile, 18)
	icon(detailTile, skill.Icon, 42, "AccentText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	paintDetail()
end
table.insert(refreshers, paintDetail)
for i, skill in UIContent.Skills do
	skillRow(skills, skill, i)
end

-- Contracts ------------------------------------------------------------------------
local contracts = page("Contracts", "Contracts", "Daily and weekly jobs for cash and XP")
local function section(parent: Instance, name: string, order: number): TextLabel
	local row = new("Frame", parent, { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = order })
	text(row, name, 20, "Text", UIKit.Bold, { Size = UDim2.new(0.5, 0, 1, 0) })
	return text(row, "", 16, "Muted", UIKit.Medium, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), TextXAlignment = Enum.TextXAlignment.Right })
end

local function contractCard(job: any, order: number)
	local card = UIKit.card(contracts, UDim2.new(1, 0, 0, 112), 20)
	card.LayoutOrder = order
	text(card, job.Level, 15, job.Color, UIKit.Bold, { Position = UDim2.fromOffset(22, 14), Size = UDim2.new(1, -190, 0, 18) })
	text(card, job.Name, 20, "Text", UIKit.Bold, { Position = UDim2.fromOffset(22, 32), Size = UDim2.new(1, -190, 0, 26) })
	wrap(card, text(card, job.Task, 17, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(22, 57), Size = UDim2.new(1, -190, 0, 22) }))
	local _, setBar = UIKit.bar(card, { Position = UDim2.new(0, 22, 1, -23), Size = UDim2.new(1, -262, 0, 9) }, job.Color)
	local count = text(card, "", 15, "Text", UIKit.Bold, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -166, 1, -28), Size = UDim2.fromOffset(64, 18), TextXAlignment = Enum.TextXAlignment.Right })
	text(card, `${UIKit.comma(job.Cash)}`, 20, "Text", UIKit.Bold, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 12), Size = UDim2.fromOffset(130, 24), TextXAlignment = Enum.TextXAlignment.Right })
	text(card, `+{UIKit.comma(job.XP)} XP`, 15, "Muted", UIKit.Medium, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 36), Size = UDim2.fromOffset(130, 18), TextXAlignment = Enum.TextXAlignment.Right })
	local collect = UIKit.button(card, "Collect", UDim2.fromOffset(130, 38), function()
		UIKit.request("CollectContract", job.Id)
	end)
	collect.AnchorPoint = Vector2.new(1, 1)
	collect.Position = UDim2.new(1, -20, 1, -12)
	table.insert(refreshers, function()
		local progress = math.min(number(`Contract_{job.Id}`, 0), job.Goal)
		local collected = player:GetAttribute(`Contract_{job.Id}_Collected`) == true
		setBar(progress / job.Goal)
		count.Text = if job.Goal >= 10000 then `{math.floor(progress / job.Goal * 100)}%` else `{progress}/{job.Goal}`
		collect.Text = if collected then "Collected" else "Collect"
		UIKit.setEnabled(collect, progress >= job.Goal and not collected)
	end)
end
local dailyTimer = section(contracts, "Daily", 0)
for i, job in UIContent.Daily do
	contractCard(job, i)
end
local weeklyTimer = section(contracts, "Weekly", 10)
for i, job in UIContent.Weekly do
	contractCard(job, 10 + i)
end

local function paintTimers()
	local now = workspace:GetServerTimeNow()
	local day = 86400 - now % 86400
	dailyTimer.Text = string.format("New jobs in %dh %02dm", day // 3600, day % 3600 // 60)
	local week = 604800 - (now - 4 * 86400) % 604800 -- weeks turn over on Monday, 00:00 UTC
	weeklyTimer.Text = string.format("New jobs in %dd %dh", week // 86400, week % 86400 // 3600)
end

-- Badges -----------------------------------------------------------------------------
local badges = page("Badges", "Badges", "Earn them by playing")
for i, badge in UIContent.Badges do
	local card = UIKit.card(badges, UDim2.new(1, 0, 0, 78), 20)
	card.LayoutOrder = i
	local disc = new("Frame", card, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0), Size = UDim2.fromOffset(50, 50) }, { BackgroundColor3 = "Tile" })
	UIKit.corner(disc, 25)
	local picture = icon(disc, badge.Icon, 28, "Muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	local name = text(card, badge.Name, 20, "Muted", UIKit.Bold, { Position = UDim2.fromOffset(86, 15), Size = UDim2.new(1, -142, 0, 26) })
	wrap(card, text(card, badge.Text, 17, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(86, 41), Size = UDim2.new(1, -142, 0, 22) }))
	local mark = new("Frame", card, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.5, 0), Size = UDim2.fromOffset(24, 24) })
	local locked, earnedMark = icon(mark, "lock", 24, "Muted"), icon(mark, "check", 24, "Green")
	table.insert(refreshers, function()
		local earned = player:GetAttribute(`Badge_{badge.Id}`) == true
		UIKit.tint(picture, if earned then "Gold" else "Muted")
		UIKit.bind(name, "TextColor3", if earned then "Text" else "Muted")
		locked.Visible = not earned
		earnedMark.Visible = earned
	end)
end

-- Settings ------------------------------------------------------------------------------
local settings = page("Settings", "Settings", "Make the game yours")
local function settingRow(name: string, description: string, order: number): Frame
	local card = UIKit.card(settings, UDim2.new(1, 0, 0, 74), 20)
	card.LayoutOrder = order
	text(card, name, 20, "Text", UIKit.Medium, { Position = UDim2.fromOffset(22, 13), Size = UDim2.new(1, -200, 0, 26) })
	wrap(card, text(card, description, 16, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(22, 39), Size = UDim2.new(1, -170, 0, 22) }))
	return card
end

local function switch(parent: Instance, read: () -> boolean, write: (boolean) -> ())
	local button = new("TextButton", parent, { Text = "", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.fromOffset(60, 34) }, { BackgroundColor3 = "Track" })
	UIKit.corner(button, 17)
	local knob = new("Frame", button, { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(26, 26) }, { BackgroundColor3 = "OnAccent" })
	UIKit.corner(knob, 13)
	local function paint()
		local on = read()
		UIKit.bind(button, "BackgroundColor3", if on then "Accent" else "Track")
		TweenService:Create(knob, UIKit.Fast, { Position = UDim2.new(0, if on then 30 else 4, 0.5, 0) }):Play()
	end
	UIKit.pressable(button, nil, nil, function()
		write(not read())
		paint()
	end)
	table.insert(refreshers, paint)
end

switch(settingRow("Dark mode", "Switches every screen between dark and light", 0), function()
	return UITheme.Current == "Dark"
end, function(on: boolean)
	UITheme.Set(if on then "Dark" else "Light")
end)

for i, setting in UIContent.Settings do
	local key = "Setting_" .. setting.Id
	if player:GetAttribute(key) == nil then
		player:SetAttribute(key, setting.Default)
	end
	local row = settingRow(setting.Name, setting.Text, i)
	local function save(value: any)
		player:SetAttribute(key, value)
		local folder = ReplicatedStorage:FindFirstChild("UIRemotes")
		if folder and folder:FindFirstChild("SaveSetting") then
			UIKit.request("SaveSetting", setting.Id, value)
		end
	end
	if setting.Options then
		local options = setting.Options
		local choice: TextButton
		choice = UIKit.button(row, "", UDim2.fromOffset(130, 40), function()
			local index = table.find(options, player:GetAttribute(key)) or 1
			save(options[index % #options + 1])
		end, true)
		choice.AnchorPoint = Vector2.new(1, 0.5)
		choice.Position = UDim2.new(1, -22, 0.5, 0)
		table.insert(refreshers, function()
			choice.Text = tostring(player:GetAttribute(key))
		end)
	else
		switch(row, function()
			return player:GetAttribute(key) == true
		end, save)
	end
end

-- Redeem code -------------------------------------------------------------------------------
local cover = new("TextButton", main, { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), ZIndex = 20, Visible = false }, { BackgroundColor3 = "Backdrop" })
cover.BackgroundTransparency = 0.35
UIKit.corner(cover, 26)
local dialog = UIKit.card(cover, UDim2.fromOffset(400, 200), 22, "Panel")
dialog.AnchorPoint = Vector2.new(0.5, 0.5)
dialog.Position = UDim2.fromScale(0.5, 0.5)
dialog.Active = true
text(dialog, "Redeem Code", 24, "Text", UIKit.Bold, { Position = UDim2.fromOffset(24, 20), Size = UDim2.new(1, -48, 0, 30) })
local entry = new("TextBox", dialog, {
	Text = "",
	PlaceholderText = "Enter a code",
	ClearTextOnFocus = false,
	TextSize = 19,
	FontFace = UIKit.Medium,
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(24, 66),
	Size = UDim2.new(1, -48, 0, 46),
}, { BackgroundColor3 = "Card", TextColor3 = "Text", PlaceholderColor3 = "Muted" })
UIKit.corner(entry, 14)
UIKit.edge(entry, 0.2)
UIKit.pad(entry, 16, 0)
local function closeDialog()
	cover.Visible = false
end
local cancel = UIKit.button(dialog, "Cancel", UDim2.new(0.5, -30, 0, 44), closeDialog, true)
cancel.Position = UDim2.fromOffset(24, 132)
local confirm = UIKit.button(dialog, "Redeem", UDim2.new(0.5, -30, 0, 44), function()
	local code = entry.Text:gsub("%s", "")
	if code ~= "" and #code <= 40 and UIKit.request("RedeemCode", code) then
		entry.Text = ""
		closeDialog()
	end
end)
confirm.Position = UDim2.new(0.5, 6, 0, 132)
cover.Activated:Connect(closeDialog)
UIKit.pressable(redeem, "Pill", "Tile", function()
	cover.Visible = true
end)

-- Opening and closing --------------------------------------------------------------------------
local blur = new("BlurEffect", Lighting, { Name = "HomePageBlur", Size = 0, Enabled = false })
local fitScale = 1
local open = false
local refit: () -> ()
local scaleTween: Tween? = nil
local function setOpen(value: boolean)
	if open == value then
		return
	end
	open = value
	if value then
		gui.Enabled = true
		blur.Enabled = true
		refit()
		main.GroupTransparency = 1
		mainScale.Scale = fitScale * 0.96
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = navs[current].button
		end
	else
		closeDialog()
		GuiService.SelectedObject = nil
	end
	TweenService:Create(main, UIKit.Smooth, { GroupTransparency = if value then 0 else 1 }):Play()
	local tween = TweenService:Create(mainScale, UIKit.Smooth, { Scale = if value then fitScale else fitScale * 0.96 })
	scaleTween = tween
	tween:Play()
	TweenService:Create(blur, UIKit.Smooth, { Size = if value then 16 else 0 }):Play()
	if not value then
		task.delay(UIKit.Smooth.Time, function()
			if not open then
				gui.Enabled = false
				blur.Enabled = false
			end
		end)
	end
end
navButton("Close", "close", 6, "Red", function()
	setOpen(false)
end)

local _, fitAgain = UIKit.fit(function(scale: number, w: number, h: number)
	fitScale = scale
	if scaleTween then
		scaleTween:Cancel()
	end
	mainScale.Scale = scale
	local width, height = math.min(930, w * 0.94), math.min(600, h * 0.9)
	local small = width < 720 or height < 480
	local top, side = if small then 66 else 96, if small then 76 else 206
	main.Size = UDim2.fromOffset(width, height)
	header.Size = UDim2.new(1, 0, 0, top)
	welcome.Visible = not small
	homeIcon.Visible = not small
	titles.Position = UDim2.new(0, if small then 26 else 104, 0.5, if small then 10 else 0)
	redeemLabel.Visible = width >= 520
	redeem.Size = UDim2.fromOffset(if width >= 520 then 162 else 54, 44)
	sidebar.Position = UDim2.fromOffset(0, top)
	sidebar.Size = UDim2.new(0, side, 1, -top)
	local padding = sidebar:FindFirstChildOfClass("UIPadding")
	padding.PaddingLeft = UDim.new(0, if small then 8 else 18)
	padding.PaddingRight = UDim.new(0, if small then 8 else 18)
	padding.PaddingTop = UDim.new(0, if small then 2 else 16)
	sidebar.UIListLayout.Padding = UDim.new(0, if small then 0 else 6)
	for _, button in sidebar:GetChildren() do
		if button:IsA("TextButton") then
			button.Size = UDim2.new(1, 0, 0, if small then math.min(50, (height - top - 12) / 6) else 50)
			button.Icon.Position = if small then UDim2.new(0.5, -12, 0.5, 0) else UDim2.new(0, 22, 0.5, 0)
			button:FindFirstChildOfClass("TextLabel").Visible = not small
		end
	end
	panel.Position = UDim2.fromOffset(side, top)
	panel.Size = UDim2.new(1, -side - 14, 1, -top - 14)
	local extra = if width < 560 then 22 else 0
	for _, item in wrapping do
		item.card.Size = UDim2.new(1, 0, 0, item.height + extra)
		item.label.Size = UDim2.new(1, item.label.Size.X.Offset, 0, 22 + extra)
	end
end, gui)
refit = fitAgain

-- The gamepad highlight follows the input the player is using.
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	if open then
		local gamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		GuiService.SelectedObject = if gamepad then navs[current].button else nil
	end
end)

local function toggle()
	setOpen(not open)
end
local toggleEvent = ReplicatedStorage:FindFirstChild("ToggleHomeUI")
	or new("BindableEvent", ReplicatedStorage, { Name = "ToggleHomeUI" })
toggleEvent.Event:Connect(toggle)

local function action(context: Instance, name: string, keys: { Enum.KeyCode }, run: () -> ())
	local made = new("InputAction", context, { Name = name })
	for _, key in keys do
		new("InputBinding", made, { Name = key.Name, KeyCode = key })
	end
	made.Pressed:Connect(run)
end
local inputs = new("InputContext", ReplicatedStorage, { Name = "HomePageInputs" })
action(inputs, "ToggleHomePage", { Enum.KeyCode.M, Enum.KeyCode.DPadUp }, function()
	if not UserInputService:GetFocusedTextBox() and (not open or UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad) then
		toggle()
	end
end)
action(inputs, "CloseHomePage", { Enum.KeyCode.ButtonB }, function()
	setOpen(false)
end)

local function refresh()
	local stats = player:FindFirstChild("leaderstats")
	local money = stats and stats:FindFirstChild("Cash")
	cash.Text = "$" .. UIKit.comma(if money and money:IsA("IntValue") then money.Value else 0)
	for _, run in refreshers do
		run()
	end
end
player.AttributeChanged:Connect(refresh)
task.spawn(function()
	local money = player:WaitForChild("leaderstats"):WaitForChild("Cash") :: IntValue
	money.Changed:Connect(refresh)
	refresh()
end)
UITheme.Changed:Connect(refresh)

selectSkill(chosen)
show("Home")
refresh()
gui.Parent = playerGui

while true do
	paintTimers()
	task.wait(15)
end
