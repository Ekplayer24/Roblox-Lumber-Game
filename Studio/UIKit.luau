--!strict
-- Shared building blocks for every TimberWorks screen: themed colours, text,
-- cards, buttons, progress bars, line icons, screen fitting and toasts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local UITheme = require(ReplicatedStorage:WaitForChild("UITheme")) :: any

local UIKit = {}

local FAMILY = "rbxasset://fonts/families/BuilderSans.json"
UIKit.Regular = Font.new(FAMILY, Enum.FontWeight.Regular)
UIKit.Medium = Font.new(FAMILY, Enum.FontWeight.Medium)
UIKit.Bold = Font.new(FAMILY, Enum.FontWeight.Bold)

UIKit.Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
UIKit.Smooth = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

-- Theme binding ------------------------------------------------------------
local bound: { [Instance]: { [string]: string } } = {}
local shades: { [UIGradient]: boolean } = {}

local function paintShade(gradient: UIGradient)
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), UITheme.Get().WindowShade)
end

function UIKit.bind(inst: Instance, prop: string, key: string)
	local map = bound[inst]
	if not map then
		map = {}
		bound[inst] = map
		inst.Destroying:Once(function()
			bound[inst] = nil
		end)
	end
	map[prop] = key;
	(inst :: any)[prop] = UITheme.Get()[key]
end

UITheme.Changed:Connect(function()
	local colors = UITheme.Get()
	for inst, map in bound do
		for prop, key in map do
			(inst :: any)[prop] = colors[key]
		end
	end
	for gradient in shades do
		paintShade(gradient)
	end
end)

-- Darkens a surface towards the bottom, like the approved window.
function UIKit.shade(parent: GuiObject)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	paintShade(gradient)
	gradient.Parent = parent
	shades[gradient] = true
	gradient.Destroying:Once(function()
		shades[gradient] = nil
	end)
end

-- Basics -------------------------------------------------------------------
-- colors: { BackgroundColor3 = "Card" } uses theme keys.
function UIKit.new(class: string, parent: Instance?, props: { [string]: any }?, colors: { [string]: string }?): any
	local inst = Instance.new(class) :: any
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		if not (colors and colors.BackgroundColor3) then
			inst.BackgroundTransparency = 1
		end
	elseif inst:IsA("ScreenGui") then
		inst.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end
	for key, value in props or {} do
		inst[key] = value
	end
	for prop, key in colors or {} do
		UIKit.bind(inst, prop, key)
	end
	inst.Parent = parent
	return inst
end

function UIKit.corner(parent: Instance, radius: number)
	UIKit.new("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end

function UIKit.edge(parent: Instance, transparency: number?, key: string?)
	return UIKit.new("UIStroke", parent, {
		Thickness = 1,
		Transparency = transparency or 0.35,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, { Color = key or "Edge" })
end

function UIKit.pad(parent: Instance, x: number, y: number)
	UIKit.new("UIPadding", parent, {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y),
		PaddingBottom = UDim.new(0, y),
	})
end

function UIKit.list(parent: Instance, gap: number, props: { [string]: any }?)
	local all: { [string]: any } = { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }
	for key, value in props or {} do
		all[key] = value
	end
	return UIKit.new("UIListLayout", parent, all)
end

function UIKit.text(parent: Instance, text: string, size: number, key: string, font: Font?, props: { [string]: any }?): TextLabel
	local label = UIKit.new("TextLabel", parent, {
		Text = text,
		TextSize = size,
		FontFace = font or UIKit.Medium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, 0, 0, math.ceil(size * 1.2)),
	}, { TextColor3 = key })
	for name, value in props or {} do
		label[name] = value
	end
	return label
end

function UIKit.card(parent: Instance, size: UDim2, radius: number?, key: string?): Frame
	local card = UIKit.new("Frame", parent, { Size = size }, { BackgroundColor3 = key or "Card" })
	UIKit.corner(card, radius or 18)
	UIKit.edge(card, 0.45)
	return card
end

function UIKit.comma(value: number): string
	local digits = tostring(math.floor(math.abs(value) + 0.5))
	local out = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (if value < 0 then "-" else "") .. out
end

