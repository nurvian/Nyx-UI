--[[
    Nyx UI v1.0.0 - Full Feature Showcase
    Works both in Roblox Studio (via ModuleScript) and Standalone (via HttpGet)
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Standalone remote loader (use NyxUI.min.lua for production, or pin /v1.0.0/ instead of /main/):
local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/main/dist/NyxUI.min.lua"))()

local NYX_LOGO = "rbxassetid://87780127937276" -- Generated Nyx emblem asset (also saved locally at assets/nyx-logo.png)

local Watermark = Nyx:CreateWatermark({
	Title = "Nyx UI v1.0",
	Icon = NYX_LOGO,
	ShowFPS = true,
	ShowPing = true,
	Visible = true,
})

local KeybindHUD = Nyx:CreateKeybindHUD({
	Title = "Active Keybinds",
	Visible = false,
})

local Window = Nyx:CreateWindow({
	Title = "Nyx Showcase",
	Subtitle = "Modern Glass Interface",
	Version = "v1.0",
	Icon = NYX_LOGO, -- Accepts Lucide name OR Roblox Asset ID ("rbxassetid://..." / number)
	-- MinimizeIcon = NYX_LOGO, -- Optional separate icon/asset just for minimized badge
	MinimizeMode = "Pill", -- "Pill" (logo + title + chevron) | "Logo" (floating logo badge only)
	Theme = "Obsidian",
	Acrylic = true,
	Opacity = 0.14,
	ToggleKey = Enum.KeyCode.RightControl,
	ConfigFolder = "NyxShowcase",
	Intro = false,
	-- Optional Dynamic 3D Key System (UI-only: plug in ANY external key provider or set Enabled = false to skip)
	KeySystem = {
		Enabled = true,
		Style = "3D",
		Blur = true,
		BlurSize = 4,
		Title = "Nyx Access",
		Subtitle = "Demo key: NYX-DEMO (set Enabled = false to skip)",
		Icon = NYX_LOGO,
		SaveKey = false, -- Checkbox auto-verifies saved key cleanly on startup when enabled
		OnVerify = function(key)
			task.wait(0.25) -- Simulates external HTTP provider check
			if key == "NYX-DEMO" then
				return true, "Welcome to Nyx Showcase!"
			end
			return false, "Invalid key. Use NYX-DEMO for demo."
		end,
		Providers = {
			{
				Title = "Platoboost",
				Desc = "24h Key - Fast checkpoint",
				Link = "https://gateway.platoboost.com/demo",
				Image = NYX_LOGO, -- Optional custom provider icon/asset
			},
			{
				Title = "Linkvertise",
				Desc = "24h Key - Text-only provider card",
				Link = "https://linkvertise.com/demo",
				-- Omit Image for a clean text-only provider card
			},
		},
	},
})

-- =====================================================================
-- TAB 1: HOME (2-Column Glass Overview)
-- =====================================================================
local HomeTab = Window:AddTab({
	Title = "Home",
	Icon = "home",
})

local WelcomeSec = HomeTab:AddSection({
	Title = "Workspace Overview",
	Icon = "info",
	Side = "Left",
})

WelcomeSec:AddParagraph({
	Title = "Welcome, " .. (LocalPlayer and LocalPlayer.DisplayName or "Developer"),
	Desc = "Built from scratch with layered <b>Nyx Glass</b> surfaces, auto section pill navigation, and hybrid Lucide icons.",
	Image = LocalPlayer and ("rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150") or "user",
	ImageSize = 44,
	Buttons = {
		{
			Title = "Show Toast",
			Icon = "bell",
			Variant = "Accent",
			Callback = function()
				Nyx:Notify({
					Title = "Nyx Notification",
					Content = "Glass toast with Lucide icons and live countdown bar.",
					Type = "Success",
					Duration = 6,
				})
			end,
		},
		{
			Title = "Open Modal",
			Icon = "sparkles",
			Variant = "Default",
			Callback = function()
				Nyx:Dialog({
					Title = "Nyx Glass Dialog",
					Content = "Centered modal overlay with spring scale animation and customizable actions.",
					Icon = "shield-check",
					Buttons = {
						{ Title = "Dismiss", Variant = "Ghost" },
						{
							Title = "Awesome",
							Variant = "Accent",
							Callback = function()
								Nyx:Notify({ Title = "Confirmed", Content = "Dialog action triggered!", Type = "Info", Duration = 2.5 })
							end,
						},
					},
				})
			end,
		},
	},
})

WelcomeSec:AddButton({
	Title = "Quick Search Palette",
	Desc = "Jump to any control across all tabs",
	Icon = "search",
	SubButton = {
		Title = "Ctrl+K",
		Callback = function()
			Window:OpenSearch()
		end,
	},
	Callback = function()
		Window:OpenSearch()
	end,
})

local StatusSec = HomeTab:AddSection({
	Title = "Quick Controls",
	Icon = "zap",
	Side = "Right",
})

StatusSec:AddLabel({
	Title = "Tip: Click any pill above to focus a single section with zero scrolling.",
	Icon = "sparkles",
	ColorToken = "TextMuted",
})

StatusSec:AddToggle({
	Title = "Show Watermark Pill",
	Desc = "Display live FPS and network ping pill",
	Default = true,
	Flag = "ShowWatermark",
	Callback = function(enabled)
		Watermark:SetVisible(enabled)
	end,
})

StatusSec:AddDivider("Quick Theme")

local QuickThemeDrop = StatusSec:AddDropdown({
	Title = "Active Palette",
	Options = Nyx.Theme.GetList(),
	Default = "Obsidian",
	AllowNone = false,
	Callback = function(themeName)
		if themeName and themeName ~= Nyx.Theme.CurrentName then
			Nyx.Theme.Set(themeName, true)
		end
	end,
})

Window.Janitor:Add(Nyx.Theme.Changed:Connect(function(themeName)
	if QuickThemeDrop:Get() ~= themeName then
		QuickThemeDrop:Set(themeName, true)
	end
end))

-- =====================================================================
-- TAB 2: COMPONENTS (4 Sections -> Auto Pill Bar + 2-Column Grid)
-- =====================================================================
local CompTab = Window:AddTab({
	Title = "Components",
	Icon = "sliders-horizontal",
})

local ToggleSec = CompTab:AddSection({
	Title = "Switches & Sliders",
	Icon = "sliders",
	Side = "Left",
})

ToggleSec:AddToggle({
	Title = "Ambient Lighting",
	Desc = "Smooth tactile switch animation",
	Default = true,
	Flag = "AmbientLighting",
	Callback = function(val)
		print("[Nyx] AmbientLighting:", val)
	end,
})

ToggleSec:AddSlider({
	Title = "Field of View",
	Desc = "Drag bar or click value badge to type",
	Min = 40,
	Max = 120,
	Default = 70,
	Increment = 1,
	Suffix = "deg",
	Flag = "CameraFOV",
	Callback = function(val)
		if workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = val
		end
	end,
})

ToggleSec:AddSlider({
	Title = "Time Scale",
	Min = 0.1,
	Max = 2.0,
	Default = 1.0,
	Increment = 0.1,
	Suffix = "x",
	Flag = "TimeScale",
})

local SelectSec = CompTab:AddSection({
	Title = "Selection & Input",
	Icon = "layers",
	Side = "Right",
})

SelectSec:AddSegmented({
	Title = "Combat Profile",
	Desc = "Spring-glided instant mode switcher",
	Options = { "Legit", "Balanced", "Rage" },
	Default = "Balanced",
	Flag = "CombatProfile",
	Callback = function(choice)
		print("[Nyx] Profile:", choice)
	end,
})

SelectSec:AddDropdown({
	Title = "Multi-Select Tags",
	Desc = "Includes live search & checkmark states",
	Options = { "Minimal", "Glass", "Responsive", "Lucide", "Modular", "Lightweight" },
	Default = { "Glass", "Lightweight" },
	Multi = true,
	Search = true,
	Flag = "SelectedTags",
	Callback = function(list)
		print("[Nyx] Tags:", table.concat(list, ", "))
	end,
})

SelectSec:AddInput({
	Title = "Workspace Label",
	Default = "Nyx Project",
	Placeholder = "Enter title...",
	Flag = "WorkspaceLabel",
	Callback = function(text)
		Watermark:SetTitle(text ~= "" and text or "Nyx UI v1.0")
	end,
})

local BindSec = CompTab:AddSection({
	Title = "Keybinds & Color",
	Icon = "palette",
	Side = "Left",
})

BindSec:AddKeybind({
	Title = "Action Shortcut",
	Desc = "Click badge to bind | Right-click to cycle mode",
	Default = Enum.KeyCode.F,
	Mode = "Toggle",
	Flag = "ActionBind",
	Callback = function(active)
		Nyx:Notify({
			Title = "Keybind Triggered",
			Content = "State: " .. (active and "Active" or "Inactive"),
			Type = "Info",
			Duration = 2,
		})
	end,
})

BindSec:AddColorpicker({
	Title = "Preview Swatch",
	Desc = "HSV canvas, Hue bar, Hex input & quick dots",
	Default = Color3.fromRGB(124, 92, 255),
	Flag = "PreviewColor",
})

local ActionsSec = CompTab:AddSection({
	Title = "Variants & States",
	Icon = "shield-check",
	Side = "Right",
})

ActionsSec:AddButton({
	Title = "Accent Action",
	Icon = "rocket",
	Variant = "Accent",
	Callback = function()
		Nyx:Notify({ Title = "Launched", Content = "Accent button triggered.", Type = "Success", Duration = 2.5 })
	end,
})

local LockedToggle = ActionsSec:AddToggle({
	Title = "Locked Feature Example",
	Desc = "Demonstrates :Lock() state overlay",
	Default = false,
})
LockedToggle:Lock("Locked Preview")

-- =====================================================================
-- TAB 3: SETTINGS (Built-in Theme Switcher & Config Manager)
-- =====================================================================
Window:AddSettingsTab({
	Title = "Settings",
	Icon = "settings",
	ThemeSwitcher = true,
	ConfigManager = true,
})

Nyx:Init()
