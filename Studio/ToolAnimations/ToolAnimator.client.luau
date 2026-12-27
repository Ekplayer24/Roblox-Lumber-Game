--!strict
-- Plays the tool animations for the local player: equip, idle, swing / cut, unequip.
-- Axes: click to chop. Saws: hold to cut, let go to stop. Chainsaw: revs, then cuts while held.
-- Dynamite: tap to place it, hold to throw it.

local AnimationClipProvider = game:GetService("AnimationClipProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("ToolConfig")) :: any
local Sequencer = require(ReplicatedStorage:WaitForChild("ToolSequencer")) :: any
local Ids = require(ReplicatedStorage:WaitForChild("ToolAnimIds")) :: { [string]: string }
local Sequences = ReplicatedStorage:WaitForChild("ToolAnimations")
local player = Players.LocalPlayer
local HOLD_TO_THROW = 0.22 -- seconds

local animations: { [string]: Animation } = {}
local function getAnimation(model: string, clip: string): Animation?
	local key = model .. "_" .. clip
	if animations[key] then return animations[key] end
	local id = Ids[key]
	if not id and RunService:IsStudio() then
		-- not uploaded yet: play the KeyframeSequence straight from the place (Studio only)
		local folder = Sequences:FindFirstChild(model)
		local sequence = folder and folder:FindFirstChild(key)
		if sequence then id = AnimationClipProvider:RegisterAnimationClip(sequence :: any) end
	end
	if not id then return nil end
	local animation = Instance.new("Animation")
	animation.Name = key
	animation.AnimationId = id
	animations[key] = animation
	return animation
end

local function onCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local animator = humanoid:WaitForChild("Animator") :: Animator
	local tracks: { [string]: AnimationTrack } = {}
	local connections: { RBXScriptConnection } = {}
	local cutting = false
	local pressed: string? = nil -- dynamite held down, not yet placed or thrown

	local function track(name: string, clip: string): AnimationTrack?
		local model = Config[name].Model
		local key = model .. "_" .. clip
		if not tracks[key] then
			local animation = getAnimation(model, clip)
			if not animation then return nil end
			tracks[key] = animator:LoadAnimation(animation)
		end
		return tracks[key]
	end
	local function play(name: string, clip: string, fade: number)
		local t = track(name, clip)
		if t then t:Play(fade) end
		return t
	end
	local function stop(name: string, clip: string, fade: number)
		local t = track(name, clip)
		if t and t.IsPlaying then t:Stop(fade) end
	end

	local function stopCut(name: string)
		cutting = false
		for _, clip in { "Rev", "Cut", "Cut_Stance" } do stop(name, clip, 0.2) end
	end

	local sequencer = Sequencer.new({
		equipStart = function(name: string)
			play(name, "Equip", 0.05)
		end,
		grab = function(name: string)
			play(name, "Idle", 0.1)
		end,
		unequipStart = function(name: string)
			stopCut(name)
			stop(name, "Swing", 0.1)
			pressed = nil
			for _, clip in { "Swing_Stance", "Throw", "Throw_Stance", "Place", "Place_Stance" } do stop(name, clip, 0.1) end
			play(name, "Unequip", 0.1)
			stop(name, "Idle", 0.2)
		end,
	})

	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local function speed(): number
		return (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	end
	local function still(): boolean
		return humanoid.MoveDirection.Magnitude < 0.05 and speed() < 1.5 and humanoid.FloorMaterial ~= Enum.Material.Air
	end

	local function letGo(name: string, clip: string)
		pressed = nil
		if not sequencer:ready() or sequencer.holding ~= name then return end
		local motion = play(name, clip, 0.08)
		if not motion then return end
		play(name, clip .. "_Stance", 0.08)
		motion:GetMarkerReachedSignal("Release"):Once(function()
			local held = character:FindFirstChild("CarriedBelt")
			local grip = held and (held :: Model).PrimaryPart
			if grip then ReplicatedStorage.ReleaseDynamite:FireServer(clip == "Throw", grip.CFrame) end
		end)
	end
	local function press(name: string)
		for _, clip in { "Throw", "Place" } do
			local busy = track(name, clip)
			if busy and busy.IsPlaying then return end
		end
		pressed = name
		task.wait(HOLD_TO_THROW)
		if pressed == name then letGo(name, "Throw") end
	end

	local function use(name: string)
		if not sequencer:ready() or sequencer.holding ~= name then return end
		if Config[name].Kind == "Dynamite" then
			press(name)
			return
		end
		if Config[name].Kind == "Axe" then
			local swing = track(name, "Swing")
			if not swing or swing.IsPlaying then return end
			swing:Play(0.06)
			if still() then play(name, "Swing_Stance", 0.06) end
			return
		end
		if cutting then return end
		cutting = true
		if Config[name].Kind == "Chainsaw" then
			local rev = play(name, "Rev", 0.15)
			if rev then task.wait(rev.Length > 0 and rev.Length - 0.15 or 0.6) end
			if not cutting then return end
		end
		play(name, "Cut", 0.2)
		if still() then play(name, "Cut_Stance", 0.2) end
	end

	local wired: { [Instance]: boolean } = {}
	local function wire(tool: Tool)
		if wired[tool] then return end
		wired[tool] = true
		table.insert(connections, tool.Activated:Connect(function() use(tool.Name) end))
		table.insert(connections, tool.Deactivated:Connect(function()
			if pressed == tool.Name then letGo(tool.Name, "Place") end
			stopCut(tool.Name)
		end))
	end
	table.insert(connections, character.ChildAdded:Connect(function(item)
		if item:IsA("Tool") and Config[item.Name] then
			wire(item)
			sequencer:setTarget(item.Name)
		end
	end))
	table.insert(connections, character.ChildRemoved:Connect(function(item)
		if item:IsA("Tool") and Config[item.Name] and not character:FindFirstChildOfClass("Tool") then
			sequencer:setTarget(nil)
		end
	end))

	-- Legs are only posed while standing still; the carry pose sways faster on the move.
	table.insert(connections, RunService.PreAnimation:Connect(function()
		local name = sequencer.holding
		if not name then return end
		if not still() then
			stop(name, "Swing_Stance", 0.12)
			stop(name, "Cut_Stance", 0.12)
			stop(name, "Throw_Stance", 0.12)
			stop(name, "Place_Stance", 0.12)
		end
		local idle = track(name, "Idle")
		if idle and idle.IsPlaying then idle:AdjustSpeed(1 + 4 * math.min(speed() / 16, 1.5)) end
	end))
	table.insert(connections, character.AncestryChanged:Connect(function(_, parent)
		if parent then return end
		sequencer:destroy()
		for _, c in connections do c:Disconnect() end
	end))
end

player.CharacterAdded:Connect(onCharacter)
if player.Character then onCharacter(player.Character) end
