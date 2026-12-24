-- UITheme.luau (ModuleScript, ReplicatedStorage)
-- TimberWorks UI design language — APPROVED by ekplayer Dec 23, 2026.
-- Reference: Assets/reference/ui/home-ui-approved-light.png
--            + home-ui-approved-dark.png (his screenshots).
-- EVERY UI in the game uses these colors, corners and styles.
-- Single source of truth: UI scripts must NOT hard-code colors.
-- Read them from UITheme.Get() and re-apply on UITheme.Changed.
-- Claude (final version): keep this module; replace the emoji icons
-- used in the prototype UI scripts with proper image assets.

local UITheme = {}

UITheme.Dark = {
	Name = "Dark",
	Window = Color3.fromRGB(13, 20, 32),
	Sidebar = Color3.fromRGB(17, 26, 41),
	Panel = Color3.fromRGB(10, 16, 27),
	Card = Color3.fromRGB(27, 37, 54),
	CardHover = Color3.fromRGB(34, 46, 66),
	Text = Color3.fromRGB(242, 245, 249),
	Muted = Color3.fromRGB(138, 148, 166),
	Accent = Color3.fromRGB(59, 130, 246),
	AccentText = Color3.fromRGB(96, 165, 250),
	SelectedNav = Color3.fromRGB(30, 58, 95),
	Track = Color3.fromRGB(42, 53, 72),
	Red = Color3.fromRGB(248, 113, 113),
	RedDark = Color3.fromRGB(239, 68, 68),
	Gold = Color3.fromRGB(232, 163, 61),
	Pill = Color3.fromRGB(27, 37, 54),
}

UITheme.Light = {
	Name = "Light",
	Window = Color3.fromRGB(232, 235, 239),
	Sidebar = Color3.fromRGB(244, 246, 248),
	Panel = Color3.fromRGB(226, 230, 235),
	Card = Color3.fromRGB(255, 255, 255),
	CardHover = Color3.fromRGB(240, 243, 247),
	Text = Color3.fromRGB(26, 34, 51),
	Muted = Color3.fromRGB(107, 118, 134),
	Accent = Color3.fromRGB(59, 130, 246),
	AccentText = Color3.fromRGB(37, 99, 235),
	SelectedNav = Color3.fromRGB(219, 234, 254),
	Track = Color3.fromRGB(214, 219, 226),
	Red = Color3.fromRGB(220, 38, 38),
	RedDark = Color3.fromRGB(185, 28, 28),
	Gold = Color3.fromRGB(202, 138, 4),
	Pill = Color3.fromRGB(255, 255, 255),
}

-- Default: Dark (ekplayer's second screenshot; toggle in Settings switches all UIs).
UITheme.Current = "Dark"

-- FIX Dec 23 ~8:33pm: Changed must be connectable. The BindableEvent itself
-- has no :Connect — only its .Event signal does. Keep the event internal,
-- expose .Event as Changed, and have Set fire the internal event.
local changedEvent = Instance.new("BindableEvent")
UITheme.Changed = changedEvent.Event

function UITheme.Get()
	return UITheme[UITheme.Current]
end

function UITheme.Set(name)
	if name ~= "Dark" and name ~= "Light" then
		return
	end
	UITheme.Current = name
	changedEvent:Fire(name)
end

function UITheme.Toggle()
	UITheme.Set(UITheme.Current == "Dark" and "Light" or "Dark")
end

return UITheme
