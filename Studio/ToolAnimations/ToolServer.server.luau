--!strict
-- Builds the Tool objects from ReplicatedStorage.ToolModels and keeps each tool
-- on the character: axes and the chainsaw on the back, saws on the waist, or in the hand.
-- The model never disappears; one Motor6D moves it between the body and the hand.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterPack = game:GetService("StarterPack")

local Config = require(ReplicatedStorage:WaitForChild("ToolConfig")) :: any
local Sequencer = require(ReplicatedStorage:WaitForChild("ToolSequencer")) :: any
local Models = ReplicatedStorage:WaitForChild("ToolModels")

local STARTERS = { "Twig Axe", "Scrap Saw" }
local HAND = CFrame.new(0, -0.1578, 0) * CFrame.fromMatrix(Vector3.zero, Vector3.xAxis, Vector3.new(0, 0, -1), Vector3.new(0, 1, 0))

local tools = Instance.new("Folder")
tools.Name = "Tools"
tools.Parent = ServerStorage
for name, cfg in Config do
	if Models:FindFirstChild(cfg.Model) then
		local tool = Instance.new("Tool")
		tool.Name = name
		tool.ToolTip = name
		tool.RequiresHandle = false
		tool.CanBeDropped = false
		tool:SetAttribute("AnimatedTool", true)
		tool.Parent = tools
	end
end
for _, name in STARTERS do
	local tool = tools:FindFirstChild(name)
	if tool then tool:Clone().Parent = StarterPack end
end

local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local hand = character:WaitForChild("RightHand") :: BasePart
	local bodyPart = {
		Back = character:WaitForChild("UpperTorso") :: BasePart,
		Waist = character:WaitForChild("LowerTorso") :: BasePart,
		Belt = character:WaitForChild("LowerTorso") :: BasePart,
	}
	local backpack = player:WaitForChild("Backpack")
	local shown: { [string]: { name: string, joint: Motor6D, model: Model } } = {}
	local connections: { RBXScriptConnection } = {}

	local function stow(name: string)
		local cfg = Config[name]
		local entry = shown[cfg.Slot]
		if entry and entry.name == name then
			entry.joint.Part0 = bodyPart[cfg.Slot]
			entry.joint.C0 = cfg.Holster
		end
	end
	local function show(name: string)
		local cfg = Config[name]
		local entry = shown[cfg.Slot]
		if entry and entry.name == name then return end
		if entry then entry.model:Destroy() end
		local model = Models[cfg.Model]:Clone() :: Model
		local grip = model.PrimaryPart :: BasePart
		model.Name = "Carried" .. cfg.Slot
		local joint = Instance.new("Motor6D")
		joint.Name = "ToolJoint"
		joint.Part1 = grip
		joint.Parent = grip
		shown[cfg.Slot] = { name = name, joint = joint, model = model }
		stow(name)
		model.Parent = character
	end

	local sequencer = Sequencer.new({
		equipStart = show,
		grab = function(name: string)
			local entry = shown[Config[name].Slot]
			if entry and entry.name == name then
				entry.joint.Part0 = hand
				entry.joint.C0 = HAND
			end
		end,
		stow = stow,
	})

	local function watch(item: Instance)
		if item:IsA("Tool") and Config[item.Name] then
			if not shown[Config[item.Name].Slot] then show(item.Name) end
		end
	end
	for _, item in backpack:GetChildren() do watch(item) end
	table.insert(connections, backpack.ChildAdded:Connect(watch))
	table.insert(connections, character.ChildAdded:Connect(function(item)
		if item:IsA("Tool") and Config[item.Name] then sequencer:setTarget(item.Name) end
	end))
	table.insert(connections, character.ChildRemoved:Connect(function(item)
		if item:IsA("Tool") and Config[item.Name] and not character:FindFirstChildOfClass("Tool") then
			sequencer:setTarget(nil)
		end
	end))
	-- both hands go on the wheel, so the tool goes back on the body
	table.insert(connections, humanoid.Seated:Connect(function(active, seat)
		if active and seat and seat:IsA("VehicleSeat") then humanoid:UnequipTools() end
	end))
	table.insert(connections, character.AncestryChanged:Connect(function(_, parent)
		if parent then return end
		sequencer:destroy()
		for _, c in connections do c:Disconnect() end
	end))
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(character) onCharacter(player, character) end)
	if player.Character then onCharacter(player, player.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do task.spawn(onPlayer, player) end
