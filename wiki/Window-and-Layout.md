# Window & Layout

Nyx UI organizes your interface in three levels: **Window** -> **Tabs** -> **Sections**.

---

## `Nyx:CreateWindow(config)`

*(Alias: `Nyx:MakeWindow(config)`)*

```lua
local Window = Nyx:CreateWindow({
    Title = "Nyx Showcase",
    Subtitle = "Modern Glass Interface",
    Version = "v1.0",
    Icon = "rbxassetid://87780127937276", -- Lucide name or Roblox Asset ID (alias: Logo)
    IconTint = nil,                       -- nil = auto (tints Lucide icons, preserves asset colors)
    MinimizeIcon = nil,                   -- Optional separate Lucide icon or Asset ID when minimized
    MinimizeIconTint = nil,
    MinimizeMode = "Pill",                -- "Pill" (icon + title + chevron) | "Logo" (floating icon badge)
    Theme = "Obsidian",                   -- "Obsidian" | "Amethyst" | "Frost" | "Crimson" | "Emerald" | "Daylight"
    Acrylic = true,
    Opacity = 0.14,                       -- Background transparency offset (0 .. 0.5)
    BackgroundImage = nil,                -- Optional subtle texture/image behind window glass
    BackgroundImageTransparency = 0.85,
    Size = UDim2.fromOffset(760, 490),
    MinSize = Vector2.new(440, 300),
    MaxSize = Vector2.new(980, 720),
    ToggleKey = Enum.KeyCode.RightControl,
    ConfigFolder = "NyxUI_Configs",
    CompactSidebar = false,               -- Start with sidebar collapsed to icon rail (58px)
    Intro = false,                        -- Optional animated intro splash
    ConfirmClose = true,                  -- Show confirmation Dialog when clicking Close (X)
    KeySystem = nil,                      -- Optional table (see Dynamic 3D Key System guide)
})
```

### Window Options Reference

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Nyx UI"` | Main TopBar title (also shown in minimized pill). |
| `Subtitle` | `string` | `""` | Secondary caption below title. |
| `Version` | `string` | `""` | Compact muted inline version label beside title. |
| `Icon` / `Logo` | `string \| number` | `"sparkles"` | Frameless TopBar emblem (Lucide name or `rbxassetid://...`). |
| `IconTint` | `boolean?` | `nil` | Force tint (`true`), preserve original asset colors (`false`), or auto (`nil`). |
| `MinimizeMode` | `string` | `"Pill"` | `"Pill"` shows icon + title + chevron; `"Logo"` renders a compact circular badge (`46x46` desktop, `50x50` touch). Touch devices default to `"Logo"` automatically unless overridden. |
| `MinimizeIcon` | `string \| number?` | `nil` | Override icon/asset specifically for minimized state (`nil` uses `Icon`). |
| `Theme` | `string` | `"Obsidian"` | Active theme preset name. |
| `Acrylic` | `boolean` | `true` | Enables layered translucent surface alphas. |
| `Opacity` | `number` | `0.14` | Window glass base transparency offset (`0` to `0.5`). |
| `ToggleKey` | `Enum.KeyCode` | `RightControl` | Keybind that calls `Window:Toggle()`. |
| `ConfirmClose` | `boolean` | `true` | Prompts a confirmation modal on close button click. |
| `KeySystem` | `table?` | `nil` | Gates window reveal behind the Dynamic 3D / 2D Key System. |

---

## Window Methods

| Method | Description |
| :--- | :--- |
| `Window:AddTab(cfg)` | Adds a new navigation tab and returns the `Tab` object. |
| `Window:SelectTab(tab, instant?)` | Switches active tab with crossfade (`CanvasGroup`) or instantly. |
| `Window:SetSidebarCollapsed(bool)` | Expands (`172px`) or collapses (`58px`) the left sidebar rail. |
| `Window:Minimize()` / `Window:Restore()` / `Window:Toggle()` | Spring-animates between the full window and the minimized dock. |
| `Window:SetTitle(newTitle, newSubtitle?)` | Updates header and minimized pill text at runtime. |
| `Window:SetIcon(iconInput, tint?)` | Swaps main window emblem and default minimized icon. |
| `Window:SetMinimizeIcon(iconInput, tint?)` | Sets a separate icon/asset for minimized mode (`nil` resets to main `Icon`). |
| `Window:SetMinimizeMode(mode)` | Switches dynamically between `"Pill"` and `"Logo"`. |
| `Window:SetOpacity(alpha)` | Adjusts acrylic glass opacity live (`0` to `0.5`). |
| `Window:OpenSearch()` | Opens the global `Ctrl+K` Search Palette overlay. |
| `Window:AddSettingsTab(cfg?)` | Generates the built-in Settings & Config Manager tab. |
| `Window:Destroy(instant?)` | Fades out and unloads the window cleanly. |

---

## Tabs (`Window:AddTab`)

```lua
local CombatTab = Window:AddTab({
    Title = "Combat",    -- Alias: Name
    Icon = "crosshair",
    Accordion = false,   -- When true, expanding one section collapses sibling sections
})
```

### Anti-Scroll Section Pill Bar

When a tab has **2 or more sections**, Nyx UI automatically renders a scrollable **Section Pill Bar** above the content area:
- **`All` (default):** Displays sections in a balanced 2-column grid when content width is `>= 460px` (collapses cleanly to 1 column on narrow or mobile viewports).
- **Single Section Pill:** Clicking any section pill hides the other sections and expands that section to 100% width with zero scrolling.

You can control filters programmatically with `Tab:SelectSectionFilter(sectionOrAll, instant?)`. *(If you add components directly onto `Tab`, Nyx creates a direct section automatically.)*

---

## Sections (`Tab:AddSection`)

```lua
local AimSec = CombatTab:AddSection({
    Title = "Aiming", -- Alias: Name
    Icon = "target",
    Side = "Auto",    -- "Auto" | "Left" | "Right" (applies in 2-column All mode)
    Collapsed = false -- Alias: Folded
})

AimSec:SetCollapsed(true, false) -- (collapsed, instant?)
```

Each section header shows an element count pill (`CountPill`) and an animated chevron to fold or expand its body.

Next: [[Components|Components]]
