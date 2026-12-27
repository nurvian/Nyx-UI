# Getting Started

Nyx UI works in two environments without any code changes: **standalone executors** (`loadstring` + `HttpGet`) and **Roblox Studio** (`ModuleScript` in `ReplicatedStorage`).

---

## 1. Standalone Remote Loader

Load the minified bundle (`239.83 KB`) for smaller payload size, or `dist/NyxUI.lua` (`283.82 KB`) for readable debugging:

```lua
-- Latest on main branch
local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/main/dist/NyxUI.min.lua"))()

-- Pinned release tag (recommended if you want immutable version stability)
-- local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/v1.0.0/dist/NyxUI.min.lua"))()
```

---

## 2. Roblox Studio Local Setup

1. Create a `ModuleScript` named `NyxUI` inside `ReplicatedStorage`.
2. Paste the contents of [`dist/NyxUI.lua`](https://github.com/nurvian/Nyx-UI/blob/main/dist/NyxUI.lua) into `NyxUI`.
3. Create a `LocalScript` inside `StarterPlayer.StarterPlayerScripts`:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Nyx = require(ReplicatedStorage:WaitForChild("NyxUI"))
```

When running in Roblox Studio (`RunService:IsStudio()`), Nyx UI mounts cleanly inside `LocalPlayer.PlayerGui` and automatically falls back to an in-memory virtual filesystem for config save/load calls.

---

## 3. Minimal Script Structure

```lua
local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/main/dist/NyxUI.min.lua"))()

local Window = Nyx:CreateWindow({
    Title = "My Script Hub",
    Subtitle = "Nyx UI v1.0",
    Version = "v1.0",
    Icon = "rbxassetid://87780127937276",
    Theme = "Obsidian",
    ToggleKey = Enum.KeyCode.RightControl,
    ConfigFolder = "MyHubConfigs",
})

local HomeTab = Window:AddTab({ Title = "Home", Icon = "home" })
local MainSec = HomeTab:AddSection({ Title = "Player", Icon = "user" })

MainSec:AddToggle({
    Title = "Infinite Jump",
    Default = false,
    Flag = "InfJump",
    Save = true,
    Callback = function(state)
        print("Infinite Jump:", state)
    end,
})

-- Adds built-in Theme Switcher, Accent Picker, Interface toggles, and Config Manager tab
Window:AddSettingsTab()

-- Loads matching Place/Global autoload config and refreshes Nyx.Flags
Nyx:Init()
```

---

## 4. Cleanup & Lifecycle

- Call **`Nyx:Init()`** after registering all `Flag`-enabled controls so auto-loaded configs populate every toggle, slider, dropdown, and keybind on startup.
- Call **`Nyx:Destroy()`** (or **`Window:Destroy(instant?)`**) to tear down all GUIs, disconnect every signal/RenderStepped connection via `Janitor`, and close any active `KeySystem` 3D rig or `BlurEffect`.

Next: [[Window & Layout|Window-and-Layout]]
