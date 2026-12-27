local Env = __require("Core/Env")
local Signal = __require("Core/Signal")

local TweenService = Env.Services.TweenService

local Theme = {
	CurrentName = "Obsidian",
	CustomAccent = nil,
	Acrylic = true,
	Opacity = 0.14,
	Changed = Signal.new(),
	AcrylicChanged = Signal.new(),
	_bindings = {},
}

Theme.Presets = {
	Obsidian = {
		WindowBg = Color3.fromRGB(11, 13, 18),
		SidebarBg = Color3.fromRGB(14, 16, 23),
		CardBg = Color3.fromRGB(18, 21, 30),
		ElementBg = Color3.fromRGB(24, 28, 40),
		ElementHover = Color3.fromRGB(32, 37, 52),
		InputBg = Color3.fromRGB(13, 15, 22),
		Accent = Color3.fromRGB(124, 92, 255),
		AccentHover = Color3.fromRGB(145, 118, 255),
		AccentSoft = Color3.fromRGB(38, 30, 74),
		AccentText = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(255, 255, 255),
		Divider = Color3.fromRGB(48, 54, 72),
		Text = Color3.fromRGB(244, 246, 252),
		TextMuted = Color3.fromRGB(160, 168, 188),
		TextDim = Color3.fromRGB(134, 142, 164),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(244, 63, 94),
		DangerSoft = Color3.fromRGB(58, 22, 32),
	},
	Amethyst = {
		WindowBg = Color3.fromRGB(14, 11, 22),
		SidebarBg = Color3.fromRGB(19, 15, 30),
		CardBg = Color3.fromRGB(25, 20, 40),
		ElementBg = Color3.fromRGB(33, 27, 52),
		ElementHover = Color3.fromRGB(43, 36, 66),
		InputBg = Color3.fromRGB(16, 12, 26),
		Accent = Color3.fromRGB(179, 136, 255),
		AccentHover = Color3.fromRGB(198, 164, 255),
		AccentSoft = Color3.fromRGB(54, 36, 88),
		AccentText = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(240, 232, 255),
		Divider = Color3.fromRGB(62, 50, 90),
		Text = Color3.fromRGB(248, 245, 255),
		TextMuted = Color3.fromRGB(178, 166, 206),
		TextDim = Color3.fromRGB(146, 134, 176),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(244, 63, 94),
		DangerSoft = Color3.fromRGB(62, 22, 38),
	},
	Frost = {
		WindowBg = Color3.fromRGB(10, 15, 22),
		SidebarBg = Color3.fromRGB(14, 21, 31),
		CardBg = Color3.fromRGB(19, 29, 43),
		ElementBg = Color3.fromRGB(26, 39, 57),
		ElementHover = Color3.fromRGB(34, 50, 72),
		InputBg = Color3.fromRGB(11, 17, 26),
		Accent = Color3.fromRGB(56, 189, 248),
		AccentHover = Color3.fromRGB(96, 206, 255),
		AccentSoft = Color3.fromRGB(20, 56, 82),
		AccentText = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(224, 244, 255),
		Divider = Color3.fromRGB(45, 65, 92),
		Text = Color3.fromRGB(240, 248, 255),
		TextMuted = Color3.fromRGB(156, 182, 208),
		TextDim = Color3.fromRGB(126, 154, 180),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(244, 63, 94),
		DangerSoft = Color3.fromRGB(54, 24, 34),
	},
	Crimson = {
		WindowBg = Color3.fromRGB(15, 11, 13),
		SidebarBg = Color3.fromRGB(21, 15, 18),
		CardBg = Color3.fromRGB(29, 20, 24),
		ElementBg = Color3.fromRGB(39, 27, 32),
		ElementHover = Color3.fromRGB(52, 36, 42),
		InputBg = Color3.fromRGB(18, 12, 15),
		Accent = Color3.fromRGB(244, 63, 94),
		AccentHover = Color3.fromRGB(251, 96, 122),
		AccentSoft = Color3.fromRGB(74, 24, 36),
		AccentText = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(255, 232, 236),
		Divider = Color3.fromRGB(72, 46, 54),
		Text = Color3.fromRGB(252, 244, 246),
		TextMuted = Color3.fromRGB(192, 158, 166),
		TextDim = Color3.fromRGB(162, 130, 140),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(251, 113, 133),
		DangerSoft = Color3.fromRGB(68, 20, 30),
	},
	Emerald = {
		WindowBg = Color3.fromRGB(9, 15, 13),
		SidebarBg = Color3.fromRGB(13, 22, 19),
		CardBg = Color3.fromRGB(19, 31, 26),
		ElementBg = Color3.fromRGB(26, 42, 35),
		ElementHover = Color3.fromRGB(34, 54, 45),
		InputBg = Color3.fromRGB(10, 17, 14),
		Accent = Color3.fromRGB(16, 185, 129),
		AccentHover = Color3.fromRGB(52, 211, 153),
		AccentSoft = Color3.fromRGB(18, 58, 44),
		AccentText = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(228, 255, 244),
		Divider = Color3.fromRGB(42, 72, 58),
		Text = Color3.fromRGB(240, 252, 246),
		TextMuted = Color3.fromRGB(154, 192, 176),
		TextDim = Color3.fromRGB(124, 164, 148),
		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(244, 63, 94),
		DangerSoft = Color3.fromRGB(54, 24, 30),
	},
	Daylight = {
		WindowBg = Color3.fromRGB(244, 246, 250),
		SidebarBg = Color3.fromRGB(235, 238, 245),
		CardBg = Color3.fromRGB(252, 253, 255),
		ElementBg = Color3.fromRGB(240, 243, 249),
		ElementHover = Color3.fromRGB(229, 234, 244),
		InputBg = Color3.fromRGB(232, 236, 244),
		Accent = Color3.fromRGB(91, 61, 224),
		AccentHover = Color3.fromRGB(76, 48, 204),
		AccentSoft = Color3.fromRGB(229, 224, 255),
		AccentText = Color3.fromRGB(255, 255, 255),
		Border = Color3.fromRGB(24, 32, 52),
		Divider = Color3.fromRGB(203, 211, 226),
		Text = Color3.fromRGB(20, 24, 36),
		TextMuted = Color3.fromRGB(71, 80, 102),
		TextDim = Color3.fromRGB(96, 106, 128),
		Success = Color3.fromRGB(16, 138, 92),
		Warning = Color3.fromRGB(180, 110, 8),
		Danger = Color3.fromRGB(214, 38, 70),
		DangerSoft = Color3.fromRGB(253, 228, 233),
	},
}

