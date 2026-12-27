--!strict
-- Words and lists the UI shows. No prices or stats are decided here:
-- contract rewards are the proposed ones from Studio/DESIGN_NOTES.md.
local UIContent = {}

UIContent.Tagline = "Chop. Haul. Mill. Sell."

UIContent.Tips = {
	"Axes fell standing trees. Saws cut the logs on the ground.",
	"Click and hold a log to drag it into your truck bed.",
	"A full truck drives slower than an empty one.",
	"Tree prices move every hour. Check the price board on the bridge.",
	"Branches are only debris. The straight logs are what sells.",
	"When the cargo ship is full it sails, and everyone who helped gets paid.",
	"The sawmill is shared, so upgrades help the whole server.",
	"Some trees need a better axe before you can bring them down.",
}

-- Progress comes from player attributes: Skill_<Id>_Level, Skill_<Id>_XP, Skill_<Id>_Goal
UIContent.Skills = {
	{ Id = "Cutting", Name = "Cutting", Icon = "axe", Text = "Fell standing trees with your axe." },
	{ Id = "Sawing", Name = "Sawing", Icon = "saw", Text = "Cut fallen trees into logs with your saw." },
	{ Id = "Haulers", Name = "Haulers", Icon = "truck", Text = "Drive logs to the sawmill in your truck." },
	{ Id = "Scouts", Name = "Scouts", Icon = "compass", Text = "Explore the islands and discover new biomes." },
	{ Id = "Dispatchers", Name = "Dispatchers", Icon = "crate", Text = "Move crates to the cargo ship." },
}

-- Progress: Contract_<Id> (number). Collected: Contract_<Id>_Collected (boolean)
UIContent.Daily = {
	{ Id = "MorningShift", Level = "Easy", Color = "Green", Name = "Morning Shift", Task = "Chop down 5 trees", Goal = 5, Cash = 400, XP = 100 },
	{ Id = "FullLoad", Level = "Medium", Color = "Gold", Name = "Full Load", Task = "Deliver 3 crates to the cargo ship", Goal = 3, Cash = 1200, XP = 250 },
	{ Id = "BigTimber", Level = "Hard", Color = "Red", Name = "Big Timber", Task = "Chop down 1 Redwood", Goal = 1, Cash = 2500, XP = 500 },
}
UIContent.Weekly = {
	{ Id = "LumberBaron", Level = "Weekly", Color = "AccentText", Name = "Lumber Baron", Task = "Earn $25,000 from selling wood", Goal = 25000, Cash = 8000, XP = 2000 },
	{ Id = "ShipIt", Level = "Weekly", Color = "AccentText", Name = "Ship It", Task = "Deliver 25 crates to the cargo ship", Goal = 25, Cash = 6000, XP = 1500 },
	{ Id = "MasterLogger", Level = "Weekly", Color = "AccentText", Name = "Master Logger", Task = "Chop down 100 trees", Goal = 100, Cash = 5000, XP = 1500 },
}

-- Earned: Badge_<Id> (boolean)
UIContent.Badges = {
	{ Id = "FirstChop", Name = "First Chop", Icon = "axe", Text = "Chop down your first tree" },
	{ Id = "ShipIt", Name = "Dock Hand", Icon = "crate", Text = "Deliver 25 crates to the cargo ship" },
	{ Id = "TimberTycoon", Name = "Timber Tycoon", Icon = "truck", Text = "Earn $10,000 from selling wood" },
	{ Id = "ChaseTheRainbow", Name = "Chase the Rainbow", Icon = "award", Text = "Chop down the Rainbow Tree" },
}

-- Stored as player attributes: Setting_<Id>
UIContent.Settings = {
	{ Id = "ShowNametag", Name = "Show nametag", Text = "Other players see your tag", Default = true },
	{ Id = "LockDoors", Name = "Lock truck doors", Text = "Doors are locked when your truck spawns", Default = true },
	{ Id = "WoodAccess", Name = "Wood access", Text = "Who can move your wood", Options = { "Everyone", "Friends", "Only me" }, Default = "Everyone" },
}

return UIContent
