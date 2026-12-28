--!strict
-- StarterPlayerScripts.PaintUI
-- The paint screen: quick picks plus a picker for any colour, previewed live on the truck.
-- Opens from the "Paint" prompt on your own truck, or from another script with
-- ReplicatedStorage.TimberVehicles.OpenPaint:Fire(vehicleModel).
-- The preview is only local. The server checks the gamepass and sets the real colour.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local shared = ReplicatedStorage:WaitForChild("TimberVehicles")
local remotes = shared:WaitForChild("Remotes")
local VehicleConfig = require(shared:WaitForChild("VehicleConfig") :: ModuleScript) :: any
local VehicleStats = require(shared:WaitForChild("VehicleStats") :: ModuleScript) :: any
local UIKit = require(ReplicatedStorage:WaitForChild("UIKit") :: ModuleScript) :: any
local new, text = UIKit.new, UIKit.text

local player = Players.LocalPlayer
local CLOSE_DISTANCE = 45
local WIDTH = 340

local MESSAGES = {
	TooFast = "Slow down a moment, then try again.",
	NotReady = "Your garage is still loading. Try again soon.",
	NotOwned = "You don't own this truck.",
}

-- State ----------------------------------------------------------------------
type Original = { color: Color3, texture: string?, surface: SurfaceAppearance?, tint: Color3? }
local truck: Model? = nil
local originals: { [BasePart]: Original } = {}
local ownsPaint = false
local savedId = VehicleConfig.StockPaint
local chosenId = VehicleConfig.StockPaint
local hue, sat, val = 0, 0, 1
local busy = false

-- Live preview -----------------------------------------------------------------
local function remember(model: Model)
	originals = {}
	local prefix = `{model:GetAttribute("VehicleId")}_`
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name:sub(1, #prefix) == prefix and VehicleConfig.PaintParts[part.Name:sub(#prefix + 1)] then
			local surface = part:FindFirstChildOfClass("SurfaceAppearance")
			originals[part] = {
				color = part.Color,
				texture = if part:IsA("MeshPart") then part.TextureID else nil,
				surface = surface,
				tint = if surface then surface.Color else nil,
			}
		end
	end
end

local function preview(paintId: string)
	local paint = VehicleStats.paint(paintId)
	for part, was in originals do
		-- the server stores the factory look on the part the first time it is painted
		local color = if paint then paint.Color else (part:GetAttribute("StockColor") or was.color) :: Color3
		part.Color = color
		if part:IsA("MeshPart") then
			part.TextureID = if paint then "" else (part:GetAttribute("StockTexture") or was.texture or "") :: string
		end
		if was.surface then
			was.surface.Color = if paint then paint.Color else (part:GetAttribute("StockTint") or was.tint) :: Color3
		end
	end
end

-- Screen -----------------------------------------------------------------------
local gui = new("ScreenGui", player:WaitForChild("PlayerGui"), {
	Name = "PaintScreen",
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	DisplayOrder = 9,
	Enabled = false,
})
local panel = new("Frame", gui, {
	Name = "Panel",
	Active = true, -- clicks on the panel do not reach the world
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -16, 0.5, 0),
}, { BackgroundColor3 = "Window" })
UIKit.corner(panel, 24)
UIKit.edge(panel, 0.1)
UIKit.shade(panel)
local panelScale = new("UIScale", panel)

text(panel, "Paint", 24, "Text", UIKit.Bold, { Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -80, 0, 28) })
local truckName = text(panel, "", 15, "Muted", UIKit.Medium, { Position = UDim2.fromOffset(20, 41), Size = UDim2.new(1, -80, 0, 18) })
local closeButton = new("TextButton", panel, { Name = "Close", Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(40, 40) }, { BackgroundColor3 = "Pill" })
UIKit.corner(closeButton, 20)
UIKit.icon(closeButton, "cross", 20, "Text", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })

local picks = new("Frame", panel, { Name = "Picks", Position = UDim2.fromOffset(20, 68), Size = UDim2.fromOffset(300, 84) })
new("UIGridLayout", picks, { CellSize = UDim2.fromOffset(43, 38), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local pickEdges: { [string]: UIStroke } = {}

local square = new("Frame", panel, { Name = "Square", Active = true, Position = UDim2.fromOffset(20, 164), BackgroundTransparency = 0 })
UIKit.corner(square, 14)
local function shadeLayer(color: Color3, rotation: number, from: number, to: number)
	local layer = new("Frame", square, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BackgroundTransparency = 0 })
	UIKit.corner(layer, 14)
	new("UIGradient", layer, { Rotation = rotation, Transparency = NumberSequence.new(from, to) })
end
shadeLayer(Color3.new(1, 1, 1), 0, 0, 1)
shadeLayer(Color3.new(0, 0, 0), 90, 1, 0)

local hueBar = new("Frame", panel, { Name = "Hue", Active = true, BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1) })
UIKit.corner(hueBar, 11)
local rainbow = {}
for i = 0, 6 do
	table.insert(rainbow, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1)))
end
new("UIGradient", hueBar, { Color = ColorSequence.new(rainbow) })

