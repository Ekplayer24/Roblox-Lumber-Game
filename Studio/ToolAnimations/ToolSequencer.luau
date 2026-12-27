--!strict
-- Runs equip / unequip in order. If the player swaps tools, the old one is put
-- away first and then the new one is taken out. Server and client both use this.

local Config = require(script.Parent:WaitForChild("ToolConfig")) :: any

export type Callbacks = {
	equipStart: ((string) -> ())?,
	grab: ((string) -> ())?,
	equipped: ((string) -> ())?,
	unequipStart: ((string) -> ())?,
	stow: ((string) -> ())?,
}

local Sequencer = {}
Sequencer.__index = Sequencer

function Sequencer.new(callbacks: Callbacks)
	return setmetatable({ cb = callbacks, holding = nil :: string?, target = nil :: string?, running = false, alive = true }, Sequencer)
end

local function call(fn: ((string) -> ())?, name: string)
	if fn then fn(name) end
end

function Sequencer.setTarget(self: any, name: string?)
	self.target = name
	if self.running then return end
	self.running = true
	task.spawn(function()
		while self.alive and self.holding ~= self.target do
			local held = self.holding
			if held then
				local cfg = Config[held]
				call(self.cb.unequipStart, held)
				task.wait(cfg.StowTime)
				if not self.alive then break end
				call(self.cb.stow, held)
				task.wait(cfg.GrabTime * 0.6)
				self.holding = nil
			else
				local new = self.target :: string
				local cfg = Config[new]
				call(self.cb.equipStart, new)
				task.wait(cfg.GrabTime)
				if not self.alive then break end
				call(self.cb.grab, new)
				task.wait(cfg.StowTime)
				self.holding = new
				call(self.cb.equipped, new)
			end
		end
		self.running = false
	end)
end

-- True when the tool is fully in the hands and nothing is moving.
function Sequencer.ready(self: any): boolean
	return self.holding ~= nil and self.holding == self.target and not self.running
end

function Sequencer.destroy(self: any)
	self.alive = false
end

return Sequencer
