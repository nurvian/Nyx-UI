# Dynamic 3D Key System

Nyx UI includes an optional **provider-agnostic** Key System UI (`Enabled = true / false`). Nyx UI handles the interface, blur, local player 3D character showcase, Save Key checkbox, and Get Key provider cards, while you connect any external verification endpoint or key service inside `OnVerify`.

| Profile View (Default) | Get Key Providers View |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/key3d-profile.jpg" alt="Dynamic 3D Key System Profile View" width="400" /> | <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/key3d-providers.jpg" alt="Dynamic 3D Key System Providers View" width="400" /> |

---

## Architecture & Behavior

- **Panel 1 (Auth Card):** Frameless brand logo, `Title` / `Subtitle`, Close (`X`) button, Access Key input box, **Remember key for auto-verify** checkbox, error/success feedback line, `Verify Key` button, and `Get Key Providers` button *(automatically hidden if neither `Providers` nor `OnGetKey` is provided)*.
- **Panel 2 (Profile & Get Key Card):**
  - **Profile tab (default):** Live cloned 3D Roblox character inside `ViewportFrame` (automatically falls back to `rbxthumb://type=Avatar` if a character rig is unavailable), display name, `@username`, and status badge (`Locked` / `Verified`).
  - **Get Key tab:** Clean scrollable list of provider cards with one-click clipboard copy + feedback badge.
- **Spatial Framing & Blur:** In `Style = "3D"`, both panels angle inward into a concave cockpit arc (`_NyxKey3D_Rig` in `workspace` with mouse parallax). A light `BlurEffect` (`BlurSize = 4` default) softens the background while active and cleans up completely once unlocked or closed. Compact/touch viewports switch to `Style = "2D"` automatically.
- **Strict Auto-Verify Only:** Checking **Save Key** persists the last valid key locally and automatically passes it through your `OnVerify(savedKey)` function on startup. Saved keys never bypass verification.

---

## Window Integration Example

Pass `KeySystem` inside `Nyx:CreateWindow({ ... })`:

```lua
local Window = Nyx:CreateWindow({
    Title = "My Hub",
    Icon = "rbxassetid://87780127937276",
    KeySystem = {
        Enabled = true, -- Set false to skip directly into the main window
        Style = "3D",   -- "3D" | "2D"
        Blur = true,
        BlurSize = 4,   -- Clamped 2 .. 16 (subtle non-opaque blur)
        Title = "Nyx Access",
        Subtitle = "Enter your key to continue",
        Icon = "rbxassetid://87780127937276",
        Placeholder = "Paste your key here...",
        SaveKey = true,
        Folder = "MyHub_Keys",

        -- Connect ANY external key API or local whitelist here (async yields like HttpGet are supported):
        OnVerify = function(key)
            -- Example: Platoboost, Linkvertise webhook, Luarmor, or custom HTTP API
            task.wait(0.25)
            if key == "NYX-DEMO" then
                return true, "Access granted!"
            end
            return false, "Invalid key. Try again."
        end,

        OnClose = function()
            warn("User closed the key gate.")
        end,

        -- Supports custom image/icon cards OR clean text-only cards:
        Providers = {
            {
                Title = "Platoboost",
                Desc = "24h Key - Fast checkpoint",
                Link = "https://gateway.platoboost.com/your-id",
                Image = "rbxassetid://87780127937276", -- Optional custom icon or Roblox Asset ID
            },
            {
                Title = "Linkvertise",
                Desc = "24h Key - Standard link",
                Link = "https://linkvertise.com/your-id",
                -- Omit Image for a clean text-only card (no blank icon box)
            },
        },
    },
})
```

---

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Enabled` | `boolean` | `false` | Enables or disables the key gate (`true` holds window display until unlocked). |
| `Style` | `string` | `"3D"` | `"3D"` for concave dual world-space panels; `"2D"` for centered screen overlay. |
| `Blur` | `boolean` | `true` | Adds subtle `Lighting.BlurEffect` while active. |
| `BlurSize` | `number` | `4` | Blur intensity clamped to `2..16`. |
| `Title` | `string` | `"Nyx Access"` | Card header title. |
| `Subtitle` | `string` | `"Enter your access key to continue."` | Card header subtitle. |
| `Icon` | `string \| number` | `"key-round"` | Frameless brand emblem (Lucide name or `rbxassetid://`). |
| `Placeholder` | `string` | `"Paste your key here..."` | Key input placeholder text. |
| `SaveKey` | `boolean` | `true` | Initial state of the **Remember key for auto-verify** checkbox and startup auto-verify check. |
| `Folder` | `string` | `"NyxUI_Keys"` | Storage folder path (`Folder/_key.txt`). |
| `OnVerify` | `function(key)` | `nil` | Returns `(boolean, message?)`. Runs inside `pcall` in an async task; also accepts alias `Verify`. |
| `Keys` | `{string}?` | `nil` | Optional static whitelist table used when `OnVerify` is not supplied. |
| `OnClose` | `function()?` | `nil` | Fired when the user clicks the Close (`X`) button (also closes/unloads the pending window). |
| `OnGetKey` | `function()?` | `nil` | Optional hook fired when `Get Key Providers` / `Get Key` is clicked. |
| `Providers` | `{table}?` | `nil` | Array of `{ Title / Name, Desc / Subtitle, Link, Image / Icon, Callback }`. Single `Link` / `LinkTitle` / `LinkDesc` / `LinkImage` shorthand is also normalized automatically. |

---

## Standalone Usage (`Nyx:ShowKeySystem`)

You can also invoke the key gate manually outside `CreateWindow`:

```lua
Nyx:ShowKeySystem(keyConfig, function()
    print("Unlocked!")
end, function()
    print("Closed by user.")
end)
```

Next: [[Overlays & HUD|Overlays-and-HUD]]
