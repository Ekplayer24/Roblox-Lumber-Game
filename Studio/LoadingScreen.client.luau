--!strict
-- Full-screen loading screen: a sawn log whose growth rings light up from the
-- heart outwards as the game loads. Lifts away like a shutter when done.
-- Shows at least MIN_SECONDS and never more than MAX_SECONDS, so it cannot hang.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local MIN_SECONDS, MAX_SECONDS, TIP_SECONDS = 4, 14, 3.5
local RINGS, RING_POINTS = 18, 18

local started = os.clock()
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local UIKit = require(ReplicatedStorage:WaitForChild("UIKit")) :: any
local UIContent = require(ReplicatedStorage:WaitForChild("UIContent")) :: any
local Config = require(ReplicatedStorage:WaitForChild("Config")) :: any

local gui = UIKit.new("ScreenGui", nil, {
	Name = "LoadingScreen",
	DisplayOrder = 100,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.None,
})
local back = UIKit.new("Frame", gui, { Size = UDim2.fromScale(1, 1), Active = true, ClipsDescendants = true }, { BackgroundColor3 = "Backdrop" })

-- The log end ---------------------------------------------------------------
local log = UIKit.new("Frame", back, { AnchorPoint = Vector2.new(0.5, 0.5) })
local random = Random.new(17)
local bumps = {}
for i = 1, RING_POINTS do
	bumps[i] = random:NextNumber(-1, 1)
end
local ringPaths: { Path2D } = {}
local function ring(radius: number, wobble: number, thickness: number, key: string): Path2D
	local spots = {}
	for i = 1, RING_POINTS do
		local a = (i - 1) / RING_POINTS * math.pi * 2
		local r = radius * (1 + bumps[i] * wobble)
		-- the heart sits a little off centre, as in a real trunk
		local shift = (1 - radius / 0.48) * 0.035
		spots[i] = Vector2.new(0.5 - shift + math.cos(a) * r, 0.5 + shift + math.sin(a) * r)
	end
	local points = {}
	for i = 1, RING_POINTS do
		local before = spots[(i - 2) % RING_POINTS + 1]
		local after = spots[i % RING_POINTS + 1]
		local t = (after - before) / 6
		table.insert(points, Path2DControlPoint.new(UDim2.fromScale(spots[i].X, spots[i].Y), UDim2.fromScale(-t.X, -t.Y), UDim2.fromScale(t.X, t.Y)))
	end
	local path = UIKit.new("Path2D", log, { Closed = true, Thickness = thickness }, { Color3 = key })
	path:SetControlPoints(points)
	return path
end
local radius = 0.022
for i = 1, RINGS do
	ringPaths[i] = ring(radius, 0.01 + i * 0.0009, random:NextNumber(2, 4.5), "WoodDim")
	radius += random:NextNumber(0.017, 0.031)
end
ring(0.468, 0.028, 12, "WoodDim") -- bark
ring(0.487, 0.032, 4, "WoodDim")