-- Icons --------------------------------------------------------------------
-- Drawn with Path2D on a 24 x 24 grid, so they follow the theme and need no uploads.
-- { points..., closed = true } is a line; { c = { x, y, r } } is a circle.
local function teeth(count: number, outer: number, inner: number, slant: number, width: number): { any }
	local points: { any } = {}
	for i = 0, count - 1 do
		for _, corner in { { -width, inner }, { -width * 0.6 + slant, outer }, { width * 0.6 + slant, outer }, { width, inner } } do
			local a = (i + corner[1]) / count * math.pi * 2
			table.insert(points, 12 + math.cos(a) * corner[2])
			table.insert(points, 12 + math.sin(a) * corner[2])
		end
	end
	points.closed = true
	return points
end

local function blade(count: number): { any }
	local points: { any } = {}
	for i = 0, count - 1 do
		local a, b = i / count * math.pi * 2, (i + 0.25) / count * math.pi * 2
		table.insert(points, 12 + math.cos(a) * 7.4)
		table.insert(points, 12 + math.sin(a) * 7.4)
		table.insert(points, 12 + math.cos(b) * 10)
		table.insert(points, 12 + math.sin(b) * 10)
	end
	points.closed = true
	return points
end

local ICONS: { [string]: { any } } = {
	home = { { 3, 11, 12, 3.5, 21, 11 }, { 5.5, 9.2, 5.5, 20.5, 18.5, 20.5, 18.5, 9.2 }, { 9.8, 20.5, 9.8, 14.5, 14.2, 14.5, 14.2, 20.5 } },
	contract = { { 13.5, 3, 5.5, 3, 5.5, 21, 18.5, 21, 18.5, 8, closed = true }, { 13.5, 3, 13.5, 8, 18.5, 8 }, { 9, 12.5, 15, 12.5 }, { 9, 16.5, 15, 16.5 } },
	skills = { { 5, 20, 5, 14.5 }, { 12, 20, 12, 9.5 }, { 19, 20, 19, 4 } },
	award = { { c = { 12, 9, 5.8 } }, { c = { 12, 9, 2.2 } }, { 8.4, 13.6, 7.2, 21, 12, 18.4, 16.8, 21, 15.6, 13.6 } },
	settings = { teeth(8, 9.8, 7.4, 0, 0.3), { c = { 12, 12, 3 } } },
	close = { { c = { 12, 12, 9 } }, { 9, 9, 15, 15 }, { 15, 9, 9, 15 } },
	cross = { { 6, 6, 18, 18 }, { 18, 6, 6, 18 } },
	gift = { { 3.5, 8, 20.5, 8, 20.5, 12, 3.5, 12, closed = true }, { 5, 12, 5, 20.5, 19, 20.5, 19, 12 }, { 12, 8, 12, 20.5 }, { 12, 8, 8, 7.6, 6.8, 5.4, 8.4, 3.6, 10.6, 4.6, 12, 8, 13.4, 4.6, 15.6, 3.6, 17.2, 5.4, 16, 7.6, 12, 8 } },
	axe = { { 5, 21, 14.6, 5.6 }, { 10.4, 5.4, 13.4, 2.8, 17, 5, 20.8, 6.4, 20.4, 10.4, 17.6, 14, 15, 10.6, 11.6, 8.6, closed = true } },
	saw = { blade(12), { c = { 12, 12, 2 } } },
	truck = { { 5, 17.5, 2.5, 17.5, 2.5, 6, 14, 6, 14, 17.5 }, { 9.2, 17.5, 14.8, 17.5 }, { 14, 10, 18, 10, 21.5, 13.6, 21.5, 17.5, 19.2, 17.5 }, { c = { 7.1, 17.8, 2 } }, { c = { 17, 17.8, 2 } } },
	compass = { { c = { 12, 12, 9 } }, { 15.8, 8.2, 13.6, 13.6, 8.2, 15.8, 10.4, 10.4, closed = true } },
	crate = { { 3.5, 5, 20.5, 5, 20.5, 19, 3.5, 19, closed = true }, { 3.5, 9.7, 20.5, 9.7 }, { 3.5, 14.3, 20.5, 14.3 }, { 7.5, 5, 7.5, 19 }, { 16.5, 5, 16.5, 19 } },
	chevron = { { 9.5, 5.5, 16, 12, 9.5, 18.5 } },
	back = { { 14.5, 5.5, 8, 12, 14.5, 18.5 } },
	lock = { { 5, 11, 19, 11, 19, 20.5, 5, 20.5, closed = true }, { 8, 11, 8, 7.5, 9.4, 4.8, 12, 3.8, 14.6, 4.8, 16, 7.5, 16, 11 } },
	check = { { 4.5, 12.5, 9.8, 17.8, 19.5, 7 } },
}

