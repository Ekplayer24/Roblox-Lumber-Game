-- UITheme (ModuleScript, ReplicatedStorage)
-- The one place UI colours live. Matches the approved dark and light screenshots:
--   Assets/reference/ui/home-ui-approved-dark.png
--   Assets/reference/ui/home-ui-approved-light.png
-- UI scripts never hard-code colours: use UIKit.bind(instance, property, key),
-- which also re-colours everything when the theme changes.

local UITheme = {}

UITheme.Dark = {
	Name = "Dark",
	Window = Color3.fromRGB(26, 32, 47),
	WindowShade = Color3.fromRGB(160, 158, 166), -- multiplied into the bottom of the window
	Backdrop = Color3.fromRGB(9, 11, 17),
	Sidebar = Color3.fromRGB(16, 20, 31),
	Panel = Color3.fromRGB(20, 24, 35),
	Card = Color3.fromRGB(27, 31, 44),
	CardHover = Color3.fromRGB(35, 40, 56),
	Tile = Color3.fromRGB(45, 50, 69),
	Edge = Color3.fromRGB(56, 64, 84),
	Text = Color3.fromRGB(242, 245, 249),
	Muted = Color3.fromRGB(142, 149, 173),
	Icon = Color3.fromRGB(180, 187, 215),
	Accent = Color3.fromRGB(59, 130, 246),
	AccentHover = Color3.fromRGB(82, 148, 250),
	AccentText = Color3.fromRGB(96, 165, 250),
	OnAccent = Color3.fromRGB(255, 255, 255),
	SelectedNav = Color3.fromRGB(31, 48, 78),
	Track = Color3.fromRGB(47, 52, 72),
	Red = Color3.fromRGB(248, 113, 113),
	RedDark = Color3.fromRGB(239, 68, 68),
	Gold = Color3.fromRGB(232, 163, 61),
	Green = Color3.fromRGB(74, 190, 128),
	Pill = Color3.fromRGB(38, 45, 63),
	Wood = Color3.fromRGB(196, 150, 98),
	WoodDim = Color3.fromRGB(44, 47, 60),
}

UITheme.Light = {
	Name = "Light",
	Window = Color3.fromRGB(226, 231, 240),
	WindowShade = Color3.fromRGB(226, 226, 230),
	Backdrop = Color3.fromRGB(214, 218, 226),
	Sidebar = Color3.fromRGB(230, 232, 240),
	Panel = Color3.fromRGB(217, 221, 231),
	Card = Color3.fromRGB(234, 237, 243),
	CardHover = Color3.fromRGB(244, 246, 250),
	Tile = Color3.fromRGB(216, 219, 228),
	Edge = Color3.fromRGB(246, 248, 252),
	Text = Color3.fromRGB(26, 30, 48),
	Muted = Color3.fromRGB(96, 103, 124),
	Icon = Color3.fromRGB(66, 74, 94),
	Accent = Color3.fromRGB(59, 130, 246),
	AccentHover = Color3.fromRGB(37, 110, 235),
	AccentText = Color3.fromRGB(37, 99, 235),
	OnAccent = Color3.fromRGB(255, 255, 255),
	SelectedNav = Color3.fromRGB(206, 221, 250),
	Track = Color3.fromRGB(203, 207, 218),
	Red = Color3.fromRGB(220, 38, 38),
	RedDark = Color3.fromRGB(185, 28, 28),
	Gold = Color3.fromRGB(176, 112, 8),
	Green = Color3.fromRGB(22, 130, 74),
	Pill = Color3.fromRGB(234, 238, 245),
	Wood = Color3.fromRGB(150, 104, 58),
	WoodDim = Color3.fromRGB(196, 200, 210),
}

UITheme.Current = "Dark"

local changed = Instance.new("BindableEvent")
UITheme.Changed = changed.Event

function UITheme.Get()
	return UITheme[UITheme.Current]
end

function UITheme.Set(name)
	if (name ~= "Dark" and name ~= "Light") or name == UITheme.Current then
		return
	end
	UITheme.Current = name
	changed:Fire(name)
end

function UITheme.Toggle()
	UITheme.Set(UITheme.Current == "Dark" and "Light" or "Dark")
end

return UITheme
