# Overlays & HUD

Nyx UI provides lightweight glass overlays that share the same theme tokens, spring curves, and `+6px` buffered `CanvasGroup` transitions.

---

## 1. Notifications (`Nyx:Notify`)

*(Alias: `Nyx:MakeNotification(config)`)*

Stacks notifications at bottom-right with a live progress bar countdown and click-to-dismiss.

```lua
local toast = Nyx:Notify({
    Title = "Config Saved",
    Content = "Profile written successfully.",
    Type = "Success", -- "Info" | "Success" | "Warning" | "Error"
    Duration = 4,     -- Seconds before automatic dismiss
    Icon = "circle-check", -- Optional custom icon override
})

-- Dismiss programmatically anytime:
-- toast:Dismiss()
```

---

## 2. Modal Dialog (`Nyx:Dialog`)

Centered confirmation modal supporting default Yes/Cancel mode or custom action buttons:

```lua
local modal = Nyx:Dialog({
    Title = "Confirm Reset",
    Content = "Restore default toggle and slider values?",
    Icon = "triangle-alert",
    DismissOnBackdrop = true,
    Buttons = {
        { Title = "Cancel", Variant = "Ghost" },
        {
            Title = "Reset",
            Variant = "Danger", -- "Ghost" | "Accent" | "Danger"
            Callback = function()
                print("Confirmed!")
            end,
        },
    },
})

-- Shorthand confirm/cancel also works:
-- Nyx:Dialog({ Title = "Confirm", Content = "Proceed?", YesText = "Yes", NoText = "No", Callback = function() end })
-- modal:Close()
```

---

## 3. Floating Watermark (`Nyx:CreateWatermark`)

Draggable pill displaying your script title, emblem/Lucide icon, real-time FPS, and server ping.

```lua
local wm = Nyx:CreateWatermark({
    Title = "Nyx UI v1.0",
    Icon = "rbxassetid://87780127937276", -- Lucide name or Asset ID
    IconTint = nil,
    ShowFPS = true,
    ShowPing = true,
    Position = UDim2.new(1, -18, 0, 14),
    AnchorPoint = Vector2.new(1, 0),
    Visible = true,
})

wm:SetTitle("Nyx Hub")
wm:SetVisible(false)
-- wm:Destroy()
```

---

## 4. Active Keybinds HUD (`Nyx:CreateKeybindHUD`)

Draggable floating overlay listing every active registered Keybind (`Toggle`, `Hold`, `Always`), or `"No active keybinds"` when empty. Can also be toggled live inside `Window:AddSettingsTab()`.

<p align="center">
  <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/keybind-hud.jpg" alt="Nyx UI Floating Active Keybinds HUD" width="760" />
</p>

```lua
local hud = Nyx:CreateKeybindHUD({
    Title = "Active Keybinds",
    Position = UDim2.new(0, 18, 0, 72),
    AnchorPoint = Vector2.new(0, 0),
    Visible = true,
})

hud:SetVisible(false)
hud:SetTitle("Hotkeys")
hud:Refresh()
-- Also accessible globally via Nyx:GetKeybindHUD()
```

---

## 5. Quick Search Palette (`Ctrl+K`)

Press `Ctrl+K` (when no input box is focused), click the TopBar search trigger, or call `Window:OpenSearch()` to search every registered control across all tabs and jump directly to it with a border highlight pulse. Press `Escape` or click outside to close.

---

## 6. Tooltips

Pass `Tooltip = "Helper text"` on any component configuration to display a hover tooltip automatically anchored near the cursor.

---

## 7. Built-in Settings Tab (`Window:AddSettingsTab`)

Generates a full **Settings** tab containing Theme Presets, Custom Accent Colorpicker, Acrylic & Window Opacity controls, Minimize Mode (`Pill` / `Logo`), Sidebar & Interface toggles (`Watermark`, `Keybind HUD`), and the Config Manager (`Save`, `Load`, `Delete`, `Export Code`, `Import`, `Place Auto-Load`).

```lua
Window:AddSettingsTab({
    Title = "Settings",
    Icon = "settings",
    ThemeSwitcher = true,
    ConfigManager = true,
})
```

Next: [[Themes & Icons|Themes-and-Icons]]