local function knob(parent: GuiObject): Frame
	local made = new("Frame", parent, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 0 })
	UIKit.corner(made, 11)
	new("UIStroke", made, { Thickness = 3, Color = Color3.new(1, 1, 1) })
	return made
end
local squareKnob, hueKnob = knob(square), knob(hueBar)

local hexRow = new("Frame", panel, { Name = "HexRow", Size = UDim2.fromOffset(300, 40) })
local swatch = new("Frame", hexRow, { Size = UDim2.fromOffset(94, 40), BackgroundTransparency = 0 })
UIKit.corner(swatch, 14)
UIKit.edge(swatch, 0.3)
local hexBox = new("TextBox", hexRow, {
	Text = "",
	PlaceholderText = "#RRGGBB",
	ClearTextOnFocus = false,
	TextSize = 18,
	FontFace = UIKit.Medium,
	Position = UDim2.fromOffset(104, 0),
	Size = UDim2.fromOffset(196, 40),
}, { BackgroundColor3 = "Card", TextColor3 = "Text", PlaceholderColor3 = "Muted" })
UIKit.corner(hexBox, 14)
UIKit.edge(hexBox, 0.2)

local buttons = new("Frame", panel, { Name = "Buttons", Size = UDim2.fromOffset(300, 46) })
local choose: (string) -> ()
local close: () -> ()
local factory = UIKit.button(buttons, "Factory", UDim2.fromOffset(94, 46), function()
	choose(VehicleConfig.StockPaint)
end, true)
factory.Name = "Factory"

local apply: TextButton
local function refresh()
	local paint = VehicleStats.paint(chosenId)
	square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
	squareKnob.Position = UDim2.fromScale(sat, 1 - val)
	squareKnob.BackgroundColor3 = Color3.fromHSV(hue, sat, val)
	hueKnob.Position = UDim2.fromScale(hue, 0.5)
	hueKnob.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
	swatch.BackgroundColor3 = Color3.fromHSV(hue, sat, val)
	if not hexBox:IsFocused() then
		hexBox.Text = if paint then "#" .. paint.Color:ToHex():upper() else "Factory colour"
	end
	for id, edge in pickEdges do
		UIKit.bind(edge, "Color", if id == chosenId then "Accent" else "Edge")
		edge.Thickness = if id == chosenId then 3 else 1
	end
	if busy then
		apply.Text = "Painting..."
		UIKit.setEnabled(apply, false)
	elseif chosenId == savedId then
		apply.Text = "On your truck"
		UIKit.setEnabled(apply, false)
	elseif ownsPaint or chosenId == VehicleConfig.StockPaint then
		apply.Text = "Paint it"
		UIKit.setEnabled(apply, true)
	else
		apply.Text = "Get the paint pass"
		UIKit.setEnabled(apply, true)
	end
end

-- keepWheel: the picker is being dragged, so its own hue must not jump on greys.
local function setChosen(paintId: string, keepWheel: boolean?)
	chosenId = paintId
	local paint = VehicleStats.paint(paintId)
	if not keepWheel then
		local color: Color3? = if paint then paint.Color else nil
		if not paint then
			for part, was in originals do
				color = (part:GetAttribute("StockColor") or was.color) :: Color3
				break
			end
		end
		if color then
			local h, s, v = color:ToHSV()
			hue, sat, val = if s > 0 then h else hue, s, v
		end
	end
	preview(paintId)
	refresh()
end
choose = function(paintId: string)
	if not busy then
		setChosen(paintId)
	end
end

apply = UIKit.button(buttons, "Paint it", UDim2.fromOffset(196, 46), function()
	local model = truck
	if busy or not model then
		return
	end
	if not ownsPaint and chosenId ~= VehicleConfig.StockPaint then
		if VehicleConfig.PaintGamepassId == 0 then
			UIKit.toast("The paint pass isn't on sale yet.")
		else
			MarketplaceService:PromptGamePassPurchase(player, VehicleConfig.PaintGamepassId)
		end
		return
	end
	busy = true
	refresh()
	local wanted = chosenId
	local ok, result = pcall(function()
		return (remotes:WaitForChild("SetPaint") :: RemoteFunction):InvokeServer(model:GetAttribute("VehicleId"), wanted)
	end)
	busy = false
	if ok and result and result.Ok then
		if truck == model then
			savedId = wanted
		end
		UIKit.toast("Fresh paint applied!", "Green")
	else
		local reason = if ok and result then result.Reason else nil
		if reason == "NeedsGamepass" then
			ownsPaint = false
		end
		UIKit.toast(MESSAGES[reason] or "That didn't work. Try again.", "Red")
	end
	if truck then
		refresh()
	end
end)
apply.Name = "Apply"
apply.Position = UDim2.fromOffset(104, 0)

for i, paint in VehicleConfig.Paints do
	local pick = new("TextButton", picks, { Name = paint.Id, Text = "", LayoutOrder = i, BackgroundTransparency = 0, BackgroundColor3 = paint.Color })
	UIKit.corner(pick, 12)
	pickEdges[paint.Id] = UIKit.edge(pick, 0)
	UIKit.pressable(pick, nil, nil, function()
		choose(paint.Id)
	end)
