# Config & Sharing

Nyx UI automatically persists values for any element registered with `Flag = "..."` and `Save = true` (default when `Flag` is supplied).

<p align="center">
  <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/settings-share.jpg" alt="Nyx UI Config Manager and NYX1 Share Code" width="760" />
</p>

---

## Registering Flags

```lua
General:AddToggle({
    Title = "Auto Collect",
    Default = false,
    Flag = "AutoCollect", -- Registered globally under Nyx.Flags.AutoCollect
    Save = true,
})

print("Current state:", Nyx.Flags.AutoCollect:Get())
```

---

## `Nyx.Config` API

| Method | Description |
| :--- | :--- |
| `Nyx.Config.SetFolder(folder)` | Sets target config directory (`ConfigFolder` in `CreateWindow` sets this automatically). |
| `Nyx.Config.Save(name, flags?)` | Serializes flags (`boolean`, `number`, `string`, `table`, `Color3`, `EnumItem` KeyCodes) to `<folder>/<name>.json`. |
| `Nyx.Config.Load(name, flags?)` | Reads `<folder>/<name>.json` and updates every matching `Flag` silently (`false`) or triggering updates cleanly. |
| `Nyx.Config.Delete(name)` | Deletes a saved config profile file. |
| `Nyx.Config.List()` | Returns sorted array of saved profile names (excluding internal metadata files). |
| `Nyx.Config.Export(name)` | Exports raw JSON config string. |
| `Nyx.Config.ExportCode(nameOrFlags)` | Generates a compact single-line **`NYX1:`** Base64 share string directly shareable via Discord or chat. |
| `Nyx.Config.DecodePayload(str)` | Decodes either a `NYX1:...` string or raw JSON into a Lua table. |
| `Nyx.Config.Import(name, jsonCodeOrUrl)` | Imports from a `NYX1:...` string, raw JSON, or `https://...` URL and applies it. |
| `Nyx.Config.ApplyPayload(data, flags?)` | Applies an already-decoded config table to `Nyx.Flags`. |

---

## Per-Place & Global Auto-Load

Calling `Nyx:Init()` runs `Nyx.Config.LoadAutoLoad(Nyx.Flags)`, checking startup profiles in priority order:

1. **Place Auto-Load** (`_autoload_place_<PlaceId>.txt`): loads a game-specific profile first when playing that `game.PlaceId`.
2. **Global Auto-Load** (`_autoload.txt`): used when no Place-specific auto-load is set.

Programmatic helpers:
- `Nyx.Config.SetPlaceAutoLoad(name)` / `GetPlaceAutoLoad()` / `ClearPlaceAutoLoad()`
- `Nyx.Config.SetAutoLoad(name)` / `GetAutoLoad()` / `ClearAutoLoad()`

---

## Roblox Studio Virtual Filesystem Fallback

When running inside Roblox Studio (`RunService:IsStudio()`), where executor file functions (`writefile`, `readfile`, `listfiles`, `isfolder`) do not exist, `src/Core/Env.luau` automatically routes config reads/writes and KeySystem saved keys through an in-memory virtual filesystem so testing in Studio works without errors.

Back to: [[Home|Home]]
