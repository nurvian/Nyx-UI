# Themes & Icons

Nyx UI updates colors across windows, components, overlays, and watermark pills dynamically through bound theme tokens (`Theme.Bind`).

<p align="center">
  <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/daylight.jpg" alt="Nyx UI Daylight Light Theme" width="760" />
</p>

---

## Built-in Themes (`Nyx.Theme.Presets`)

| Preset | Tone | Description |
| :--- | :--- | :--- |
| **`Obsidian`** *(default)* | Dark | Deep charcoal surfaces with violet (`#7C5CFF`) accent. |
| **`Amethyst`** | Dark | Plum tinted glass surfaces with soft lavender (`#B388FF`) accent. |
| **`Frost`** | Dark | Cool slate navy surfaces with sky cyan (`#38BDF8`) accent. |
| **`Crimson`** | Dark | Warm obsidian surfaces with rose-crimson (`#F43F5E`) accent. |
| **`Emerald`** | Dark | Deep forest-slate surfaces with emerald (`#10B981`) accent. |
| **`Daylight`** | Light | Porcelain/cool-white surfaces (`#F4F6FA`) with dark slate text (`#141824`) and violet accent (`#5B3DE0`). |

---

## Theme API (`Nyx.Theme`)

```lua
Nyx.Theme.Set("Daylight", true)                         -- (name, animated?)
Nyx.Theme.SetCustomAccent(Color3.fromRGB(16, 185, 129)) -- Live accent override over current theme
Nyx.Theme.ClearCustomAccent()                           -- Restore preset accent color
Nyx.Theme.SetAcrylic(true, 0.14)                        -- Toggle translucent alphas & opacity
local list = Nyx.Theme.GetList()                        -- Sorted array of preset names
local isLight = Nyx.Theme.IsLight("Daylight")         -- true
local accent = Nyx.Theme.Get("Accent")                  -- Active Color3 for any token
```

### Registering a Custom Theme

```lua
Nyx.Theme.Register("MidnightGold", {
    WindowBg = Color3.fromRGB(12, 12, 16),
    SidebarBg = Color3.fromRGB(16, 16, 22),
    CardBg = Color3.fromRGB(22, 22, 30),
    ElementBg = Color3.fromRGB(30, 30, 40),
    ElementHover = Color3.fromRGB(38, 38, 52),
    InputBg = Color3.fromRGB(14, 14, 20),
    Accent = Color3.fromRGB(245, 180, 50),
    AccentHover = Color3.fromRGB(255, 200, 80),
    AccentSoft = Color3.fromRGB(62, 48, 20),
    AccentText = Color3.fromRGB(20, 18, 12),
    Border = Color3.fromRGB(255, 245, 220),
    Divider = Color3.fromRGB(58, 54, 46),
    Text = Color3.fromRGB(248, 246, 240),
    TextMuted = Color3.fromRGB(175, 168, 152),
    TextDim = Color3.fromRGB(132, 126, 114),
    Success = Color3.fromRGB(52, 211, 153),
    Warning = Color3.fromRGB(251, 191, 36),
    Danger = Color3.fromRGB(244, 63, 94),
    DangerSoft = Color3.fromRGB(64, 24, 32),
})

Nyx.Theme.Set("MidnightGold", true)
```

*(Any omitted tokens fall back to `Obsidian` automatically.)*

---

## Hybrid Icons (`Nyx.Icons`)

Any `Icon` or `Image` field accepts:
1. **Lucide Icon Name** (`"home"`, `"sliders-horizontal"`, `"shield-check"`, etc.) matching `136` embedded icon & alias entries rendered locally with `0ms` latency. Missing names fall back automatically to a non-blocking remote Lucide pack fetch.
2. **Roblox Asset ID / Thumbnail**: `"rbxassetid://87780127937276"`, numeric asset ID `87780127937276`, or `"rbxthumb://..."`.

```lua
Nyx.Icons.Register("custom-logo", "rbxassetid://87780127937276")
Nyx.Icons.SetSource("https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua")
```

Next: [[Config & Sharing|Config-and-Sharing]]