local function colorLuminance(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

function Theme.IsLight(themeName)
	local palette = Theme.Presets[themeName or Theme.CurrentName] or Theme.Presets.Obsidian
	return colorLuminance(palette.WindowBg) > 0.5
end

local function buildResolvedPalette(basePalette)
	local custom = Theme.CustomAccent
	if typeof(custom) ~= "Color3" then
		return basePalette
	end
	local resolved = table.clone(basePalette)
	local isLight = colorLuminance(basePalette.WindowBg) > 0.5
	resolved.Accent = custom
	resolved.AccentHover = isLight and custom:Lerp(Color3.fromRGB(0, 0, 0), 0.14) or custom:Lerp(Color3.fromRGB(255, 255, 255), 0.16)
	resolved.AccentSoft = isLight and basePalette.CardBg:Lerp(custom, 0.18) or basePalette.WindowBg:Lerp(custom, 0.24)
	resolved.AccentText = colorLuminance(custom) > 0.52 and Color3.fromRGB(18, 22, 32) or Color3.fromRGB(255, 255, 255)
	return resolved
end

function Theme.Current()
	return buildResolvedPalette(Theme.Presets[Theme.CurrentName] or Theme.Presets.Obsidian)
end

function Theme.Get(tokenName)
	local palette = Theme.Current()
	return palette[tokenName] or Theme.Presets.Obsidian[tokenName]
end

function Theme.GetList()
	local names = {}
	for name in pairs(Theme.Presets) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function Theme.Register(name, colorTable)
	assert(type(name) == "string" and #name > 0, "[NyxUI.Theme] Theme name must be a non-empty string")
	local merged = table.clone(Theme.Presets.Obsidian)
	if type(colorTable) == "table" then
		for k, v in pairs(colorTable) do
			merged[k] = v
		end
	end
	Theme.Presets[name] = merged
	return merged
end

local function isGuiVisibleInTree(inst)
	local cur = inst
	while cur do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		elseif cur:IsA("ScreenGui") then
			return cur.Enabled
		end
		cur = cur.Parent
	end
	return false
end

function Theme.Bind(instance, property, tokenName, skipApply)
	if typeof(instance) ~= "Instance" then
		return instance
	end
	local now = os.clock()
	local updated = false
	for _, entry in ipairs(Theme._bindings) do
		if entry.Instance == instance and entry.Property == property then
			entry.Token = tokenName
			entry.Created = now
			updated = true
			break
		end
	end
	if not updated then
		table.insert(Theme._bindings, {
			Instance = instance,
			Property = property,
			Token = tokenName,
			Created = now,
		})
	end
	if not skipApply then
		local color = Theme.Get(tokenName)
		if color then
			pcall(function()
				instance[property] = color
			end)
		end
	end
	return instance
end

function Theme.Unbind(instance)
	for i = #Theme._bindings, 1, -1 do
		if Theme._bindings[i].Instance == instance then
			table.remove(Theme._bindings, i)
		end
	end
end

local function applyBoundPalette(palette, animated)
	local useTween = animated ~= false
	local tweenInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local now = os.clock()
	for i = #Theme._bindings, 1, -1 do
		local entry = Theme._bindings[i]
		local inst = entry.Instance
		if not inst or (not inst:IsDescendantOf(game) and (now - (entry.Created or 0)) > 3) then
			table.remove(Theme._bindings, i)
			continue
		end
		local targetColor = palette[entry.Token]
		if targetColor then
			if useTween and isGuiVisibleInTree(inst) then
				pcall(function()
					TweenService:Create(inst, tweenInfo, { [entry.Property] = targetColor }):Play()
				end)
			else
				pcall(function()
					inst[entry.Property] = targetColor
				end)
			end
		end
	end
end

function Theme.Set(themeName, animated)
	if not Theme.Presets[themeName] then
		warn("[NyxUI.Theme] Unknown theme: " .. tostring(themeName))
		return false
	end
	Theme.CurrentName = themeName
	local palette = Theme.Current()
	applyBoundPalette(palette, animated)
	Theme.Changed:Fire(themeName, palette)
	Theme.AcrylicChanged:Fire(Theme.Acrylic, Theme.Opacity)
	return true
end

function Theme.SetCustomAccent(color, animated)
	if typeof(color) ~= "Color3" then
		return false
	end
	Theme.CustomAccent = color
	local palette = Theme.Current()
	applyBoundPalette(palette, animated)
	Theme.Changed:Fire(Theme.CurrentName, palette)
	return true
end

function Theme.ClearCustomAccent(animated)
	Theme.CustomAccent = nil
	local palette = Theme.Current()
	applyBoundPalette(palette, animated)
	Theme.Changed:Fire(Theme.CurrentName, palette)
	return palette.Accent
end

function Theme.SetAcrylic(enabled, customOpacity)
	Theme.Acrylic = enabled == true
	if type(customOpacity) == "number" then
		Theme.Opacity = math.clamp(customOpacity, 0, 0.5)
	end
	Theme.AcrylicChanged:Fire(Theme.Acrylic, Theme.Opacity)
end

function Theme.GetSurfaceAlpha(role)
	if Theme.IsLight() then
		local base = Theme.Acrylic and math.min(Theme.Opacity, 0.08) or 0.01
		if role == "Window" then
			return base
		elseif role == "Sidebar" then
			return math.clamp(base + 0.02, 0, 0.25)
		elseif role == "Card" then
			return math.clamp(base + 0.03, 0, 0.25)
		elseif role == "Element" then
			return math.clamp(base + 0.02, 0, 0.25)
		elseif role == "PillBar" then
			return math.clamp(base + 0.04, 0, 0.3)
		end
		return base
	end

	local base = Theme.Acrylic and Theme.Opacity or 0.02
	if role == "Window" then
		return base
	elseif role == "Sidebar" then
		return math.clamp(base + (Theme.Acrylic and 0.04 or 0.0), 0, 0.6)
	elseif role == "Card" then
		return math.clamp(base + (Theme.Acrylic and 0.08 or 0.02), 0, 0.65)
	elseif role == "Element" then
		return math.clamp(base + (Theme.Acrylic and 0.08 or 0.0), 0, 0.65)
	elseif role == "PillBar" then
		return math.clamp(base + (Theme.Acrylic and 0.12 or 0.04), 0, 0.7)
	end
	return base
end

return Theme
