local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Config = __require("Core/Config")

return function(Nyx, window, cfg)
	cfg = cfg or {}
	local tab = window:AddTab({
		Title = cfg.Title or "Settings",
		Icon = cfg.Icon or "settings",
	})

	if cfg.ThemeSwitcher ~= false then
		local appSec = tab:AddSection({
			Title = "Appearance",
			Icon = "palette",
			Side = "Left",
		})

		local themeDrop = appSec:AddDropdown({
			Title = "Theme Preset",
			Desc = "Switch color palette live",
			Options = Theme.GetList(),
			Default = Theme.CurrentName,
			AllowNone = false,
			Flag = "_NyxTheme",
			Callback = function(selected)
				if selected and selected ~= Theme.CurrentName then
					Theme.Set(selected, true)
				end
			end,
		})

		local syncingAccent = false
		local accentPicker = appSec:AddColorpicker({
			Title = "Custom Accent",
			Desc = "Override active theme accent",
			Default = Theme.Get("Accent"),
			Flag = "_NyxCustomAccent",
			Callback = function(col)
				if not syncingAccent and col then
					Theme.SetCustomAccent(col, true)
				end
			end,
		})

		appSec:AddButton({
			Title = "Reset Theme Accent",
			Icon = "refresh-cw",
			Callback = function()
				local nativeAccent = Theme.ClearCustomAccent(true)
				if accentPicker and nativeAccent then
					syncingAccent = true
					accentPicker:Set(nativeAccent, true)
					syncingAccent = false
				end
			end,
		})

		local acrylicToggle = appSec:AddToggle({
			Title = "Nyx Glass Mode",
			Desc = "Translucent surfaces & specular edges",
			Default = Theme.Acrylic,
			Flag = "_NyxAcrylic",
			Callback = function(enabled)
				Theme.SetAcrylic(enabled)
			end,
		})

		local opacitySlider = appSec:AddSlider({
			Title = "Glass Transparency",
			Min = 0,
			Max = 45,
			Default = math.round(Theme.Opacity * 100),
			Increment = 1,
			Suffix = "%",
			Flag = "_NyxOpacity",
			Callback = function(pct)
				Theme.SetAcrylic(Theme.Acrylic, pct / 100)
			end,
		})

		tab.Janitor:Add(Theme.Changed:Connect(function(newName)
			if themeDrop:Get() ~= newName then
				themeDrop:Set(newName, true)
			end
			if Theme.CustomAccent == nil and accentPicker then
				syncingAccent = true
				accentPicker:Set(Theme.Get("Accent"), true)
				syncingAccent = false
			end
		end))

		tab.Janitor:Add(Theme.AcrylicChanged:Connect(function(enabled, op)
			if acrylicToggle:Get() ~= enabled then
				acrylicToggle:Set(enabled, true)
			end
			local pct = math.round(op * 100)
			if opacitySlider:Get() ~= pct then
				opacitySlider:Set(pct, true)
			end
		end))

		appSec:AddToggle({
			Title = "Compact Sidebar",
			Desc = "Collapse sidebar into icon rail",
			Default = window.SidebarCollapsed,
			Callback = function(collapsed)
				window:SetSidebarCollapsed(collapsed)
			end,
		})
	end

	local ifaceSec = tab:AddSection({
		Title = "Interface",
		Icon = "sliders-horizontal",
		Side = "Left",
	})

	ifaceSec:AddKeybind({
		Title = "Toggle Window Key",
		Default = window.ToggleKey,
		AllowMouse = false,
		ShowInHUD = false,
		ChangedCallback = function(newKey)
			window.ToggleKey = newKey
		end,
	})

	ifaceSec:AddToggle({
		Title = "Keybind HUD",
		Desc = "Show floating active keybinds panel",
		Default = false,
		Flag = "_NyxKeybindHUD",
		Callback = function(visible)
			Nyx:GetKeybindHUD():SetVisible(visible)
		end,
	})

	ifaceSec:AddDropdown({
		Title = "Minimize Style",
		Desc = "Pill with title or Logo-only badge",
		Options = { "Pill", "Logo" },
		Default = window.MinimizeMode or "Pill",
		AllowNone = false,
		Flag = "_NyxMinimizeMode",
		Callback = function(mode)
			if mode then
				window:SetMinimizeMode(mode)
			end
		end,
	})

	ifaceSec:AddButton({
		Title = "Open Quick Search",
		Desc = "Or press Ctrl + K anytime",
		Icon = "search",
		Callback = function()
			window:OpenSearch()
		end,
	})

	ifaceSec:AddButton({
		Title = "Unload Nyx UI",
		Icon = "power",
		Variant = "Danger",
		Callback = function()
			Nyx:Dialog({
				Title = "Unload Nyx UI?",
				Content = "All windows and active connections will be destroyed cleanly.",
				Icon = "triangle-alert",
				Buttons = {
					{ Title = "Cancel", Variant = "Ghost" },
					{
						Title = "Unload",
						Variant = "Danger",
						Callback = function()
							Nyx:Destroy()
						end,
					},
				},
			})
		end,
	})

	if cfg.ConfigManager ~= false then
		local cfgSec = tab:AddSection({
			Title = "Config Manager",
			Icon = "save",
			Side = "Right",
		})

		local newName = "Default"
		local selectedCfg = nil
		local importPayload = ""
		local importName = "Imported"

		cfgSec:AddInput({
			Title = "Config Name",
			Default = "Default",
			Placeholder = "Enter profile name...",
			Live = true,
			Callback = function(val)
				newName = val
			end,
		})

		local cfgDropdown

		local function refreshConfigs()
			if cfgDropdown then
				cfgDropdown:Refresh(Config.List(), true)
			end
		end

		cfgSec:AddButton({
			Title = "Create / Save Config",
			Icon = "save",
			Variant = "Accent",
			Callback = function()
				local target = newName ~= "" and newName or "Default"
				local ok, err = Config.Save(target, Nyx.Flags)
				refreshConfigs()
				if ok then
					Nyx:Notify({ Title = "Config Saved", Content = "Saved profile '" .. target .. "'.", Type = "Success", Duration = 3 })
				else
					Nyx:Notify({ Title = "Save Failed", Content = tostring(err), Type = "Error", Duration = 3 })
				end
			end,
		})

		cfgDropdown = cfgSec:AddDropdown({
			Title = "Saved Profiles",
			Options = Config.List(),
			Search = true,
			Callback = function(val)
				selectedCfg = val
			end,
		})

		cfgSec:AddButton({
			Title = "Load Selected",
			Icon = "upload",
			Callback = function()
				if not selectedCfg or selectedCfg == "" then
					Nyx:Notify({ Title = "Select Config", Content = "Pick a profile from the dropdown first.", Type = "Warning", Duration = 2.5 })
					return
				end
				local ok, res = Config.Load(selectedCfg, Nyx.Flags)
				if ok then
					Nyx:Notify({ Title = "Config Loaded", Content = "Loaded '" .. selectedCfg .. "' (" .. tostring(res) .. " flags).", Type = "Success", Duration = 3 })
				else
					Nyx:Notify({ Title = "Load Failed", Content = tostring(res), Type = "Error", Duration = 3 })
				end
			end,
		})

		cfgSec:AddButton({
			Title = "Delete Selected",
			Icon = "trash-2",
			Variant = "Danger",
			Callback = function()
				if selectedCfg and selectedCfg ~= "" then
					Config.Delete(selectedCfg)
					selectedCfg = nil
					refreshConfigs()
					Nyx:Notify({ Title = "Deleted", Content = "Config profile removed.", Type = "Info", Duration = 2.5 })
				end
			end,
		})

		cfgSec:AddDivider("Auto-Load & Share")

		local autoLoadScope = "Place"
		local function getAutoLoadText()
			local placeCfg = Config.GetPlaceAutoLoad()
			local globalCfg = Config.GetAutoLoad()
			return string.format("Auto-Load | Place: %s | Global: %s", placeCfg or "None", globalCfg or "None")
		end

		local autoLoadLabel = cfgSec:AddLabel({
			Title = getAutoLoadText(),
			ColorToken = "TextDim",
		})

		local function refreshAutoLoadLabel()
			if autoLoadLabel and autoLoadLabel.Set then
				autoLoadLabel:Set(getAutoLoadText())
			end
		end

		cfgSec:AddSegmented({
			Title = "Auto-Load Scope",
			Options = { "Place", "Global" },
			Default = "Place",
			Callback = function(scope)
				autoLoadScope = scope
			end,
		})

		cfgSec:AddButton({
			Title = "Set Selected as Auto-Load",
			Icon = "pin",
			SubButton = {
				Title = "Clear",
				Callback = function()
					if autoLoadScope == "Place" then
						Config.ClearPlaceAutoLoad()
					else
						Config.ClearAutoLoad()
					end
					refreshAutoLoadLabel()
					Nyx:Notify({
						Title = "Auto-Load Cleared",
						Content = autoLoadScope .. " startup auto-load disabled.",
						Type = "Info",
						Duration = 2.5,
					})
				end,
			},
			Callback = function()
				local target = (selectedCfg and selectedCfg ~= "") and selectedCfg or (newName ~= "" and newName or "Default")
				if autoLoadScope == "Place" then
					Config.SetPlaceAutoLoad(target)
				else
					Config.SetAutoLoad(target)
				end
				refreshAutoLoadLabel()
				Nyx:Notify({
					Title = "Auto-Load Enabled",
					Content = "'" .. target .. "' set for " .. autoLoadScope .. " auto-load.",
					Type = "Success",
					Duration = 3,
				})
			end,
		})

		local importInput
		cfgSec:AddButton({
			Title = "Export Share Code",
			Desc = "Generate NYX1 share code (or current state)",
			Icon = "copy",
			Callback = function()
				local code
				if selectedCfg and selectedCfg ~= "" then
					code = Config.ExportCode(selectedCfg)
				end
				if not code then
					code = Config.ExportCode(Nyx.Flags)
				end
				if code then
					if importInput and importInput.Set then
						importInput:Set(code, true)
					end
					local copied = Env.CopyToClipboard(code)
					Nyx:Notify({
						Title = copied and "Share Code Copied" or "Share Code Ready",
						Content = copied and "NYX1 share code copied to clipboard." or "NYX1 code generated in the import field below.",
						Type = "Success",
						Duration = 3,
					})
				else
					Nyx:Notify({ Title = "Export Failed", Content = "No saved or active flags to export.", Type = "Warning", Duration = 2.5 })
				end
			end,
		})

		importInput = cfgSec:AddInput({
			Title = "Import Share Code / JSON",
			Placeholder = "Paste NYX1:..., JSON, or https://...",
			Live = true,
			Callback = function(v)
				importPayload = v
			end,
		})

		cfgSec:AddInput({
			Title = "Save Imported As",
			Default = "Imported",
			Live = true,
			Callback = function(v)
				importName = v
			end,
		})

		cfgSec:AddButton({
			Title = "Import Config",
			Icon = "download",
			Callback = function()
				local ok, err = Config.Import(importName ~= "" and importName or "Imported", importPayload)
				refreshConfigs()
				Nyx:Notify({
					Title = ok and "Imported" or "Import Error",
					Content = ok and ("Saved '" .. importName .. "' profile.") or tostring(err),
					Type = ok and "Success" or "Error",
					Duration = 3,
				})
			end,
		})
	end

	return tab
end