end

-- Dragging -----------------------------------------------------------------------
local function draggable(area: GuiObject, moved: (number, number) -> ())
	local held: InputObject? = nil
	local function update(input: InputObject)
		if busy then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y) - area.AbsolutePosition
		moved(math.clamp(at.X / area.AbsoluteSize.X, 0, 1), math.clamp(at.Y / area.AbsoluteSize.Y, 0, 1))
		setChosen("#" .. Color3.fromHSV(hue, sat, val):ToHex():upper(), true)
	end
	area.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			held = input
			update(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if held and gui.Enabled then
			if input == held or (held.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				update(input)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == held then
			held = nil
		end
	end)
end
draggable(square, function(x, y)
	sat, val = x, 1 - y
end)
draggable(hueBar, function(x)
	hue = math.min(x, 0.999)
end)

hexBox.FocusLost:Connect(function()
	local digits = hexBox.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
	if digits and not busy then
		setChosen("#" .. digits:upper())
	else
		refresh()
	end
end)

UIKit.fit(function(scale: number, _w: number, h: number)
	panelScale.Scale = scale
	local side = math.clamp(h * 0.95 - 334, 60, 170)
	square.Size = UDim2.fromOffset(300, side)
	hueBar.Position = UDim2.fromOffset(20, 164 + side + 14)
	hueBar.Size = UDim2.fromOffset(300, 22)
	hexRow.Position = UDim2.fromOffset(20, 164 + side + 50)
	buttons.Position = UDim2.fromOffset(20, 164 + side + 104)
	panel.Size = UDim2.fromOffset(WIDTH, 164 + side + 170)
end, gui)

-- Opening and closing --------------------------------------------------------------
local prompts: { [Model]: ProximityPrompt } = {}

close = function()
	local model = truck
	if not model then
		return
	end
	if model.Parent then
		preview(savedId)
	end
	truck = nil
	originals = {}
	gui.Enabled = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
		GuiService.SelectedObject = nil
	end
	if prompts[model] then
		prompts[model].Enabled = true
	end
end

local function useGarage(garage: any)
	if type(garage) == "table" then
		ownsPaint = garage.OwnsPaint == true
		if truck then
			refresh()
		end
	end
end

local function open(model: Model)
	if truck == model or model:GetAttribute("OwnerUserId") ~= player.UserId then
		return
	end
	close()
	truck = model
	busy = false
	savedId = model:GetAttribute("PaintId") or VehicleConfig.StockPaint
	local info = VehicleConfig.Vehicles[model:GetAttribute("VehicleId") :: any]
	truckName.Text = if info then info.DisplayName else ""
	remember(model)
	setChosen(savedId)
	gui.Enabled = true
	if prompts[model] then
		prompts[model].Enabled = false
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = picks:FindFirstChildOfClass("TextButton")
	end
	useGarage((remotes:WaitForChild("GetGarage") :: RemoteFunction):InvokeServer())
end

UIKit.pressable(closeButton, "Pill", "Tile", close)
UserInputService.InputBegan:Connect(function(input)
	if gui.Enabled and input.KeyCode == Enum.KeyCode.ButtonB then
		close()
	end
end);
-- Fires after a purchase too, so the button turns into "Paint it" by itself.
(remotes:WaitForChild("GarageChanged") :: RemoteEvent).OnClientEvent:Connect(useGarage)

local openEvent = new("BindableEvent", shared, { Name = "OpenPaint" })
openEvent.Event:Connect(open)

-- A second prompt, near the back of your own trucks only.
local function added(model: Instance)
	if not model:IsA("Model") or model:GetAttribute("OwnerUserId") ~= player.UserId then
		return
	end
	local chassis = model:WaitForChild("Chassis", 10)
	if not chassis or not chassis:IsA("BasePart") or prompts[model] then
		return
	end
	local at = new("Attachment", chassis, { Name = "PaintPrompt", Position = Vector3.new(-chassis.Size.X / 2 - 1.5, 2, chassis.Size.Z / 2) })
	local prompt = new("ProximityPrompt", at, {
		ActionText = "Paint",
		ObjectText = "",
		KeyboardKeyCode = Enum.KeyCode.P,
		GamepadKeyCode = Enum.KeyCode.ButtonY,
		MaxActivationDistance = 8,
		RequiresLineOfSight = false,
	})
	prompts[model] = prompt
	prompt.Triggered:Connect(function()
		open(model)
	end)
end
CollectionService:GetInstanceAddedSignal("TimberVehicle"):Connect(added)
CollectionService:GetInstanceRemovedSignal("TimberVehicle"):Connect(function(model)
	if model == truck then
		close()
	end
	prompts[model :: Model] = nil
end)
for _, model in CollectionService:GetTagged("TimberVehicle") do
	task.spawn(added, model)
end

local since = 0
RunService.Heartbeat:Connect(function(dt)
	since += dt
	if since < 0.5 then
		return
	end
	since = 0
	local model, character = truck, player.Character
	if model and (not character or (character:GetPivot().Position - model:GetPivot().Position).Magnitude > CLOSE_DISTANCE) then
		close()
	end
end)
