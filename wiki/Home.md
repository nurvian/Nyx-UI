# Nyx UI Wiki

Welcome to the documentation for **Nyx UI (`v1.0.0`)**, a lightweight modular glass UI library for Roblox built in pure Luau and bundled into standalone zero-dependency scripts.

<p align="center">
  <img src="https://raw.githubusercontent.com/nurvian/Nyx-UI/main/assets/preview/home.jpg" alt="Nyx UI Main Window" width="760" />
</p>

## Quick Loadstring

```lua
local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/main/dist/NyxUI.min.lua"))()
```

Or pin release `v1.0.0`:

```lua
local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/nurvian/Nyx-UI/v1.0.0/dist/NyxUI.min.lua"))()
```

---

## Documentation Pages

- **[[Getting Started|Getting-Started]]**: Installation (standalone `HttpGet` and Roblox Studio `ModuleScript`), window bootstrap, and `Nyx:Init()` lifecycle.
- **[[Window & Layout|Window-and-Layout]]**: `Nyx:CreateWindow` options, TopBar icon & minimize modes (`Pill` / `Logo`), tabs, sections, and the Anti-Scroll Section Pill Bar.
- **[[Components|Components]]**: Detailed reference for all 11 components (`Toggle`, `Button`, `Slider`, `Segmented`, `Dropdown`, `Input`, `Keybind`, `Colorpicker`, `Paragraph`, `Label`, `Divider`) and shared element methods (`:Get`, `:Set`, `:Lock`, `:Highlight`).
- **[[Dynamic 3D Key System|Key-System]]**: Provider-agnostic `KeySystem` setup, concave 3D panels, subtle background blur, player character viewport, `SaveKey` auto-verify, and custom Get Key provider cards.
- **[[Overlays & HUD|Overlays-and-HUD]]**: Notifications (`Notify`), modal `Dialog`, `Watermark`, floating `KeybindHUD`, `SearchPalette` (`Ctrl+K`), tooltips, and built-in `AddSettingsTab`.
- **[[Themes & Icons|Themes-and-Icons]]**: Built-in themes (`Obsidian`, `Amethyst`, `Frost`, `Crimson`, `Emerald`, `Daylight`), `CustomAccent`, custom palettes, and hybrid Lucide / asset icons.
- **[[Config & Sharing|Config-and-Sharing]]**: Saving flags to JSON, exporting/importing `NYX1:` share codes, per-`PlaceId` vs `Global` auto-load, and Studio virtual filesystem behavior.

---

## Links

- **GitHub Repository:** [nurvian/Nyx-UI](https://github.com/nurvian/Nyx-UI)
- **Full Showcase Script:** [examples/showcase.lua](https://github.com/nurvian/Nyx-UI/blob/main/examples/showcase.lua)
- **Latest Release:** [v1.0.0](https://github.com/nurvian/Nyx-UI/releases/tag/v1.0.0)