function UIKit.circle(x: number, y: number, r: number): { Path2DControlPoint }
	local k = r * 0.5523
	local function point(px: number, py: number, tx: number, ty: number)
		return Path2DControlPoint.new(UDim2.fromScale(px, py), UDim2.fromScale(-tx, -ty), UDim2.fromScale(tx, ty))
	end
	return { point(x, y - r, k, 0), point(x + r, y, 0, k), point(x, y + r, -k, 0), point(x - r, y, 0, -k) }
end

function UIKit.icon(parent: Instance, name: string, size: number, key: string, props: { [string]: any }?): Frame
	local holder = UIKit.new("Frame", parent, { Name = "Icon", Size = UDim2.fromOffset(size, size) })
	for prop, value in props or {} do
		holder[prop] = value
	end
	for _, shape in ICONS[name] do
		local path = UIKit.new("Path2D", holder, nil, { Color3 = key })
		if shape.c then
			path.Closed = true
			path:SetControlPoints(UIKit.circle(shape.c[1] / 24, shape.c[2] / 24, shape.c[3] / 24))
		else
			local points = {}
			for i = 1, #shape, 2 do
				table.insert(points, Path2DControlPoint.new(UDim2.fromScale(shape[i] / 24, shape[i + 1] / 24)))
			end
			path.Closed = shape.closed == true
			path:SetControlPoints(points)
		end
	end
	-- Path2D thickness is in screen pixels and ignores UIScale, so follow the real size.
	local function weigh()
		for _, path in holder:GetChildren() do
			if path:IsA("Path2D") then
				path.Thickness = math.max(1.4, holder.AbsoluteSize.X / 24 * 2)
			end
		end
	end
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(weigh)
	weigh()
	return holder
end

function UIKit.tint(icon: Instance, key: string)
	for _, path in icon:GetChildren() do
		if path:IsA("Path2D") then
			UIKit.bind(path, "Color3", key)
		end
	end
end

-- Controls -----------------------------------------------------------------
function UIKit.pressable(button: GuiButton, restKey: string?, hoverKey: string?, onActivated: () -> ())
	button.AutoButtonColor = false
	-- Gamepad highlight: a blue outline in the button's own shape. Add the corner first.
	local shape = button:FindFirstChildOfClass("UICorner")
	local highlight = UIKit.new("Frame", nil, { Size = UDim2.fromScale(1, 1) })
	UIKit.new("UICorner", highlight, { CornerRadius = if shape then shape.CornerRadius else UDim.new(0, 14) })
	UIKit.edge(highlight, 0, "Accent").Thickness = 2
	button.SelectionImageObject = highlight
	local scale = UIKit.new("UIScale", button)
	local function press(to: number)
		TweenService:Create(scale, UIKit.Fast, { Scale = to }):Play()
	end
	local function hover(on: boolean)
		if restKey and hoverKey and button.Active then
			UIKit.bind(button, "BackgroundColor3", if on then hoverKey else restKey)
		end
		if not on then
			press(1)
		end
	end
	button.MouseEnter:Connect(function()
		hover(true)
	end)
	button.MouseLeave:Connect(function()
		hover(false)
	end)
	button.MouseButton1Down:Connect(function()
		press(0.97)
	end)
	button.MouseButton1Up:Connect(function()
		press(1)
	end)
	button.Activated:Connect(onActivated)
end

function UIKit.button(parent: Instance, text: string, size: UDim2, onActivated: () -> (), quiet: boolean?): TextButton
	local rest, over = if quiet then "Pill" else "Accent", if quiet then "Tile" else "AccentHover"
	local button = UIKit.new("TextButton", parent, {
		Text = text,
		TextSize = 17,
		FontFace = UIKit.Bold,
		Size = size,
	}, { BackgroundColor3 = rest, TextColor3 = if quiet then "Text" else "OnAccent" })
	UIKit.corner(button, 14)
	if quiet then
		UIKit.edge(button, 0.3)
	end
	UIKit.pressable(button, rest, over, onActivated)
	return button
