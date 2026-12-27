# Components

Every interactive component belongs to a `Section` and exposes a common handle API on top of component-specific methods.

<p align="center">
  <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/components.jpg" alt="Nyx UI Components Preview" width="760" />
</p>

---

## Shared Element Handle API

All interactive elements returned by `Section:Add...()` support:

| Method | Description |
| :--- | :--- |
| `:Get()` | Returns the current value/state. |
| `:Set(value, silent?)` | Updates the component (`silent = true` skips firing `Callback`). |
| `:OnChanged(fn)` | Registers an additional listener called whenever the value changes. |
| `:SetTitle(text)` | Updates the title text at runtime. |
| `:SetDesc(text)` | Updates the subtitle/description text at runtime. |
| `:SetVisible(bool)` | Shows or hides the component row cleanly. |
| `:Lock(reason?)` | Blocks interaction and overlays a dim veil with optional reason text (`"Locked"` default). |
| `:Unlock()` | Restores interaction and removes the lock overlay. |
| `:Highlight()` | Pulses the element border with the active theme accent (also triggered by Search Palette jumps). |

> Setting `Flag = "UniqueKey"` and `Save = true` (default `true` when `Flag` is given) registers the control into `Nyx.Flags["UniqueKey"]` for config save/load and `NYX1:` sharing.

---

## 1. Toggle

```lua
local flyToggle = Section:AddToggle({
    Title = "Ambient Lighting",
    Desc = "Smooth tactile switch animation",
    Default = true,
    Icon = "sun",
    Flag = "AmbientLighting",
    Save = true,
    Tooltip = "Optional hover tooltip",
    Callback = function(enabled)
        print("Enabled:", enabled)
    end,
})
```

---

## 2. Button (and `SubButton`)

Supports `"Default"`, `"Accent"`, and `"Danger"` variants plus an optional secondary `SubButton` pill on the right.

```lua
Section:AddButton({
    Title = "Quick Search Palette",
    Desc = "Jump to any control across all tabs",
    Icon = "search",
    Variant = "Default", -- "Default" | "Accent" | "Danger"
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
```

---

## 3. Slider

Supports pointer drag clamping and clicking the value badge to type an exact number.

```lua
local fovSlider = Section:AddSlider({
    Title = "Field of View",
    Desc = "Drag bar or click value badge to type",
    Min = 40,
    Max = 120,
    Default = 70,
    Increment = 1,
    Suffix = "deg", -- Alias: ValueName
    Flag = "CameraFOV",
    Save = true,
    Callback = function(val)
        if workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = val
        end
    end,
})
```

---

## 4. Segmented Control

*(Constructor aliases: `Section:AddSegmented`, `Section:AddSegment`)*

Single-row selector with an animated pill driven by `Spring`.

```lua
local profileSeg = Section:AddSegmented({
    Title = "Combat Profile",
    Desc = "Instant mode switcher",
    Options = { "Legit", "Balanced", "Rage" },
    Default = "Balanced",
    Flag = "CombatProfile",
    Save = true,
    Callback = function(choice)
        print("Selected:", choice)
    end,
})
```

---

## 5. Dropdown

Supports single select, multi-select (`Multi = true`), live search filtering (`Search = true`), `AllowNone`, and dynamic option replacement via `:Refresh()`.

```lua
local tagsDrop = Section:AddDropdown({
    Title = "Active Tags",
    Desc = "Multi-select with live search filter",
    Options = { "Minimal", "Glass", "Responsive", "Lucide", "Modular" },
    Default = { "Glass" }, -- Pass a single string when Multi = false
    Multi = true,
    Search = true,
    AllowNone = true,
    MaxVisible = 5,
    Flag = "SelectedTags",
    Callback = function(selected)
        -- Table when Multi = true; value or nil when Multi = false
    end,
})

tagsDrop:Refresh({ "New A", "New B", "New C" }, true) -- (newOptions, keepSelected?)
```

---

## 6. Input / Textbox

*(Constructor aliases: `Section:AddInput`, `Section:AddTextbox`)*

```lua
Section:AddInput({
    Title = "Workspace Label",
    Desc = "Displayed in the watermark pill",
    Default = "Nyx Project",
    Placeholder = "Enter title...",
    Numeric = false,
    MaxLength = 32,
    ClearOnFocus = false,
    Live = false, -- true fires Callback on every character typed; false fires on FocusLost
    Flag = "WorkspaceLabel",
    Callback = function(text, enterPressed)
        print("Label:", text)
    end,
})
```

---

## 7. Keybind / Bind

*(Constructor aliases: `Section:AddKeybind`, `Section:AddBind`)*

Click the keycap badge to bind a new `Enum.KeyCode` or `Enum.UserInputType` (when `AllowMouse = true`). Right-click the badge to cycle `Mode` (`Toggle` -> `Hold` -> `Always`).

```lua
local actionBind = Section:AddKeybind({
    Title = "Action Shortcut",
    Desc = "Click badge to bind | Right-click to cycle mode",
    Default = Enum.KeyCode.F,
    Mode = "Toggle", -- "Toggle" | "Hold" | "Always"
    AllowMouse = true,
    Flag = "ActionBind",
    Callback = function(activeState)
        print("Active state:", activeState)
    end,
    ChangedCallback = function(newKey)
        print("Rebound to:", newKey.Name)
    end,
})

local isOn = actionBind:GetState()
actionBind:SetMode("Hold")
```

Active keybinds also report into [[Nyx:CreateKeybindHUD|Overlays-and-HUD]].

---

## 8. Colorpicker

Interactive HSV square + Hue slider + Hex input + 6 quick color swatches.

```lua
Section:AddColorpicker({
    Title = "Highlight Color",
    Desc = "Pick with HSV square, Hue bar, or Hex code",
    Default = Color3.fromRGB(124, 92, 255),
    Flag = "HighlightColor",
    Callback = function(color3)
        print("Picked RGB:", color3.R, color3.G, color3.B)
    end,
})
```

---

## 9. Paragraph

RichText card supporting an optional square avatar/icon (`Image` or `Icon`) and inline action `Buttons`.

```lua
local infoPara = Section:AddParagraph({
    Title = "Welcome",
    Desc = "Supports <b>RichText</b>, optional avatar thumbnails, and inline buttons.",
    Image = "rbxassetid://87780127937276", -- Or rbxthumb://... / Lucide name
    ImageSize = 44,
    Buttons = {
        { Title = "Notify", Icon = "bell", Variant = "Accent", Callback = function() end },
        { Title = "Docs", Icon = "book-open", Variant = "Default", Callback = function() end },
    },
})

infoPara:SetTitle("Updated Heading")
infoPara:SetDesc("Updated body copy")
infoPara:SetImage("sparkles")
```

---

## 10. Label

```lua
local statusLbl = Section:AddLabel({
    Title = "Ready",
    Icon = "info",
    ColorToken = "TextMuted", -- Theme token name (Text, TextMuted, Accent, Success, Warning, Danger)
})
-- Shorthand also supported: Section:AddLabel("Plain label text")

statusLbl:Set("Synced", "Success")
```

---

## 11. Divider

```lua
Section:AddDivider()                 -- Thin 1px horizontal divider line
Section:AddDivider("Quick Settings") -- Labeled uppercase section divider
```

Next: [[Dynamic 3D Key System|Key-System]]