-- Words and bar --------------------------------------------------------------
local column = UIKit.new("Frame", back)
local columnScale = UIKit.new("UIScale", column)
local title = UIKit.text(column, Config.GameName, 84, "Text", UIKit.Bold, { Size = UDim2.new(1, 0, 0, 88), TextScaled = true })
UIKit.new("UITextSizeConstraint", title, { MaxTextSize = 84, MinTextSize = 28 })
UIKit.text(column, UIContent.Tagline, 25, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(4, 92) })
local track, setBar = UIKit.bar(column, { Position = UDim2.fromOffset(4, 166), Size = UDim2.new(1, -4, 0, 8) })
local status = UIKit.text(column, "Loading the map", 18, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(4, 186), Size = UDim2.new(1, -70, 0, 24) })
local percent = UIKit.text(column, "0%", 18, "Text", UIKit.Bold, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 186), Size = UDim2.fromOffset(60, 24), TextXAlignment = Enum.TextXAlignment.Right })
local tips = UIContent.Tips
local tipIndex = math.random(#tips)
local tip = UIKit.text(column, tips[tipIndex], 19, "Text", UIKit.Medium, {
	Position = UDim2.fromOffset(4, 246),
	Size = UDim2.new(1, -4, 0, 52),
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
})

local unfit = UIKit.fit(function(scale: number, w: number, h: number)
	columnScale.Scale = scale
	if w > h then
		local width = math.min(500, w * 0.42)
		column.AnchorPoint = Vector2.new(0, 0.5)
		column.Position = UDim2.fromScale(0.08, 0.5)
		column.Size = UDim2.fromOffset(width, 300)
		local size = math.min(h * 1.02, w * 0.56) * scale
		log.Size = UDim2.fromOffset(size, size)
		log.Position = UDim2.fromScale(0.75, 0.5)
	else
		column.AnchorPoint = Vector2.new(0.5, 1)
		column.Position = UDim2.fromScale(0.5, 0.94)
		column.Size = UDim2.fromOffset(math.min(500, w * 0.86), 300)
		local size = math.min(w * 0.9, h * 0.46) * scale
		log.Size = UDim2.fromOffset(size, size)
		log.Position = UDim2.fromScale(0.5, 0.29)
	end
end)

gui.Parent = playerGui
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- Hide the Roblox bars while loading, then put back exactly what was on.
local hidden: { Enum.CoreGuiType } = {}
for _, item in { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health, Enum.CoreGuiType.EmotesMenu } do
	local ok, on = pcall(function()
		return StarterGui:GetCoreGuiEnabled(item)
	end)
	if ok and on then
		table.insert(hidden, item)
		StarterGui:SetCoreGuiEnabled(item, false)
	end
end

-- Real progress: the place arriving counts for 40%, its assets for the rest.
local total, done, listed = 1, 0, false
task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local queue: { Instance } = {}
	for _, root in { workspace, ReplicatedStorage } :: { Instance } do
		for _, item in root:GetDescendants() do
			if item:IsA("MeshPart") or item:IsA("Decal") or item:IsA("SurfaceAppearance") or item:IsA("ImageLabel") or item:IsA("Sound") then
				table.insert(queue, item)
			end
		end
	end
	total = math.max(1, #queue)
	listed = true
	for i = 1, #queue, 20 do
		pcall(function()
			ContentProvider:PreloadAsync(table.move(queue, i, math.min(i + 19, #queue), 1, {}))
		end)
		done = math.min(i + 19, #queue)
	end
	done = total
end)

local shown, lit, lastTip = 0, 0, os.clock()
while true do
	local elapsed = os.clock() - started
	local real = if listed then 0.4 + 0.6 * done / total else math.min(0.35, elapsed * 0.1)
	local goal = if elapsed >= MAX_SECONDS then 1 else math.min(real, elapsed / MIN_SECONDS)
	shown = math.max(shown, goal)
	setBar(shown, true)
	percent.Text = math.floor(shown * 100) .. "%"
	status.Text = if not listed then "Loading the map" elseif shown < 0.95 then "Loading trees and machines" else "Ready"
	local wanted = math.floor(shown * RINGS + 0.001)
	while lit < wanted do
		lit += 1
		UIKit.bind(ringPaths[lit], "Color3", "Wood")
	end
	if os.clock() - lastTip >= TIP_SECONDS then
		lastTip = os.clock()
		tipIndex = tipIndex % #tips + 1
		tip.Text = tips[tipIndex]
	end
	if shown >= 1 then
		break
	end
	task.wait()
end
task.wait(0.35)

for _, item in hidden do
	StarterGui:SetCoreGuiEnabled(item, true)
end
player:SetAttribute("LoadingDone", true)
local lift = TweenService:Create(back, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.fromScale(0, -1.02) })
lift:Play()
lift.Completed:Wait()
unfit()
gui:Destroy()