end

function UIKit.setEnabled(button: TextButton, enabled: boolean)
	button.Active = enabled
	button.Interactable = enabled
	UIKit.bind(button, "BackgroundColor3", if enabled then "Accent" else "Track")
	UIKit.bind(button, "TextColor3", if enabled then "OnAccent" else "Muted")
end

function UIKit.bar(parent: Instance, props: { [string]: any }, fillKey: string?): (Frame, (number, boolean?) -> ())
	local track = UIKit.new("Frame", parent, props, { BackgroundColor3 = "Track" })
	UIKit.new("UICorner", track, { CornerRadius = UDim.new(1, 0) })
	local fill = UIKit.new("Frame", track, { Size = UDim2.fromScale(0, 1) }, { BackgroundColor3 = fillKey or "Accent" })
	UIKit.new("UICorner", fill, { CornerRadius = UDim.new(1, 0) })
	local function set(fraction: number, instant: boolean?)
		local goal = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
		if instant then
			fill.Size = goal
		else
			TweenService:Create(fill, UIKit.Smooth, { Size = goal }):Play()
		end
	end
	return track, set
end

-- Screen fitting -----------------------------------------------------------
-- Calls apply(scale, width, height) now and whenever the screen changes. Width and
-- height are the screen in design units: multiply by scale to get pixels. Pass the
-- ScreenGui to fit inside its safe area instead of the whole screen.
-- Returns a function that stops it and one that fits again right away.
function UIKit.fit(apply: (number, number, number) -> (), gui: ScreenGui?): (() -> (), () -> ())
	local connections: { RBXScriptConnection } = {}
	local sizeConnection: RBXScriptConnection? = nil
	local function refresh()
		local camera = workspace.CurrentCamera
		local v = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		if gui and gui.AbsoluteSize.X >= 10 and gui.AbsoluteSize.Y >= 10 then
			v = gui.AbsoluteSize
		end
		if v.X < 10 or v.Y < 10 then
			return
		end
		local scale = math.clamp(math.min(v.X / 1180, v.Y / 720), 0.82, 2)
		apply(scale, v.X / scale, v.Y / scale)
	end
	local function watch()
		if sizeConnection then
			sizeConnection:Disconnect()
		end
		local camera = workspace.CurrentCamera
		if camera then
			sizeConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
		end
		refresh()
	end
	table.insert(connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watch))
	if gui then
		table.insert(connections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh))
	end
	watch()
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
		if sizeConnection then
			sizeConnection:Disconnect()
		end
	end, refresh
end

-- Toasts and server requests -------------------------------------------------
local toastHolder: Frame? = nil

function UIKit.toast(message: string, key: string?)
	local holder = toastHolder
	if not holder then
		local gui = UIKit.new("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
			Name = "Toasts",
			ResetOnSpawn = false,
			DisplayOrder = 50,
		})
		local made = UIKit.new("Frame", gui, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 72),
			Size = UDim2.fromOffset(420, 200),
		})
		UIKit.list(made, 8, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		holder = made
		toastHolder = made
	end
	local pill = UIKit.new("TextLabel", holder, {
		Text = message,
		TextSize = 17,
		FontFace = UIKit.Medium,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 42),
	}, { BackgroundColor3 = "Card", TextColor3 = key or "Text" })
	UIKit.corner(pill, 14)
	UIKit.edge(pill, 0.2)
	UIKit.pad(pill, 18, 0)
	task.delay(2.6, function()
		pill:Destroy()
	end)
end

-- Game systems add a RemoteEvent named after the action to ReplicatedStorage.UIRemotes.
-- The server decides every result; the UI only asks.
function UIKit.request(action: string, ...: any): boolean
	local folder = ReplicatedStorage:FindFirstChild("UIRemotes")
	local remote = folder and folder:FindFirstChild(action)
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(...)
		return true
	end
	UIKit.toast("This isn't open yet. Check back soon.")
	return false
end

return UIKit
