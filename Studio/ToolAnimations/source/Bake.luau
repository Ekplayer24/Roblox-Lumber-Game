-- Rebuilds ReplicatedStorage.ToolAnimations from ToolClips.
-- Command bar: require(game.ServerStorage.AnimationSource.Bake:Clone())()
local RS = game:GetService("ReplicatedStorage")
local source = game:GetService("ServerStorage").AnimationSource
local function fresh(module)
	local c = module:Clone()
	c.Parent = module.Parent
	local ok, r = pcall(require, c)
	c:Destroy()
	assert(ok, r)
	return r
end
return function(only)
	local Builder = fresh(source.ToolAnimBuilder)
	local clips = fresh(source.ToolClips)(Builder, fresh(RS.ToolConfig))
	local root = RS:FindFirstChild("ToolAnimations") or Instance.new("Folder")
	root.Name = "ToolAnimations"
	root.Parent = RS
	local report = {}
	for model, list in clips do
		if not only or only == model then
			local old = root:FindFirstChild(model)
			if old then old:Destroy() end
			local folder = Instance.new("Folder")
			folder.Name = model
			for _, clip in list do
				table.insert(report, Builder.check(clip))
				for _, sequence in Builder.bake(clip) do sequence.Parent = folder end
			end
			folder.Parent = root
			task.wait()
		end
	end
	table.sort(report)
	return table.concat(report, "\n")
end
