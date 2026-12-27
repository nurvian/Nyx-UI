<div align="center">

<img src="assets/nyx-logo.png" width="84" alt="Nyx UI Emblem" />

# Nyx UI

Lightweight modular glass UI library for Roblox written in Luau, bundled into zero-dependency standalone scripts.

[![Release](https://img.shields.io/badge/release-v1.0.0-7C5CFF?style=flat-square)](https://github.com/nurvian/Nyx-UI/releases/tag/v1.0.0)
[![License](https://img.shields.io/badge/license-MIT-34D399?style=flat-square)](LICENSE)
[![Modules](https://img.shields.io/badge/modules-31_Luau-38BDF8?style=flat-square)](src)
[![Minified Size](https://img.shields.io/badge/minified-240_KB-A78BFA?style=flat-square)](dist/NyxUI.min.lua)

[Features](#features) · [Preview](#preview) · [Quick Start](#quick-start) · [3D Key System](#dynamic-3d-key-system) · [Wiki Docs](https://github.com/nurvian/Nyx-UI/wiki) · [API Overview](#api-overview) · [Build](#building-from-source)

</div>

---

Nyx UI is built from scratch in modular Luau (`src/`) and compiled with zero external build dependencies into standalone scripts (`dist/NyxUI.lua` and `dist/NyxUI.min.lua`). It runs both standalone via `loadstring` + `HttpGet` and natively inside Roblox Studio (`PlayerGui` with an in-memory virtual filesystem fallback).

---

## Preview

<p align="center">
  <img src="assets/preview/home.jpg" alt="Nyx UI Main Window Preview" width="860" />
</p>

| Dynamic 3D Key Gate (Profile View) | Dynamic 3D Key Gate (Get Key Providers) |
| :---: | :---: |
| <img src="assets/preview/key3d-profile.jpg" alt="Dynamic 3D Key System Profile" width="420" /> | <img src="assets/preview/key3d-providers.jpg" alt="Dynamic 3D Key System Providers" width="420" /> |
| **Components & Segmented Control** | **Daylight Light Theme** |
| <img src="assets/preview/components.jpg" alt="Components and Segmented Control" width="420" /> | <img src="assets/preview/daylight.jpg" alt="Daylight Light Theme" width="420" /> |

<details>
<summary>More verified Roblox Studio previews (Keybind HUD, Logo-Only Minimize, Config Share)</summary>

<br />

| Active Keybinds HUD | Logo-Only Minimize Badge | NYX1 Config Share & Auto-Load |
| :---: | :---: | :---: |
| <img src="assets/preview/keybind-hud.jpg" alt="Keybind HUD" width="280" /> | <img src="assets/preview/minimized-logo.jpg" alt="Logo-Only Minimize Badge" width="280" /> | <img src="assets/preview/settings-share.jpg" alt="Config Share Code NYX1" width="280" /> |

</details>

---

## Features

- **Layered Nyx Glass UI:** Crisp shadow-free hierarchy using `WindowBg`, `SidebarBg`, `CardBg`, `ElementBg`, and `InputBg` tokens, `1px` `SpecularStroke` edges, frameless brand emblem support, and a 2-line diagonal (`-45 deg`) resize grip.
- **Analytical Spring Physics & Buffered `CanvasGroup` Fades:** Closed-form damped harmonic spring engine (`src/Core/Spring.luau`) clamped cleanly across 60 / 120 / 240+ FPS with `0%` idle CPU when settled. Window, minimize dock, tabs, dialogs, search palette, keybind HUD, and toasts use `+6px` buffered `CanvasGroup` wrappers so `1px` strokes never clip during open, minimize, restore, or tab transitions.
- **Anti-Scroll Section Pill Bar:** Tabs with 2 or more sections display a horizontal pill bar automatically. View sections in an adaptive 2-column grid (`All`) or click any pill to focus one section at 100% width without scrolling.
- **Optional Dynamic 3D Key System (`Enabled = true / false`):** Provider-agnostic UI gate with concave 3D panel wraparound (`Style = "3D"` or `"2D"`), subtle `Lighting.BlurEffect`, live local player 3D `ViewportFrame` (plus `rbxthumb` fallback), `Remember key for auto-verify` checkbox (calls your `OnVerify` handler cleanly on startup), close button, and Get Key provider cards supporting optional custom `Image` assets or clean text-only cards.
- **11 Interactive Components + Overlays:** `Toggle`, `Button` (with `SubButton`), `Slider`, `Segmented`, `Dropdown` (single/multi + search), `Input`, `Keybind`, `Colorpicker`, `Paragraph`, `Label`, and `Divider`, alongside `Notify`, `Dialog`, `SearchPalette` (`Ctrl+K`), `Watermark`, `KeybindHUD`, `Intro`, shared `Tooltip`, and `AddSettingsTab`.
- **6 Built-in Themes + Custom Accent:** `Obsidian`, `Amethyst`, `Frost`, `Crimson`, `Emerald`, and `Daylight` (light mode), plus live `CustomAccent` colorpicker overrides and runtime theme registration.
- **Config Persistence & `NYX1:` Share Codes:** Per-`PlaceId` and `Global` auto-load priority, JSON profile save/load, and pure-Luau `bit32` Base64 `NYX1:` share code export/import.
- **Hybrid Lucide Icons & Responsive Layout:** 136 embedded Lucide icon + alias asset entries for zero-delay offline rendering, custom `rbxassetid://` image support, automatic compact sidebar collapse, and `"Pill"` or `"Logo"` minimize modes.

---

## Quick Start

### 1. Standalone (`HttpGet` + `loadstring`)

```lua
-- Recommended minified production build (latest on main):
local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/main/dist/NyxUI.min.lua"))()

-- Or pin a specific release tag for stability:
-- local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/v1.0.0/dist/NyxUI.min.lua"))()

local Window = Nyx:CreateWindow({
    Title = "Nyx Showcase",
    Subtitle = "Modern Glass Interface",
    Version = "v1.0",
    Icon = "rbxassetid://87780127937276", -- Lucide name OR Roblox Asset ID
    MinimizeMode = "Pill", -- "Pill" | "Logo"
    Theme = "Obsidian",
    ToggleKey = Enum.KeyCode.RightControl,
    ConfigFolder = "NyxShowcase",
})

local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local General = MainTab:AddSection({ Title = "General", Icon = "sliders-horizontal" })

General:AddToggle({
    Title = "Auto Farm",
    Desc = "Enable automated action loop",
    Default = false,
    Flag = "AutoFarm",
    Save = true,
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})

General:AddSlider({
    Title = "Walk Speed",
    Min = 16,
    Max = 100,
    Default = 24,
    Increment = 1,
    Suffix = " studs/s",
    Flag = "WalkSpeed",
    Save = true,
    Callback = function(value)
        print("Speed:", value)
    end,
})

Window:AddSettingsTab()
Nyx:Init()
```

### 2. Roblox Studio (`ModuleScript`)

1. Create a `ModuleScript` named `NyxUI` inside `ReplicatedStorage` and paste [dist/NyxUI.lua](dist/NyxUI.lua).
2. Create a `LocalScript` inside `StarterPlayer.StarterPlayerScripts` and require it:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Nyx = require(ReplicatedStorage:WaitForChild("NyxUI"))
```

See [examples/showcase.lua](examples/showcase.lua) for a full demo script.

---

## Dynamic 3D Key System

Nyx UI ships the UI layer only so you can plug in your own verification endpoint (`OnVerify`) or toggle it off anytime with `Enabled = false`:

```lua
KeySystem = {
    Enabled = true, -- Set false to skip directly into the main window
    Style = "3D",   -- "3D" (concave spatial cards) | "2D"
    Blur = true,
    BlurSize = 4,
    Title = "Nyx Access",
    Subtitle = "Enter your access key to continue",
    Icon = "rbxassetid://87780127937276",
    SaveKey = false, -- When checked, auto-runs OnVerify with saved key on startup
    OnVerify = function(key)
        -- Connect Platoboost, Linkvertise API, custom backend, etc.
        return key == "NYX-DEMO", "Invalid key!"
    end,
    Providers = {
        {
            Title = "Platoboost",
            Desc = "24h Key - Fast checkpoint",
            Link = "https://gateway.platoboost.com/demo",
            Image = "rbxassetid://87780127937276", -- Optional icon or asset ID
        },
        {
            Title = "Linkvertise",
            Desc = "24h Key - Text-only provider card",
            Link = "https://linkvertise.com/demo",
            -- Omit Image for a clean text-only provider card
        },
    },
}
```

---

## Wiki Documentation

Full component guides, parameter tables, and code snippets live in the GitHub Wiki (and local `wiki/` folder):

| Guide | Covers | Link |
| :--- | :--- | :--- |
| **Home** | Overview, quick links, installation options | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki) · [Local](wiki/Home.md) |
| **Getting Started** | Standalone `HttpGet`, pinned tags, Studio `ModuleScript`, `Nyx:Init()` | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Getting-Started) · [Local](wiki/Getting-Started.md) |
| **Window & Layout** | `CreateWindow`, minimize modes, `Tab`, `Section`, pill navigation | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Window-and-Layout) · [Local](wiki/Window-and-Layout.md) |
| **Components** | All 11 components (`Toggle`, `Slider`, `Segmented`, `Dropdown`, etc.) | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Components) · [Local](wiki/Components.md) |
| **Dynamic 3D Key System** | 3D/2D gate, character viewport, provider cards, `OnVerify` | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Key-System) · [Local](wiki/Key-System.md) |
| **Overlays & HUD** | `Notify`, `Dialog`, `Watermark`, `KeybindHUD`, `SearchPalette`, Settings | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Overlays-and-HUD) · [Local](wiki/Overlays-and-HUD.md) |
| **Themes & Icons** | 6 presets, `CustomAccent`, custom palettes, Lucide + asset icons | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Themes-and-Icons) · [Local](wiki/Themes-and-Icons.md) |
| **Config & Sharing** | Flags, JSON configs, `NYX1:` share codes, per-`PlaceId` auto-load | [GitHub Wiki](https://github.com/nurvian/Nyx-UI/wiki/Config-and-Sharing) · [Local](wiki/Config-and-Sharing.md) |

---

## API Overview

| Scope | Key Methods & Properties |
| :--- | :--- |
| **Root (`Nyx`)** | `Version`, `Flags`, `CreateWindow` (`MakeWindow`), `ShowKeySystem`, `Notify` (`MakeNotification`), `Dialog`, `CreateWatermark`, `CreateKeybindHUD`, `GetKeybindHUD`, `Init`, `Destroy` |
| **Window** | `AddTab`, `SelectTab`, `SetSidebarCollapsed`, `Minimize`, `Restore`, `Toggle`, `SetTitle`, `SetIcon`, `SetMinimizeIcon`, `SetMinimizeMode`, `SetOpacity`, `OpenSearch`, `AddSettingsTab`, `Destroy` |
| **Tab / Section** | `AddSection`, `SelectSectionFilter`, `SetCollapsed`, `AddToggle`, `AddButton`, `AddSlider`, `AddSegmented` (`AddSegment`), `AddDropdown`, `AddInput` (`AddTextbox`), `AddKeybind` (`AddBind`), `AddColorpicker`, `AddParagraph`, `AddLabel`, `AddDivider` |
| **Themes (`Nyx.Theme`)** | `Presets`, `Set`, `SetAcrylic`, `SetCustomAccent`, `ClearCustomAccent`, `IsLight`, `Register`, `GetList`, `Get`, `Current` |
| **Icons (`Nyx.Icons`)** | `SetSource`, `Register`, `IsAsset`, `Resolve`, `Apply` |
| **Configs (`Nyx.Config`)** | `SetFolder`, `Save`, `Load`, `Delete`, `List`, `Export`, `ExportCode`, `DecodePayload`, `Import`, `ApplyPayload`, `SetAutoLoad`, `GetAutoLoad`, `ClearAutoLoad`, `SetPlaceAutoLoad`, `GetPlaceAutoLoad`, `ClearPlaceAutoLoad`, `LoadAutoLoad` |

---

## Building from Source

Requires **Node.js** (zero npm packages required):

```powershell
node scripts/build.mjs
```

Bundles all 31 Luau modules under `src/` in dependency order into:
- `dist/NyxUI.lua`: readable bundle (`10,535` lines / `283.82 KB`)
- `dist/NyxUI.min.lua`: minified production bundle (`5,843` lines / `239.83 KB`)

<details>
<summary>Project Structure (31 Modules + Assets + Wiki)</summary>

```text
.
├── assets/
│   ├── nyx-logo.png
│   └── preview/
│       ├── components.jpg
│       ├── daylight.jpg
│       ├── home.jpg
│       ├── key3d-profile.jpg
│       ├── key3d-providers.jpg
│       ├── keybind-hud.jpg
│       ├── minimized-logo.jpg
│       └── settings-share.jpg
├── dist/
│   ├── NyxUI.lua
│   └── NyxUI.min.lua
├── examples/
│   └── showcase.lua
├── scripts/
│   ├── build.mjs
│   └── push-wiki.ps1
├── src/
│   ├── Core/
│   │   ├── Config.luau
│   │   ├── Creator.luau
│   │   ├── Env.luau
│   │   ├── Icons.luau
│   │   ├── Janitor.luau
│   │   ├── Signal.luau
│   │   ├── Spring.luau
│   │   └── Theme.luau
│   ├── Layout/
│   │   ├── Section.luau
│   │   ├── Tab.luau
│   │   └── Window.luau
│   ├── Components/
│   │   ├── BaseElement.luau
│   │   ├── Button.luau
│   │   ├── Colorpicker.luau
│   │   ├── Divider.luau
│   │   ├── Dropdown.luau
│   │   ├── Input.luau
│   │   ├── Keybind.luau
│   │   ├── Label.luau
│   │   ├── Paragraph.luau
│   │   ├── Segmented.luau
│   │   ├── Slider.luau
│   │   └── Toggle.luau
│   ├── Overlays/
│   │   ├── ConfigTab.luau
│   │   ├── Dialog.luau
│   │   ├── KeySystem.luau
│   │   ├── KeybindHUD.luau
│   │   ├── Notification.luau
│   │   ├── SearchPalette.luau
│   │   └── Watermark.luau
│   └── init.luau
├── wiki/
│   ├── _Footer.md
│   ├── _Sidebar.md
│   ├── Components.md
│   ├── Config-and-Sharing.md
│   ├── Getting-Started.md
│   ├── Home.md
│   ├── Key-System.md
│   ├── Overlays-and-HUD.md
│   ├── Themes-and-Icons.md
│   └── Window-and-Layout.md
├── .gitignore
├── LICENSE
└── README.md
```

</details>

---

## License

Released under the [MIT License](LICENSE).
