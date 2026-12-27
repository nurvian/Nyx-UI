--[[
    Nyx UI v1.0.0 - Modern Lightweight Glass UI Library for Roblox
    License: MIT
    Bundled from modular src/ (31 modules)

    Standalone Usage:
        local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/<user>/NyxUI/main/dist/NyxUI.lua"))()
]]

local __NYX_MODULES = {}
local __NYX_CACHE = {}
local function __nyx_require(id)
	local cached = __NYX_CACHE[id]
	if cached ~= nil then
		return cached
	end
	local factory = __NYX_MODULES[id]
	if not factory then
		error("[NyxUI] Unknown module: " .. tostring(id))
	end
	local result = factory(__nyx_require)
	if result == nil then
		result = true
	end
	__NYX_CACHE[id] = result
	return result
end

-- Module: Components/BaseElement
__NYX_MODULES["Components/BaseElement"] = function(__require)
local Signal = __require("Core/Signal")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local BaseElement = {}

function BaseElement.Create(section, config, options)
	config = config or {}
	options = options or {}

	local title = config.Title or config.Name or ""
	local desc = config.Desc or config.Description or ""
	local flag = config.Flag
	local save = flag ~= nil and (config.Save ~= false)
	local interactive = options.Interactive ~= false

	local changedSignal = Signal.new()
	section.Janitor:Add(changedSignal)

	local row = Creator.New("Frame", {
		Name = "Element_" .. (title ~= "" and title or options.Kind or "Item"),
		Size = UDim2.new(1, 0, 0, options.FixedHeight or 0),
		AutomaticSize = options.FixedHeight and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = options.TransparentBg and 1 or Theme.GetSurfaceAlpha("Element"),
		BorderSizePixel = 0,
		ClipsDescendants = options.ClipsDescendants == true,
		LayoutOrder = section.ElementCount + 1,
		ZIndex = 5,
		Parent = section.Body,
	})
	Creator.Corner(row, 7)

	local stroke
	if not options.TransparentBg then
		Theme.Bind(row, "BackgroundColor3", "ElementBg")
		stroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.88,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = row,
		})
		Theme.Bind(stroke, "Color", "Border")

		section.Janitor:Add(Theme.AcrylicChanged:Connect(function()
			Creator.Tween(row, Creator.Tweens.Smooth, {
				BackgroundTransparency = Theme.GetSurfaceAlpha("Element"),
			})
		end))
	end

	local pTop = options.PadTop or 9
	local pRight = options.PadRight or 11
	local pBot = options.PadBottom or 9
	local pLeft = options.PadLeft or 11

	local contentPad = Creator.Padding(row, pTop, pRight, pBot, pLeft)

	-- Optional Hover Elevation
	if interactive and not options.TransparentBg then
		section.Janitor:Add(row.MouseEnter:Connect(function()
			Creator.Tween(row, Creator.Tweens.Fast, {
				BackgroundColor3 = Theme.Get("ElementHover"),
			})
			if stroke then
				Creator.Tween(stroke, Creator.Tweens.Fast, { Transparency = 0.72 })
			end
		end))
		section.Janitor:Add(row.MouseLeave:Connect(function()
			Creator.Tween(row, Creator.Tweens.Fast, {
				BackgroundColor3 = Theme.Get("ElementBg"),
			})
			if stroke then
				Creator.Tween(stroke, Creator.Tweens.Fast, { Transparency = 0.88 })
			end
		end))
	end

	-- Lock Veil Overlay (hidden until :Lock() is called)
	local lockVeil = Creator.New("TextButton", {
		Name = "LockOverlay",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(-pLeft, -pTop),
		Size = UDim2.new(1, pLeft + pRight, 1, pTop + pBot),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 30,
		Parent = row,
	})
	Theme.Bind(lockVeil, "BackgroundColor3", "WindowBg")
	Creator.Corner(lockVeil, 7)
	local lockInner = Creator.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 31,
		Parent = lockVeil,
	})
	Creator.List(lockInner, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	Creator.Icon("lock", {
		Size = 13,
		ColorToken = "TextMuted",
		ZIndex = 31,
		Parent = lockInner,
	})
	local lockText = Creator.Label({
		Text = "Locked",
		TextSize = 11,
		Weight = "SemiBold",
		ColorToken = "TextMuted",
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 31,
		Parent = lockInner,
	})

	if config.Tooltip then
		section.Nyx:_AttachTooltip(row, config.Tooltip, section.Janitor)
	end

	-- Standard Text Block Builder
	local function buildTextBlock(parent, rightReserve, iconName)
		local wrap = Creator.New("Frame", {
			Name = "TextBlock",
			Size = UDim2.new(1, -(rightReserve or 0), 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = parent,
		})
		Creator.List(wrap, 2, Enum.FillDirection.Vertical)

		local titleRow = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 6,
			Parent = wrap,
		})
		Creator.List(titleRow, 7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

		if iconName and iconName ~= "" then
			Creator.Icon(iconName, {
				Size = 15,
				ColorToken = options.IconToken or "Accent",
				LayoutOrder = 1,
				ZIndex = 6,
				Parent = titleRow,
			})
		end

		local titleLbl = Creator.Label({
			Name = "Title",
			Text = title,
			TextSize = 13,
			Weight = "SemiBold",
			ColorToken = "Text",
			Size = UDim2.new(1, (iconName and iconName ~= "") and -22 or 0, 0, 17),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 6,
			Parent = titleRow,
		})

		local descLbl = Creator.Label({
			Name = "Desc",
			Text = desc,
			TextSize = 11,
			Weight = "Regular",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			Visible = desc ~= "",
			LayoutOrder = 2,
			ZIndex = 6,
			Parent = wrap,
		})

		return wrap, titleLbl, descLbl
	end

	local handle = {
		Row = row,
		Padding = contentPad,
		Stroke = stroke,
		Changed = changedSignal,
		Save = save,
		Flag = flag,
		Type = options.Kind or "Element",
		_titleLabel = nil,
		_descLabel = nil,
	}

	function handle:BuildTextBlock(parent, rightReserve, iconName)
		local wrap, tLbl, dLbl = buildTextBlock(parent, rightReserve, iconName)
		self._titleLabel = tLbl
		self._descLabel = dLbl
		return wrap, tLbl, dLbl
	end

	function handle:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	function handle:SetTitle(newTitle)
		if self._titleLabel then
			self._titleLabel.Text = tostring(newTitle or "")
		end
	end

	function handle:SetDesc(newDesc)
		if self._descLabel then
			local str = tostring(newDesc or "")
			self._descLabel.Text = str
			self._descLabel.Visible = #str > 0
		end
	end

	function handle:SetVisible(visible)
		row.Visible = visible == true
	end

	function handle:Lock(reason)
		lockText.Text = (type(reason) == "string" and #reason > 0) and reason or "Locked"
		lockVeil.Visible = true
	end

	function handle:Unlock()
		lockVeil.Visible = false
	end

	function handle:Highlight()
		if not stroke then
			return
		end
		Creator.Tween(stroke, Creator.Tweens.Fast, {
			Color = Theme.Get("Accent"),
			Transparency = 0.05,
			Thickness = 1.5,
		})
		task.delay(0.85, function()
			if stroke and stroke.Parent then
				Creator.Tween(stroke, Creator.Tweens.Smooth, {
					Color = Theme.Get("Border"),
					Transparency = 0.88,
					Thickness = 1,
				})
			end
		end)
	end

	function handle:Register(getVal, setVal)
		self.Get = function(arg1, ...)
			if arg1 == self then
				return getVal(...)
			end
			return getVal(arg1, ...)
		end
		self.Set = function(arg1, ...)
			if arg1 == self then
				return setVal(...)
			end
			return setVal(arg1, ...)
		end
		if flag and type(flag) == "string" and #flag > 0 then
			section.Nyx.Flags[flag] = self
		end
	end

	section:_OnElementAdded(title, desc, function()
		handle:Highlight()
	end)

	return handle
end

return BaseElement
end

-- Module: Components/Button
__NYX_MODULES["Components/Button"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local variant = config.Variant or "Default"
	local callback = config.Callback or function() end

	local el = BaseElement.Create(section, config, {
		Kind = "Button",
		Interactive = (variant == "Default"),
	})
	local row = el.Row

	local scale = Creator.New("UIScale", {
		Scale = 1,
		Parent = row,
	})

	if variant == "Accent" then
		Theme.Unbind(row)
		Theme.Bind(row, "BackgroundColor3", "AccentSoft")
		if el.Stroke then
			Theme.Unbind(el.Stroke)
			Theme.Bind(el.Stroke, "Color", "Accent")
			el.Stroke.Transparency = 0.45
		end
	elseif variant == "Danger" then
		Theme.Bind(row, "BackgroundColor3", "DangerSoft")
		if el.Stroke then
			Theme.Bind(el.Stroke, "Color", "Danger")
			el.Stroke.Transparency = 0.45
		end
	end

	local layout = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})

	local hasSub = type(config.SubButton) == "table"
	local reserve = hasSub and 74 or 28
	el:BuildTextBlock(layout, reserve, config.Icon)

	if hasSub then
		local subCfg = config.SubButton
		local subBtn = Creator.New("TextButton", {
			Name = "SubAction",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 12,
			Parent = layout,
		})
		Theme.Bind(subBtn, "BackgroundColor3", "AccentSoft")
		Creator.Corner(subBtn, 6)
		Creator.Padding(subBtn, 0, 9, 0, 9)
		local subStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.48,
			Parent = subBtn,
		})
		Theme.Bind(subStroke, "Color", "Accent")

		Creator.Label({
			Text = subCfg.Title or "Action",
			TextSize = 11,
			Weight = "SemiBold",
			ColorToken = "Accent",
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 13,
			Parent = subBtn,
		})

		section.Janitor:Add(subBtn.MouseButton1Click:Connect(function()
			if subCfg.Callback then
				task.spawn(subCfg.Callback)
			end
		end))
	else
		Creator.Icon(config.RightIcon or "chevron-right", {
			Size = 15,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			ColorToken = variant == "Danger" and "Danger" or (variant == "Accent" and "Accent" or "TextMuted"),
			ZIndex = 7,
			Parent = layout,
		})
	end

	local hitbox = Creator.New("TextButton", {
		Name = "Hitbox",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, hasSub and -70 or 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = layout,
	})

	section.Janitor:Add(hitbox.MouseButton1Down:Connect(function()
		Creator.Spring(scale, "Snappy", { Scale = 0.985 })
	end))
	section.Janitor:Add(hitbox.MouseButton1Up:Connect(function()
		Creator.Spring(scale, "DockPop", { Scale = 1 })
	end))
	section.Janitor:Add(hitbox.MouseLeave:Connect(function()
		Creator.Spring(scale, "Snappy", { Scale = 1 })
		if variant ~= "Default" then
			Creator.Tween(row, Creator.Tweens.Fast, { BackgroundTransparency = Theme.GetSurfaceAlpha("Element") })
		end
	end))
	if variant ~= "Default" then
		section.Janitor:Add(hitbox.MouseEnter:Connect(function()
			Creator.Tween(row, Creator.Tweens.Fast, { BackgroundTransparency = 0.04 })
		end))
	end
	section.Janitor:Add(hitbox.MouseButton1Click:Connect(function()
		task.spawn(callback)
	end))

	el:Register(function()
		return nil
	end, function() end)

	return el
end
end

-- Module: Components/Colorpicker
__NYX_MODULES["Components/Colorpicker"] = function(__require)
local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

local UserInputService = Env.Services.UserInputService

local QUICK_SWATCHES = {
	Color3.fromRGB(124, 92, 255),
	Color3.fromRGB(56, 189, 248),
	Color3.fromRGB(16, 185, 129),
	Color3.fromRGB(251, 191, 36),
	Color3.fromRGB(244, 63, 94),
	Color3.fromRGB(244, 246, 252),
}

return function(section, config)
	config = config or {}
	local value = config.Default or Color3.fromRGB(124, 92, 255)
	local callback = config.Callback or function() end

	local h, s, v = Color3.toHSV(value)
	local opened = false

	local el = BaseElement.Create(section, config, { Kind = "Colorpicker" })
	local row = el.Row

	local container = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 8, Enum.FillDirection.Vertical)

	local header = Creator.New("TextButton", {
		Name = "ColorHeader",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 7,
		Parent = container,
	})

	el:BuildTextBlock(header, 42, config.Icon)

	local previewSwatch = Creator.New("Frame", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(30, 18),
		BackgroundColor3 = value,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = header,
	})
	Creator.Corner(previewSwatch, 5)
	local swatchStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.4,
		Parent = previewSwatch,
	})
	Theme.Bind(swatchStroke, "Color", "Border")

	-- Expandable Picker Panel
	local panel = Creator.New("Frame", {
		Name = "ColorPanel",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = 2,
		ZIndex = 12,
		Parent = container,
	})
	Theme.Bind(panel, "BackgroundColor3", "InputBg")
	Creator.Corner(panel, 8)
	Creator.Padding(panel, 8, 8, 8, 8)
	Creator.List(panel, 8, Enum.FillDirection.Vertical)
	local panelStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.72,
		Parent = panel,
	})
	Theme.Bind(panelStroke, "Color", "Border")

	local pickerArea = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 112),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 13,
		Parent = panel,
	})

	-- SV Gradient Canvas
	local svBox = Creator.New("ImageLabel", {
		Name = "SVBox",
		Size = UDim2.new(1, -26, 1, 0),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		BorderSizePixel = 0,
		Image = "rbxassetid://4155801252",
		Active = true,
		ZIndex = 13,
		Parent = pickerArea,
	})
	Creator.Corner(svBox, 6)

	local svCursor = Creator.New("Frame", {
		Name = "SVCursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(s, 1 - v),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = svBox,
	})
	Creator.Corner(svCursor, 6)
	Creator.New("UIStroke", {
		Thickness = 2,
		Color = Color3.fromRGB(255, 255, 255),
		Parent = svCursor,
	})

	-- Hue Bar
	local hueBar = Creator.New("Frame", {
		Name = "HueBar",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 18, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 13,
		Parent = pickerArea,
	})
	Creator.Corner(hueBar, 6)
	Creator.New("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
		}),
		Parent = hueBar,
	})

	local hueCursor = Creator.New("Frame", {
		Name = "HueCursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, h, 0),
		Size = UDim2.new(1, 4, 0, 6),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = hueBar,
	})
	Creator.Corner(hueCursor, 3)
	Creator.New("UIStroke", {
		Thickness = 1,
		Color = Color3.fromRGB(14, 16, 22),
		Transparency = 0.3,
		Parent = hueCursor,
	})

	-- Bottom Row: Hex Input + Quick Swatches
	local bottomRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 13,
		Parent = panel,
	})

	local hexWrap = Creator.New("Frame", {
		Size = UDim2.fromOffset(78, 24),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = bottomRow,
	})
	Theme.Bind(hexWrap, "BackgroundColor3", "ElementBg")
	Creator.Corner(hexWrap, 6)
	Creator.Padding(hexWrap, 0, 6, 0, 6)

	local hexBox = Creator.New("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "#" .. value:ToHex():upper(),
		PlaceholderText = "#RRGGBB",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 14,
		Parent = hexWrap,
	})
	Creator.ApplyFont(hexBox, "SemiBold")
	Theme.Bind(hexBox, "TextColor3", "Text")

	local swatchRow = Creator.New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(1, -86, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 13,
		Parent = bottomRow,
	})
	Creator.List(swatchRow, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local function syncVisuals()
		previewSwatch.BackgroundColor3 = value
		svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.new(0.5, 0, h, 0)
		if not hexBox:IsFocused() then
			hexBox.Text = "#" .. value:ToHex():upper()
		end
	end

	local function set(nextColor, silent)
		if typeof(nextColor) == "string" then
			local ok, parsed = pcall(Color3.fromHex, nextColor)
			if ok and parsed then
				nextColor = parsed
			end
		end
		if typeof(nextColor) ~= "Color3" then
			return
		end
		value = nextColor
		h, s, v = Color3.toHSV(nextColor)
		syncVisuals()
		if not silent then
			task.spawn(callback, value)
			el.Changed:Fire(value)
		end
	end

	local function setFromHSV()
		value = Color3.fromHSV(h, s, v)
		syncVisuals()
		task.spawn(callback, value)
		el.Changed:Fire(value)
	end

	local function get()
		return value
	end

	for idx, swatchColor in ipairs(QUICK_SWATCHES) do
		local dot = Creator.New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = swatchColor,
			BorderSizePixel = 0,
			LayoutOrder = idx,
			ZIndex = 14,
			Parent = swatchRow,
		})
		Creator.Corner(dot, 8)
		local dotStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.65,
			Parent = dot,
		})
		Theme.Bind(dotStroke, "Color", "Border")
		dot.MouseButton1Click:Connect(function()
			set(swatchColor, false)
		end)
	end

	el:Register(get, set)
	syncVisuals()

	local draggingSV = false
	local draggingHue = false

	local function updateSV(pos)
		local absW = svBox.AbsoluteSize.X
		local absH = svBox.AbsoluteSize.Y
		if absW <= 0 or absH <= 0 then
			return
		end
		s = math.clamp((pos.X - svBox.AbsolutePosition.X) / absW, 0, 1)
		v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / absH, 0, 1)
		setFromHSV()
	end

	local function updateHue(pos)
		local absH = hueBar.AbsoluteSize.Y
		if absH <= 0 then
			return
		end
		h = math.clamp((pos.Y - hueBar.AbsolutePosition.Y) / absH, 0, 0.999)
		setFromHSV()
	end

	section.Janitor:Add(svBox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSV = true
			updateSV(input.Position)
		end
	end))
	section.Janitor:Add(hueBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingHue = true
			updateHue(input.Position)
		end
	end))
	section.Janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if draggingSV then
				updateSV(input.Position)
			elseif draggingHue then
				updateHue(input.Position)
			end
		end
	end))
	section.Janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSV = false
			draggingHue = false
		end
	end))

	section.Janitor:Add(hexBox.FocusLost:Connect(function()
		local raw = (hexBox.Text:gsub("%s+", ""))
		local ok, parsed = pcall(Color3.fromHex, raw)
		if ok and parsed then
			set(parsed, false)
		else
			hexBox.Text = "#" .. value:ToHex():upper()
		end
	end))

	section.Janitor:Add(header.MouseButton1Click:Connect(function()
		opened = not opened
		panel.Visible = opened
	end))

	return el
end
end

-- Module: Components/Divider
__NYX_MODULES["Components/Divider"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

return function(section, title)
	local labelStr = type(title) == "table" and (title.Title or title.Text or "") or tostring(title or "")
	section.ElementCount += 1
	section._countLabel.Text = tostring(section.ElementCount)
	section._countPill.Visible = true

	local wrap = Creator.New("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, labelStr ~= "" and 18 or 8),
		BackgroundTransparency = 1,
		LayoutOrder = section.ElementCount,
		ZIndex = 5,
		Parent = section.Body,
	})

	if labelStr == "" then
		local line = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Parent = wrap,
		})
		Theme.Bind(line, "BackgroundColor3", "Divider")
	else
		Creator.List(wrap, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		Creator.Label({
			Text = labelStr:upper(),
			TextSize = 10,
			Weight = "Bold",
			ColorToken = "TextDim",
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 1,
			Parent = wrap,
		})
		local flexLine = Creator.New("Frame", {
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Parent = wrap,
		})
		Theme.Bind(flexLine, "BackgroundColor3", "Divider")
		Creator.New("UIFlexItem", {
			FlexMode = Enum.UIFlexMode.Fill,
			Parent = flexLine,
		})
	end

	return wrap
end
end

-- Module: Components/Dropdown
__NYX_MODULES["Components/Dropdown"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local options = table.clone(config.Options or {})
	local isMulti = config.Multi == true
	local allowSearch = config.Search == true
	local allowNone = config.AllowNone ~= false
	local maxVisible = config.MaxVisible or 5
	local callback = config.Callback or function() end

	local value
	if isMulti then
		value = type(config.Default) == "table" and table.clone(config.Default) or {}
	else
		value = config.Default
	end

	local opened = false
	local optionRows = {}

	local el = BaseElement.Create(section, config, { Kind = "Dropdown" })
	local row = el.Row

	local container = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 8, Enum.FillDirection.Vertical)

	local header = Creator.New("TextButton", {
		Name = "DropdownHeader",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 7,
		Parent = container,
	})

	el:BuildTextBlock(header, 118, config.Icon)

	local rightGroup = Creator.New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(112, 22),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = header,
	})
	Creator.List(rightGroup, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local selectedLabel = Creator.Label({
		Name = "SelectedSummary",
		Text = "None",
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextMuted",
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.fromOffset(88, 22),
		LayoutOrder = 1,
		ZIndex = 7,
		Parent = rightGroup,
	})

	local chevron = Creator.Icon("chevron-down", {
		Size = 14,
		ColorToken = "TextMuted",
		LayoutOrder = 2,
		ZIndex = 7,
		Parent = rightGroup,
	})

	-- Expandable Panel
	local tray = Creator.New("Frame", {
		Name = "DropdownTray",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = 2,
		ZIndex = 12,
		Parent = container,
	})
	Theme.Bind(tray, "BackgroundColor3", "InputBg")
	Creator.Corner(tray, 8)
	Creator.Padding(tray, 6, 6, 6, 6)
	Creator.List(tray, 6, Enum.FillDirection.Vertical)
	local trayStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.72,
		Parent = tray,
	})
	Theme.Bind(trayStroke, "Color", "Border")

	local searchBox
	if allowSearch then
		local searchWrap = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 13,
			Parent = tray,
		})
		Theme.Bind(searchWrap, "BackgroundColor3", "ElementBg")
		Creator.Corner(searchWrap, 6)
		Creator.Padding(searchWrap, 0, 8, 0, 8)

		Creator.Icon("search", {
			Size = 12,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			ColorToken = "TextDim",
			ZIndex = 14,
			Parent = searchWrap,
		})

		searchBox = Creator.New("TextBox", {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -18, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Filter options...",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 14,
			Parent = searchWrap,
		})
		Creator.ApplyFont(searchBox, "Regular")
		Theme.Bind(searchBox, "TextColor3", "Text")
		Theme.Bind(searchBox, "PlaceholderColor3", "TextDim")
	end

	local optionScroll = Creator.New("ScrollingFrame", {
		Name = "OptionScroll",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		LayoutOrder = 2,
		ZIndex = 13,
		Parent = tray,
	})
	Theme.Bind(optionScroll, "ScrollBarImageColor3", "Divider")
	local optListLayout = Creator.List(optionScroll, 3, Enum.FillDirection.Vertical)

	local function updateScrollHeight()
		local visibleCount = 0
		for _, item in ipairs(optionRows) do
			if item.Button.Visible then
				visibleCount += 1
			end
		end
		local h = math.max(26, math.clamp(visibleCount, 1, maxVisible) * 29 - 3)
		optionScroll.Size = UDim2.new(1, 0, 0, h)
	end

	local function isSelected(opt)
		if isMulti then
			return table.find(value, opt) ~= nil
		end
		return value == opt
	end

	local function updateSummary()
		if isMulti then
			if #value == 0 then
				selectedLabel.Text = "None"
			elseif #value <= 2 then
				local parts = {}
				for _, v in ipairs(value) do
					table.insert(parts, tostring(v))
				end
				selectedLabel.Text = table.concat(parts, ", ")
			else
				selectedLabel.Text = tostring(#value) .. " selected"
			end
		else
			selectedLabel.Text = (value ~= nil and tostring(value) ~= "") and tostring(value) or "None"
		end
	end

	local function refreshVisuals(instant)
		for _, item in ipairs(optionRows) do
			local active = isSelected(item.Option)
			item.Check.Visible = active
			local bgToken = active and "AccentSoft" or "ElementBg"
			local textToken = active and "Text" or "TextMuted"
			Theme.Bind(item.Button, "BackgroundColor3", bgToken, true)
			Theme.Bind(item.Label, "TextColor3", textToken, true)
			if instant then
				item.Button.BackgroundColor3 = Theme.Get(bgToken)
				item.Button.BackgroundTransparency = active and 0.15 or 1
				item.Label.TextColor3 = Theme.Get(textToken)
			else
				Creator.Tween(item.Button, Creator.Tweens.Fast, {
					BackgroundColor3 = Theme.Get(bgToken),
					BackgroundTransparency = active and 0.15 or 1,
				})
				Creator.Tween(item.Label, Creator.Tweens.Fast, {
					TextColor3 = Theme.Get(textToken),
				})
			end
		end
		updateSummary()
	end

	local function set(nextVal, silent)
		if isMulti then
			if type(nextVal) == "table" then
				value = table.clone(nextVal)
			elseif nextVal ~= nil then
				local idx = table.find(value, nextVal)
				if idx then
					if allowNone or #value > 1 then
						table.remove(value, idx)
					end
				else
					table.insert(value, nextVal)
				end
			end
		else
			if nextVal == value and allowNone then
				value = nil
			else
				value = nextVal
			end
		end

		refreshVisuals()
		if not silent then
			local out = isMulti and table.clone(value) or value
			task.spawn(callback, out)
			el.Changed:Fire(out)
		end
	end

	local function get()
		return isMulti and table.clone(value) or value
	end

	local function buildOptions(list)
		for _, item in ipairs(optionRows) do
			Theme.Unbind(item.Button)
			Theme.Unbind(item.Label)
			item.Button:Destroy()
		end
		table.clear(optionRows)

		for idx, opt in ipairs(list) do
			local optStr = tostring(opt)
			local optBtn = Creator.New("TextButton", {
				Name = "Opt_" .. optStr,
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(1, -2, 0, 26),
				BackgroundColor3 = Theme.Get("ElementBg"),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = idx,
				ZIndex = 14,
				Parent = optionScroll,
			})
			Creator.Corner(optBtn, 6)
			Creator.Padding(optBtn, 0, 8, 0, 8)

			local optLbl = Creator.Label({
				Text = optStr,
				TextSize = 12,
				Weight = "Medium",
				ColorToken = "TextMuted",
				Size = UDim2.new(1, -20, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 14,
				Parent = optBtn,
			})

			local checkIco = Creator.Icon("check", {
				Size = 13,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				ColorToken = "Accent",
				Visible = false,
				ZIndex = 14,
				Parent = optBtn,
			})

			optBtn.MouseEnter:Connect(function()
				if not isSelected(opt) then
					Creator.Tween(optBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.45 })
				end
			end)
			optBtn.MouseLeave:Connect(function()
				if not isSelected(opt) then
					Creator.Tween(optBtn, Creator.Tweens.Fast, { BackgroundTransparency = 1 })
				end
			end)

			optBtn.MouseButton1Click:Connect(function()
				set(opt, false)
				if not isMulti then
					opened = false
					tray.Visible = false
					Creator.Tween(chevron, Creator.Tweens.Fast, { Rotation = 0 })
				end
			end)

			table.insert(optionRows, {
				Option = opt,
				TextLower = optStr:lower(),
				Button = optBtn,
				Label = optLbl,
				Check = checkIco,
			})
		end

		updateScrollHeight()
		refreshVisuals()
	end

	function el:Refresh(newOptions, keepSelected)
		options = table.clone(newOptions or {})
		if not keepSelected then
			value = isMulti and {} or nil
		end
		buildOptions(options)
	end

	el:Register(get, set)
	buildOptions(options)

	section.Janitor:Add(header.MouseButton1Click:Connect(function()
		opened = not opened
		tray.Visible = opened
		Creator.Tween(chevron, Creator.Tweens.Fast, { Rotation = opened and 180 or 0 })
	end))

	if searchBox then
		section.Janitor:Add(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = searchBox.Text:lower()
			for _, item in ipairs(optionRows) do
				item.Button.Visible = (q == "") or (item.TextLower:find(q, 1, true) ~= nil)
			end
			updateScrollHeight()
		end))
	end

	section.Janitor:Add(Theme.Changed:Connect(function()
		refreshVisuals(true)
	end))

	local _ = optListLayout
	return el
end
end

-- Module: Components/Input
__NYX_MODULES["Components/Input"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local value = tostring(config.Default or "")
	local numeric = config.Numeric == true
	local maxLength = config.MaxLength
	local clearOnFocus = config.ClearOnFocus == true
	local live = config.Live == true
	local placeholder = config.Placeholder or "Type here..."
	local callback = config.Callback or function() end

	local el = BaseElement.Create(section, config, { Kind = "Input" })
	local row = el.Row

	local container = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 7, Enum.FillDirection.Vertical)

	el:BuildTextBlock(container, 0, config.Icon)

	local boxWrap = Creator.New("Frame", {
		Name = "InputBox",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 7,
		Parent = container,
	})
	Theme.Bind(boxWrap, "BackgroundColor3", "InputBg")
	Creator.Corner(boxWrap, 7)
	Creator.Padding(boxWrap, 0, 10, 0, 10)
	local boxStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.72,
		Parent = boxWrap,
	})
	Theme.Bind(boxStroke, "Color", "Border")

	local textBox = Creator.New("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = value,
		PlaceholderText = placeholder,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = clearOnFocus,
		ClipsDescendants = true,
		ZIndex = 8,
		Parent = boxWrap,
	})
	Creator.ApplyFont(textBox, "Regular")
	Theme.Bind(textBox, "TextColor3", "Text")
	Theme.Bind(textBox, "PlaceholderColor3", "TextDim")

	local function sanitize(raw)
		local s = tostring(raw or "")
		if numeric then
			s = s:gsub("[^%d%.%-]", "")
		end
		if type(maxLength) == "number" and #s > maxLength then
			s = s:sub(1, maxLength)
		end
		return s
	end

	local function set(nextVal, silent)
		local clean = sanitize(nextVal)
		value = clean
		if textBox.Text ~= clean then
			textBox.Text = clean
		end
		if not silent then
			task.spawn(callback, clean)
			el.Changed:Fire(clean)
		end
	end

	local function get()
		return value
	end

	el:Register(get, set)

	section.Janitor:Add(textBox.Focused:Connect(function()
		Theme.Bind(boxStroke, "Color", "Accent", true)
		Creator.Tween(boxStroke, Creator.Tweens.Fast, {
			Color = Theme.Get("Accent"),
			Transparency = 0.15,
		})
	end))

	section.Janitor:Add(textBox:GetPropertyChangedSignal("Text"):Connect(function()
		local clean = sanitize(textBox.Text)
		if textBox.Text ~= clean then
			textBox.Text = clean
			return
		end
		if live and clean ~= value then
			value = clean
			task.spawn(callback, clean)
			el.Changed:Fire(clean)
		end
	end))

	section.Janitor:Add(textBox.FocusLost:Connect(function()
		Theme.Bind(boxStroke, "Color", "Border", true)
		Creator.Tween(boxStroke, Creator.Tweens.Fast, {
			Color = Theme.Get("Border"),
			Transparency = 0.72,
		})
		local clean = sanitize(textBox.Text)
		value = clean
		if not live then
			task.spawn(callback, clean)
			el.Changed:Fire(clean)
		end
	end))

	return el
end
end

-- Module: Components/Keybind
__NYX_MODULES["Components/Keybind"] = function(__require)
local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

local UserInputService = Env.Services.UserInputService

local BLACKLISTED_KEYS = {
	[Enum.KeyCode.Unknown] = true,
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
	[Enum.KeyCode.Slash] = true,
	[Enum.KeyCode.Tab] = true,
}

local MODES = { "Toggle", "Hold", "Always" }

return function(section, config)
	config = config or {}
	local value = config.Default or Enum.KeyCode.Unknown
	local mode = config.Mode or (config.Hold and "Hold" or "Toggle")
	local allowMouse = config.AllowMouse ~= false
	local callback = config.Callback or function() end
	local changedCallback = config.ChangedCallback or function() end

	local listening = false
	local activeState = (mode == "Always")

	local el = BaseElement.Create(section, config, { Kind = "Keybind" })
	local row = el.Row

	local layout = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})

	el:BuildTextBlock(layout, 110, config.Icon)

	local rightGroup = Creator.New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = layout,
	})
	Creator.List(rightGroup, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local modeBadge = Creator.Label({
		Name = "ModeTag",
		Text = mode == "Hold" and "HOLD" or (mode == "Always" and "ON" or ""),
		TextSize = 9,
		Weight = "Bold",
		ColorToken = "TextDim",
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = (mode ~= "Toggle"),
		LayoutOrder = 1,
		ZIndex = 7,
		Parent = rightGroup,
	})

	local keyBtn = Creator.New("TextButton", {
		Name = "Keycap",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(38, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 8,
		Parent = rightGroup,
	})
	Theme.Bind(keyBtn, "BackgroundColor3", "InputBg")
	Creator.Corner(keyBtn, 6)
	Creator.Padding(keyBtn, 0, 8, 0, 8)
	local keyStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.68,
		Parent = keyBtn,
	})
	Theme.Bind(keyStroke, "Color", "Border")

	local keyLabel = Creator.Label({
		Text = Env.GetKeyLabel(value),
		TextSize = 11,
		Weight = "SemiBold",
		ColorToken = "Text",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 9,
		Parent = keyBtn,
	})

	local function refreshModeVisual()
		if mode == "Hold" then
			modeBadge.Text = "HOLD"
			modeBadge.Visible = true
		elseif mode == "Always" then
			modeBadge.Text = "ON"
			modeBadge.Visible = true
		else
			modeBadge.Visible = false
		end
	end

	local function set(nextKey, silent)
		listening = false
		if typeof(nextKey) == "string" then
			local ok, enumKey = pcall(function()
				return Enum.KeyCode[nextKey]
			end)
			if ok and enumKey then
				nextKey = enumKey
			end
		end
		value = nextKey or Enum.KeyCode.Unknown
		keyLabel.Text = Env.GetKeyLabel(value)
		Theme.Bind(keyStroke, "Color", "Border", true)
		Creator.Tween(keyStroke, Creator.Tweens.Fast, {
			Color = Theme.Get("Border"),
			Transparency = 0.68,
		})
		if not silent then
			task.spawn(changedCallback, value)
			el.Changed:Fire(value)
		end
		if section.Nyx and section.Nyx._NotifyKeybindChanged then
			section.Nyx:_NotifyKeybindChanged()
		end
	end

	local function get()
		return value
	end

	function el:GetState()
		return mode == "Always" and true or activeState
	end

	function el:SetMode(nextMode)
		if table.find(MODES, nextMode) then
			mode = nextMode
			activeState = (mode == "Always")
			refreshModeVisual()
			if section.Nyx and section.Nyx._NotifyKeybindChanged then
				section.Nyx:_NotifyKeybindChanged()
			end
		end
	end

	el:Register(get, set)

	if config.ShowInHUD ~= false and section.Nyx and section.Nyx._RegisterKeybind then
		local unregister = section.Nyx:_RegisterKeybind({
			Title = config.Title or config.Name or "Keybind",
			GetKey = get,
			GetMode = function()
				return mode
			end,
			GetState = function()
				return el:GetState()
			end,
		})
		section.Janitor:Add(unregister)
	end

	section.Janitor:Add(keyBtn.MouseButton1Click:Connect(function()
		if listening then
			return
		end
		listening = true
		keyLabel.Text = "..."
		Theme.Bind(keyStroke, "Color", "Accent", true)
		Creator.Tween(keyStroke, Creator.Tweens.Fast, {
			Color = Theme.Get("Accent"),
			Transparency = 0.1,
		})
	end))

	section.Janitor:Add(keyBtn.MouseButton2Click:Connect(function()
		local idx = table.find(MODES, mode) or 1
		local nextMode = MODES[(idx % #MODES) + 1]
		el:SetMode(nextMode)
	end))

	local function matchesInput(input)
		if value == nil or value == Enum.KeyCode.Unknown then
			return false
		end
		return input.KeyCode == value or input.UserInputType == value
	end

	section.Janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					set(Enum.KeyCode.Unknown, false)
					return
				end
				if not BLACKLISTED_KEYS[input.KeyCode] then
					set(input.KeyCode, false)
				end
			elseif allowMouse and (
				input.UserInputType == Enum.UserInputType.MouseButton2
				or input.UserInputType == Enum.UserInputType.MouseButton3
			) then
				set(input.UserInputType, false)
			end
			return
		end

		if gameProcessed or UserInputService:GetFocusedTextBox() then
			return
		end

		if matchesInput(input) then
			if mode == "Toggle" then
				activeState = not activeState
				if section.Nyx and section.Nyx._NotifyKeybindChanged then
					section.Nyx:_NotifyKeybindChanged()
				end
				task.spawn(callback, activeState)
			elseif mode == "Hold" then
				activeState = true
				if section.Nyx and section.Nyx._NotifyKeybindChanged then
					section.Nyx:_NotifyKeybindChanged()
				end
				task.spawn(callback, true)
			elseif mode == "Always" then
				task.spawn(callback, true)
			end
		end
	end))

	section.Janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if not listening and mode == "Hold" and activeState and matchesInput(input) then
			activeState = false
			if section.Nyx and section.Nyx._NotifyKeybindChanged then
				section.Nyx:_NotifyKeybindChanged()
			end
			task.spawn(callback, false)
		end
	end))

	return el
end
end

-- Module: Components/Label
__NYX_MODULES["Components/Label"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	if type(config) == "string" then
		config = { Title = config }
	end
	config = config or {}

	local el = BaseElement.Create(section, {
		Title = config.Title or config.Text or "Label",
		Tooltip = config.Tooltip,
	}, {
		Kind = "Label",
		Interactive = false,
		PadTop = 7,
		PadBottom = 7,
	})
	local row = el.Row

	local layout = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(layout, 7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local icon
	if config.Icon and config.Icon ~= "" then
		icon = Creator.Icon(config.Icon, {
			Size = 14,
			ColorToken = config.ColorToken or "TextMuted",
			LayoutOrder = 1,
			ZIndex = 6,
			Parent = layout,
		})
	end

	local label = Creator.Label({
		Text = config.Title or config.Text or "Label",
		TextSize = 12,
		Weight = "Medium",
		ColorToken = config.ColorToken or "TextMuted",
		Size = UDim2.new(1, icon and -21 or 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = layout,
	})
	el._titleLabel = label

	local function set(newText, colorToken)
		label.Text = tostring(newText or "")
		if colorToken and Theme.Get(colorToken) then
			Theme.Unbind(label)
			Theme.Bind(label, "TextColor3", colorToken)
			if icon then
				Theme.Unbind(icon)
				Theme.Bind(icon, "ImageColor3", colorToken)
			end
		end
	end

	local function get()
		return label.Text
	end

	el:Register(get, set)
	return el
end
end

-- Module: Components/Paragraph
__NYX_MODULES["Components/Paragraph"] = function(__require)
local Icons = __require("Core/Icons")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local desc = config.Desc or config.Content or ""
	local imgInput = config.Image or config.Icon
	local imgSize = config.ImageSize or 40
	local buttons = config.Buttons or {}

	local el = BaseElement.Create(section, {
		Title = config.Title or "Info",
		Desc = desc,
		Tooltip = config.Tooltip,
	}, {
		Kind = "Paragraph",
		Interactive = false,
	})
	local row = el.Row

	local container = Creator.New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 9, Enum.FillDirection.Vertical)

	local topRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = container,
	})
	Creator.List(topRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)

	local thumbImg
	if imgInput and imgInput ~= "" then
		local isAssetUrl = type(imgInput) == "string"
			and (imgInput:match("^rbxthumb://") or imgInput:match("^rbxassetid://") or imgInput:match("^https?://"))

		local mediaHolder = Creator.New("Frame", {
			Size = UDim2.fromOffset(imgSize, imgSize),
			BackgroundTransparency = isAssetUrl and 0.1 or 0.2,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = 1,
			ZIndex = 7,
			Parent = topRow,
		})
		Theme.Bind(mediaHolder, "BackgroundColor3", isAssetUrl and "InputBg" or "AccentSoft")
		Creator.Corner(mediaHolder, 8)
		local mediaStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.78,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = mediaHolder,
		})
		Theme.Bind(mediaStroke, "Color", isAssetUrl and "Border" or "Accent")

		thumbImg = Creator.New("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = isAssetUrl and UDim2.fromScale(1, 1) or UDim2.fromOffset(math.floor(imgSize * 0.52), math.floor(imgSize * 0.52)),
			BackgroundTransparency = 1,
			ScaleType = isAssetUrl and Enum.ScaleType.Crop or Enum.ScaleType.Fit,
			ZIndex = 8,
			Parent = mediaHolder,
		})
		if isAssetUrl then
			Creator.Corner(thumbImg, 8)
		else
			Theme.Bind(thumbImg, "ImageColor3", "Accent")
		end
		Icons.Apply(thumbImg, imgInput)
	end

	local textWrap = Creator.New("Frame", {
		Size = UDim2.new(1, (imgInput and imgInput ~= "") and -(imgSize + 10) or 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = topRow,
	})
	Creator.List(textWrap, 3, Enum.FillDirection.Vertical)

	local titleLbl = Creator.Label({
		Text = config.Title or "Info",
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = textWrap,
	})

	local descLbl = Creator.Label({
		Text = desc,
		TextSize = 12,
		Weight = "Regular",
		ColorToken = "TextMuted",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		Visible = desc ~= "",
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = textWrap,
	})

	el._titleLabel = titleLbl
	el._descLabel = descLbl

	if #buttons > 0 then
		local btnBar = Creator.New("Frame", {
			Name = "Buttons",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ZIndex = 7,
			Parent = container,
		})
		local wrapLayout = Creator.New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = btnBar,
		})
		local _ = wrapLayout

		for idx, btnData in ipairs(buttons) do
			local variant = btnData.Variant or "Default"
			local actBtn = Creator.New("TextButton", {
				Name = "InlineBtn_" .. tostring(btnData.Title or idx),
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.fromOffset(0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 0.16,
				BorderSizePixel = 0,
				LayoutOrder = idx,
				ZIndex = 8,
				Parent = btnBar,
			})
			Creator.Corner(actBtn, 7)
			Creator.Padding(actBtn, 0, 11, 0, 11)
			Creator.List(actBtn, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

			if variant == "Accent" then
				Theme.Bind(actBtn, "BackgroundColor3", "AccentSoft")
				local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = actBtn })
				Theme.Bind(st, "Color", "Accent")
			elseif variant == "Danger" then
				Theme.Bind(actBtn, "BackgroundColor3", "DangerSoft")
				local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = actBtn })
				Theme.Bind(st, "Color", "Danger")
			else
				Theme.Bind(actBtn, "BackgroundColor3", "InputBg")
				local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.7, Parent = actBtn })
				Theme.Bind(st, "Color", "Border")
			end

			local textToken = (variant == "Accent" or variant == "Danger") and "Text" or "Text"
			if variant == "Danger" then
				textToken = "Danger"
			end
			if btnData.Icon and btnData.Icon ~= "" then
				Creator.Icon(btnData.Icon, {
					Size = 12,
					ColorToken = textToken,
					LayoutOrder = 1,
					ZIndex = 9,
					Parent = actBtn,
				})
			end
			Creator.Label({
				Text = btnData.Title or "Button",
				TextSize = 11,
				Weight = "SemiBold",
				ColorToken = textToken,
				Size = UDim2.fromOffset(0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				LayoutOrder = 2,
				ZIndex = 9,
				Parent = actBtn,
			})

			section.Janitor:Add(actBtn.MouseEnter:Connect(function()
				Creator.Tween(actBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.04 })
			end))
			section.Janitor:Add(actBtn.MouseLeave:Connect(function()
				Creator.Tween(actBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.16 })
			end))
			section.Janitor:Add(actBtn.MouseButton1Click:Connect(function()
				if btnData.Callback then
					task.spawn(btnData.Callback)
				end
			end))
		end
	end

	function el:SetImage(newImg)
		if thumbImg then
			Icons.Apply(thumbImg, newImg)
		end
	end

	el:Register(function()
		return nil
	end, function() end)

	return el
end
end

-- Module: Components/Segmented
__NYX_MODULES["Components/Segmented"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local options = type(config.Options) == "table" and config.Options or { "Option A", "Option B" }
	local callback = config.Callback or function() end

	local el = BaseElement.Create(section, config, { Kind = "Segmented" })
	local row = el.Row

	local hasHeading = (config.Title and config.Title ~= "") or (config.Desc and config.Desc ~= "")
	local container = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 8, Enum.FillDirection.Vertical)

	if hasHeading then
		local topRow = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 6,
			Parent = container,
		})
		el:BuildTextBlock(topRow, 0, config.Icon)
	end

	local track = Creator.New("Frame", {
		Name = "SegmentedTrack",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 7,
		Parent = container,
	})
	Theme.Bind(track, "BackgroundColor3", "InputBg")
	Creator.Corner(track, 8)
	local trackStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.78,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = track,
	})
	Theme.Bind(trackStroke, "Color", "Border")
	Creator.Padding(track, 3, 3, 3, 3)

	local inner = Creator.New("Frame", {
		Name = "Inner",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = track,
	})

	local activePill = Creator.New("Frame", {
		Name = "ActivePill",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 8,
		Parent = inner,
	})
	Theme.Bind(activePill, "BackgroundColor3", "AccentSoft")
	Creator.Corner(activePill, 6)
	local pillStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.48,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = activePill,
	})
	Theme.Bind(pillStroke, "Color", "Accent")

	local buttonHost = Creator.New("Frame", {
		Name = "Buttons",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Parent = inner,
	})

	local value = config.Default
	if value == nil or not table.find(options, value) then
		value = options[1]
	end

	local buttons = {}

	local function updateVisuals(animated)
		local count = #options
		if count <= 0 then
			activePill.Visible = false
			return
		end
		local selectedIdx = table.find(options, value) or 1
		local goalPos = UDim2.new((selectedIdx - 1) / count, 0, 0, 0)
		local goalSize = UDim2.new(1 / count, 0, 1, 0)
		activePill.Visible = true
		if animated then
			Creator.Spring(activePill, "Pill", {
				Position = goalPos,
				Size = goalSize,
			})
		else
			Creator.SpringSnap(activePill, {
				Position = goalPos,
				Size = goalSize,
			})
		end

		for i, entry in ipairs(buttons) do
			local isActive = (options[i] == value)
			Theme.Bind(entry.Label, "TextColor3", isActive and "Text" or "TextMuted", true)
			Creator.ApplyFont(entry.Label, isActive and "Bold" or "Medium")
			if animated then
				Creator.Tween(entry.Label, Creator.Tweens.Fast, {
					TextColor3 = Theme.Get(isActive and "Text" or "TextMuted"),
				})
			else
				entry.Label.TextColor3 = Theme.Get(isActive and "Text" or "TextMuted")
			end
		end
	end

	local function set(nextVal, silent)
		if not table.find(options, nextVal) then
			if #options > 0 then
				nextVal = options[1]
			else
				return
			end
		end
		local changed = (nextVal ~= value)
		value = nextVal
		updateVisuals(not silent)
		if not silent and changed then
			task.spawn(callback, value)
			el.Changed:Fire(value)
		end
	end

	local function rebuildButtons()
		for _, entry in ipairs(buttons) do
			if entry.Button and entry.Button.Parent then
				entry.Button:Destroy()
			end
		end
		table.clear(buttons)

		local count = #options
		for i, opt in ipairs(options) do
			local optName = tostring(opt)
			local btn = Creator.New("TextButton", {
				Name = "Seg_" .. optName,
				Text = "",
				AutoButtonColor = false,
				Position = UDim2.new((i - 1) / math.max(1, count), 0, 0, 0),
				Size = UDim2.new(1 / math.max(1, count), 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 10,
				Parent = buttonHost,
			})
			local lbl = Creator.Label({
				Name = "Label",
				Text = optName,
				TextSize = 11,
				Weight = (opt == value) and "Bold" or "Medium",
				ColorToken = (opt == value) and "Text" or "TextMuted",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 11,
				Parent = btn,
			})
			table.insert(buttons, { Button = btn, Label = lbl, Value = opt })

			section.Janitor:Add(btn.MouseEnter:Connect(function()
				if opt ~= value then
					Creator.Tween(lbl, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
				end
			end))
			section.Janitor:Add(btn.MouseLeave:Connect(function()
				if opt ~= value then
					Creator.Tween(lbl, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
				end
			end))
			section.Janitor:Add(btn.MouseButton1Click:Connect(function()
				if opt ~= value then
					set(opt, false)
				end
			end))
		end

		updateVisuals(false)
	end

	function el:SetOptions(newOptions, nextDefault)
		if type(newOptions) ~= "table" or #newOptions == 0 then
			return
		end
		options = newOptions
		if nextDefault ~= nil and table.find(options, nextDefault) then
			value = nextDefault
		elseif not table.find(options, value) then
			value = options[1]
		end
		rebuildButtons()
	end

	el:Register(function()
		return value
	end, set)

	rebuildButtons()
	return el
end
end

-- Module: Components/Slider
__NYX_MODULES["Components/Slider"] = function(__require)
local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

local UserInputService = Env.Services.UserInputService

local function snapValue(val, minVal, maxVal, increment)
	local clamped = math.clamp(val, minVal, maxVal)
	if increment > 0 then
		local steps = math.floor(((clamped - minVal) / increment) + 0.5)
		clamped = math.clamp(minVal + (steps * increment), minVal, maxVal)
		-- Avoid floating-point drift like 0.30000000000004
		local decimals = 0
		local strInc = tostring(increment)
		local dotPos = strInc:find("%.")
		if dotPos then
			decimals = #strInc - dotPos
		end
		if decimals > 0 then
			local mult = 10 ^ decimals
			clamped = math.round(clamped * mult) / mult
		end
	end
	return clamped
end

return function(section, config)
	config = config or {}
	local minVal = config.Min or 0
	local maxVal = config.Max or 100
	local increment = config.Increment or 1
	local suffix = config.Suffix or config.ValueName or ""
	local callback = config.Callback or function() end

	local value = snapValue(config.Default ~= nil and config.Default or minVal, minVal, maxVal, increment)

	local el = BaseElement.Create(section, config, { Kind = "Slider" })
	local row = el.Row

	local container = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 8, Enum.FillDirection.Vertical)

	local topRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = container,
	})

	el:BuildTextBlock(topRow, 74, config.Icon)

	-- Editable Value Pill
	local valueBoxWrap = Creator.New("Frame", {
		Name = "ValueBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(64, 22),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = topRow,
	})
	Theme.Bind(valueBoxWrap, "BackgroundColor3", "InputBg")
	Creator.Corner(valueBoxWrap, 6)
	local valStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.72,
		Parent = valueBoxWrap,
	})
	Theme.Bind(valStroke, "Color", "Border")

	local valueBox = Creator.New("TextBox", {
		Name = "ValueInput",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 8,
		Parent = valueBoxWrap,
	})
	Creator.ApplyFont(valueBox, "SemiBold")
	Theme.Bind(valueBox, "TextColor3", "Accent")

	-- Track Area (taller hitbox for smooth touch/mouse)
	local trackHitbox = Creator.New("Frame", {
		Name = "TrackHitbox",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Active = true,
		LayoutOrder = 2,
		ZIndex = 7,
		Parent = container,
	})

	local track = Creator.New("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 7, 0.5, 0),
		Size = UDim2.new(1, -14, 0, 5),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = trackHitbox,
	})
	Theme.Bind(track, "BackgroundColor3", "Divider")
	Creator.Corner(track, 3)

	local fill = Creator.New("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = track,
	})
	Theme.Bind(fill, "BackgroundColor3", "Accent")
	Creator.Corner(fill, 3)

	local thumb = Creator.New("Frame", {
		Name = "Thumb",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = track,
	})
	Creator.Corner(thumb, 8)
	local thumbStroke = Creator.New("UIStroke", {
		Thickness = 2,
		Transparency = 0.1,
		Parent = thumb,
	})
	Theme.Bind(thumbStroke, "Color", "Accent")

	local function formatValue(v)
		if suffix ~= "" then
			return tostring(v) .. " " .. suffix
		end
		return tostring(v)
	end

	local function render(v, animated)
		local span = maxVal - minVal
		local ratio = span > 0 and math.clamp((v - minVal) / span, 0, 1) or 0
		valueBox.Text = formatValue(v)
		if animated then
			Creator.Spring(fill, "Snappy", { Size = UDim2.new(ratio, 0, 1, 0) })
			Creator.Spring(thumb, "Snappy", { Position = UDim2.new(ratio, 0, 0.5, 0) })
		else
			Creator.SpringSnap(fill, { Size = UDim2.new(ratio, 0, 1, 0) })
			Creator.SpringSnap(thumb, { Position = UDim2.new(ratio, 0, 0.5, 0) })
		end
	end

	local function set(nextVal, silent)
		local num = tonumber(nextVal)
		if not num then
			render(value, false)
			return
		end
		local snapped = snapValue(num, minVal, maxVal, increment)
		local changed = (snapped ~= value)
		value = snapped
		render(snapped, true)
		if not silent and (changed or config._forceCallback) then
			task.spawn(callback, snapped)
			el.Changed:Fire(snapped)
		end
	end

	local function get()
		return value
	end

	el:Register(get, set)
	render(value, false)

	local dragging = false
	local function updateFromX(posX)
		local absW = track.AbsoluteSize.X
		if absW <= 0 then
			return
		end
		local ratio = math.clamp((posX - track.AbsolutePosition.X) / absW, 0, 1)
		local raw = minVal + (maxVal - minVal) * ratio
		set(raw, false)
	end

	section.Janitor:Add(trackHitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			Creator.Spring(thumb, "Snappy", { Size = UDim2.fromOffset(17, 17) })
			updateFromX(input.Position.X)
		end
	end))
	section.Janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end))
	section.Janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			Creator.Spring(thumb, "Snappy", { Size = UDim2.fromOffset(14, 14) })
		end
	end))

	section.Janitor:Add(valueBox.Focused:Connect(function()
		valueBox.Text = tostring(value)
		Theme.Bind(valStroke, "Color", "Accent", true)
		valStroke.Color = Theme.Get("Accent")
		valStroke.Transparency = 0.25
	end))
	section.Janitor:Add(valueBox.FocusLost:Connect(function()
		Theme.Bind(valStroke, "Color", "Border", true)
		valStroke.Color = Theme.Get("Border")
		valStroke.Transparency = 0.72
		local parsed = tonumber((valueBox.Text:gsub("[^%d%.%-]", "")))
		if parsed then
			set(parsed, false)
		else
			render(value, false)
		end
	end))

	return el
end
end

-- Module: Components/Toggle
__NYX_MODULES["Components/Toggle"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local value = config.Default == true
	local callback = config.Callback or function() end

	local el = BaseElement.Create(section, config, { Kind = "Toggle" })
	local row = el.Row

	local layout = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})

	el:BuildTextBlock(layout, 54, config.Icon)

	-- Switch Track
	local track = Creator.New("Frame", {
		Name = "SwitchTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = Theme.Get("Divider"),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = layout,
	})
	Creator.Corner(track, 11)
	local trackStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.68,
		Parent = track,
	})
	Theme.Bind(trackStroke, "Color", "Border")

	local knob = Creator.New("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = track,
	})
	Creator.Corner(knob, 8)
	local knobStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.78,
		Parent = knob,
	})
	Theme.Bind(knobStroke, "Color", "Border")

	local hitbox = Creator.New("TextButton", {
		Name = "Hitbox",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = layout,
	})

	local function render(state, animated)
		local targetToken = state and "Accent" or "Divider"
		local targetBg = Theme.Get(targetToken)
		local targetPos = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)

		Theme.Bind(track, "BackgroundColor3", targetToken, animated == true)

		if not animated then
			Creator.SpringSnap(track, { BackgroundColor3 = targetBg })
			Creator.SpringSnap(knob, {
				Position = targetPos,
				Size = UDim2.fromOffset(16, 16),
			})
			return
		end

		Creator.Spring(track, "Smooth", { BackgroundColor3 = targetBg })
		Creator.Spring(knob, "DockPop", { Position = targetPos })
		Creator.Spring(knob, "Snappy", { Size = UDim2.fromOffset(20, 15) }, function()
			if knob.Parent then
				Creator.Spring(knob, "DockPop", { Size = UDim2.fromOffset(16, 16) })
			end
		end)
	end

	local function set(nextVal, silent)
		local boolVal = nextVal == true
		value = boolVal
		render(boolVal, true)
		if not silent then
			task.spawn(callback, boolVal)
			el.Changed:Fire(boolVal)
		end
	end

	local function get()
		return value
	end

	el:Register(get, set)
	render(value, false)

	section.Janitor:Add(hitbox.MouseButton1Click:Connect(function()
		set(not value, false)
	end))

	return el
end
end

-- Module: Core/Config
__NYX_MODULES["Core/Config"] = function(__require)
local Env = __require("Core/Env")

local HttpService = Env.Services.HttpService

local Config = {
	Folder = "NyxUI_Configs",
}

function Config.SetFolder(folderName)
	if type(folderName) == "string" and #folderName > 0 then
		Config.Folder = folderName
	end
end

local function ensureFolder()
	if not Env.IsFolder(Config.Folder) then
		Env.MakeFolder(Config.Folder)
	end
end

local function encodeValue(val)
	local t = typeof(val)
	if t == "Color3" then
		return {
			__type = "Color3",
			r = math.round(val.R * 255),
			g = math.round(val.G * 255),
			b = math.round(val.B * 255),
		}
	elseif t == "EnumItem" then
		if val.EnumType == Enum.KeyCode then
			return { __type = "KeyCode", name = val.Name }
		elseif val.EnumType == Enum.UserInputType then
			return { __type = "UserInputType", name = val.Name }
		end
		return tostring(val)
	elseif t == "table" then
		local out = {}
		for k, v in pairs(val) do
			out[k] = encodeValue(v)
		end
		return out
	elseif t == "boolean" or t == "number" or t == "string" then
		return val
	end
	return nil
end

local function decodeValue(val)
	if type(val) == "table" then
		if val.__type == "Color3" then
			return Color3.fromRGB(val.r or 255, val.g or 255, val.b or 255)
		elseif val.__type == "KeyCode" then
			local ok, enumItem = pcall(function()
				return Enum.KeyCode[val.name]
			end)
			if ok and enumItem then
				return enumItem
			end
			return Enum.KeyCode.Unknown
		elseif val.__type == "UserInputType" then
			local ok, enumItem = pcall(function()
				return Enum.UserInputType[val.name]
			end)
			if ok and enumItem then
				return enumItem
			end
		else
			local out = {}
			for k, v in pairs(val) do
				out[k] = decodeValue(v)
			end
			return out
		end
	end
	return val
end

function Config.Serialize(flags)
	local data = {}
	for flagName, element in pairs(flags) do
		if type(element) == "table" and element.Save ~= false and type(element.Get) == "function" then
			local val = element:Get()
			if val ~= nil then
				data[flagName] = encodeValue(val)
			end
		end
	end
	return HttpService:JSONEncode(data)
end

function Config.Deserialize(jsonStr, flags)
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(jsonStr)
	end)
	if not ok or type(decoded) ~= "table" then
		return false, "Invalid JSON format"
	end

	local applied = 0
	for flagName, rawVal in pairs(decoded) do
		local element = flags[flagName]
		if element and type(element.Set) == "function" then
			local value = decodeValue(rawVal)
			pcall(function()
				element:Set(value)
			end)
			applied += 1
		end
	end
	return true, applied
end

function Config.Save(name, flags)
	if type(name) ~= "string" or #name == 0 then
		return false, "Config name is empty"
	end
	ensureFolder()
	local json = Config.Serialize(flags)
	local ok = Env.WriteFile(Config.Folder .. "/" .. name .. ".json", json)
	return ok, json
end

function Config.Load(name, flags)
	if type(name) ~= "string" or #name == 0 then
		return false, "Config name is empty"
	end
	local path = Config.Folder .. "/" .. name .. ".json"
	if not Env.IsFile(path) then
		return false, "Config file not found"
	end
	local content = Env.ReadFile(path)
	if not content then
		return false, "Failed to read config"
	end
	return Config.Deserialize(content, flags)
end

function Config.Delete(name)
	if type(name) ~= "string" or #name == 0 then
		return false
	end
	local path = Config.Folder .. "/" .. name .. ".json"
	if Env.IsFile(path) then
		return Env.DeleteFile(path)
	end
	return false
end

local B64_ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_DEC = {}
for i = 1, #B64_ALPHA do
	B64_DEC[B64_ALPHA:sub(i, i)] = i - 1
end

local function encodeBase64(data)
	local out = {}
	local n = #data
	for i = 1, n, 3 do
		local a = data:byte(i)
		local b = (i + 1 <= n) and data:byte(i + 1) or 0
		local c = (i + 2 <= n) and data:byte(i + 2) or 0
		local v = bit32.bor(bit32.lshift(a, 16), bit32.lshift(b, 8), c)
		local p1 = bit32.band(bit32.rshift(v, 18), 63) + 1
		local p2 = bit32.band(bit32.rshift(v, 12), 63) + 1
		local p3 = bit32.band(bit32.rshift(v, 6), 63) + 1
		local p4 = bit32.band(v, 63) + 1
		table.insert(out, B64_ALPHA:sub(p1, p1))
		table.insert(out, B64_ALPHA:sub(p2, p2))
		table.insert(out, (i + 1 <= n) and B64_ALPHA:sub(p3, p3) or "=")
		table.insert(out, (i + 2 <= n) and B64_ALPHA:sub(p4, p4) or "=")
	end
	return table.concat(out)
end

local function decodeBase64(input)
	local cleaned = (tostring(input):gsub("%s+", ""))
	if #cleaned == 0 or (#cleaned % 4) ~= 0 then
		return nil
	end
	local out = {}
	for i = 1, #cleaned, 4 do
		local c1 = B64_DEC[cleaned:sub(i, i)]
		local c2 = B64_DEC[cleaned:sub(i + 1, i + 1)]
		local s3 = cleaned:sub(i + 2, i + 2)
		local s4 = cleaned:sub(i + 3, i + 3)
		local c3 = (s3 == "=") and 0 or B64_DEC[s3]
		local c4 = (s4 == "=") and 0 or B64_DEC[s4]
		if c1 == nil or c2 == nil or c3 == nil or c4 == nil then
			return nil
		end
		local v = bit32.bor(bit32.lshift(c1, 18), bit32.lshift(c2, 12), bit32.lshift(c3, 6), c4)
		table.insert(out, string.char(bit32.band(bit32.rshift(v, 16), 255)))
		if s3 ~= "=" then
			table.insert(out, string.char(bit32.band(bit32.rshift(v, 8), 255)))
		end
		if s4 ~= "=" then
			table.insert(out, string.char(bit32.band(v, 255)))
		end
	end
	return table.concat(out)
end

function Config.List()
	ensureFolder()
	local list = {}
	for _, filePath in ipairs(Env.ListFiles(Config.Folder)) do
		local name = tostring(filePath):match("([^\\/]+)%.json$")
		if name and not name:match("^_autoload") and not name:match("^_key") then
			table.insert(list, name)
		end
	end
	table.sort(list)
	return list
end

function Config.Export(name)
	local path = Config.Folder .. "/" .. name .. ".json"
	if not Env.IsFile(path) then
		return nil
	end
	return Env.ReadFile(path)
end

function Config.ExportCode(nameOrFlags)
	local raw
	if type(nameOrFlags) == "table" then
		raw = Config.Serialize(nameOrFlags)
	elseif type(nameOrFlags) == "string" and #nameOrFlags > 0 then
		raw = Config.Export(nameOrFlags)
	end
	if type(raw) ~= "string" or #raw == 0 then
		return nil
	end
	return "NYX1:" .. encodeBase64(raw)
end

function Config.DecodePayload(payload)
	if type(payload) ~= "string" then
		return false, "Empty payload"
	end
	local trimmed = payload:match("^%s*(.-)%s*$") or ""
	if #trimmed == 0 then
		return false, "Empty payload"
	end
	if trimmed:match("^https?://") then
		trimmed = Env.HttpGet(trimmed) or ""
		if #trimmed == 0 then
			return false, "Failed to fetch URL payload"
		end
	end
	if trimmed:sub(1, 5) == "NYX1:" then
		local decoded = decodeBase64(trimmed:sub(6))
		if not decoded then
			return false, "Corrupted share code"
		end
		trimmed = decoded
	end
	local ok = pcall(function()
		return HttpService:JSONDecode(trimmed)
	end)
	if not ok then
		return false, "Payload is not valid JSON"
	end
	return true, trimmed
end

function Config.Import(name, jsonOrCodeOrUrl)
	if type(name) ~= "string" or #name == 0 then
		return false, "Invalid config name"
	end
	local ok, jsonPayload = Config.DecodePayload(jsonOrCodeOrUrl)
	if not ok then
		return false, jsonPayload
	end
	ensureFolder()
	Env.WriteFile(Config.Folder .. "/" .. name .. ".json", jsonPayload)
	return true
end

function Config.ApplyPayload(payload, flags)
	local ok, jsonPayload = Config.DecodePayload(payload)
	if not ok then
		return false, jsonPayload
	end
	return Config.Deserialize(jsonPayload, flags)
end

local function placeAutoLoadFile(placeId)
	local pid = tonumber(placeId) or game.PlaceId
	return Config.Folder .. "/_autoload_" .. tostring(pid) .. ".txt"
end

function Config.SetAutoLoad(name)
	if type(name) ~= "string" or #name == 0 then
		return false
	end
	ensureFolder()
	return Env.WriteFile(Config.Folder .. "/_autoload.txt", name)
end

function Config.GetAutoLoad()
	local path = Config.Folder .. "/_autoload.txt"
	if Env.IsFile(path) then
		return Env.ReadFile(path)
	end
	return nil
end

function Config.ClearAutoLoad()
	local path = Config.Folder .. "/_autoload.txt"
	if Env.IsFile(path) then
		return Env.DeleteFile(path)
	end
	return false
end

function Config.SetPlaceAutoLoad(name, placeId)
	if type(name) ~= "string" or #name == 0 then
		return false
	end
	ensureFolder()
	return Env.WriteFile(placeAutoLoadFile(placeId), name)
end

function Config.GetPlaceAutoLoad(placeId)
	local path = placeAutoLoadFile(placeId)
	if Env.IsFile(path) then
		return Env.ReadFile(path)
	end
	return nil
end

function Config.ClearPlaceAutoLoad(placeId)
	local path = placeAutoLoadFile(placeId)
	if Env.IsFile(path) then
		return Env.DeleteFile(path)
	end
	return false
end

function Config.LoadAutoLoad(flags)
	local placeTarget = Config.GetPlaceAutoLoad()
	if placeTarget and #placeTarget > 0 then
		local ok, res = Config.Load(placeTarget, flags)
		return ok, res, "Place"
	end
	local target = Config.GetAutoLoad()
	if target and #target > 0 then
		local ok, res = Config.Load(target, flags)
		return ok, res, "Global"
	end
	return false, "No autoload configured"
end

return Config
end

-- Module: Core/Creator
__NYX_MODULES["Core/Creator"] = function(__require)
local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Spring = __require("Core/Spring")

local TweenService = Env.Services.TweenService
local UserInputService = Env.Services.UserInputService

local activeTweens = setmetatable({}, { __mode = "k" })

local Creator = {
	Tweens = {
		Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		Smooth = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		Pill = TweenInfo.new(0.26, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		Spring = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		MacOpen = TweenInfo.new(0.32, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		MacClose = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		MacPill = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	},
}

local FONT_WEIGHTS = {
	Regular = Enum.FontWeight.Regular,
	Medium = Enum.FontWeight.Medium,
	SemiBold = Enum.FontWeight.SemiBold,
	Bold = Enum.FontWeight.Bold,
	ExtraBold = Enum.FontWeight.ExtraBold,
}

local FALLBACK_FONTS = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	SemiBold = Enum.Font.GothamSemibold,
	Bold = Enum.Font.GothamBold,
	ExtraBold = Enum.Font.GothamBlack,
}

local cachedFonts = {}

function Creator.Font(weightName)
	local key = weightName or "Regular"
	if cachedFonts[key] then
		return cachedFonts[key]
	end
	local ok, face = pcall(function()
		local base = Font.fromEnum(Enum.Font.BuilderSans)
		base.Weight = FONT_WEIGHTS[key] or Enum.FontWeight.Regular
		return base
	end)
	if ok and face then
		cachedFonts[key] = face
		return face
	end
	local fallback = Font.fromEnum(FALLBACK_FONTS[key] or Enum.Font.Gotham)
	cachedFonts[key] = fallback
	return fallback
end

function Creator.ApplyFont(label, weightName)
	local ok = pcall(function()
		label.FontFace = Creator.Font(weightName)
	end)
	if not ok then
		label.Font = FALLBACK_FONTS[weightName] or Enum.Font.Gotham
	end
	return label
end

function Creator.New(className, props, children)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			if typeof(child) == "Instance" then
				child.Parent = inst
			end
		end
	end
	if props and props.Parent ~= nil then
		inst.Parent = props.Parent
	end
	return inst
end

function Creator.Tween(inst, tweenInfo, goal)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local instTweens = activeTweens[inst]
	if type(goal) == "table" then
		for prop in pairs(goal) do
			Spring.Stop(inst, prop)
			if instTweens and instTweens[prop] then
				pcall(function()
					instTweens[prop]:Cancel()
				end)
				instTweens[prop] = nil
			end
		end
	end
	local tween = TweenService:Create(inst, tweenInfo or Creator.Tweens.Fast, goal)
	if type(goal) == "table" then
		if not instTweens then
			instTweens = {}
			activeTweens[inst] = instTweens
		end
		for prop in pairs(goal) do
			instTweens[prop] = tween
		end
		tween.Completed:Once(function()
			local map = activeTweens[inst]
			if map then
				for prop, t in pairs(map) do
					if t == tween then
						map[prop] = nil
					end
				end
			end
		end)
	end
	tween:Play()
	return tween
end

function Creator.Spring(inst, profileOrName, goal, onComplete)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local instTweens = activeTweens[inst]
	if instTweens and type(goal) == "table" then
		for prop in pairs(goal) do
			if instTweens[prop] then
				pcall(function()
					instTweens[prop]:Cancel()
				end)
				instTweens[prop] = nil
			end
		end
	end
	return Spring.Target(inst, profileOrName, goal, onComplete)
end

function Creator.SpringStop(inst, propName)
	return Spring.Stop(inst, propName)
end

function Creator.SpringSnap(inst, goal)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local instTweens = activeTweens[inst]
	if instTweens and type(goal) == "table" then
		for prop in pairs(goal) do
			if instTweens[prop] then
				pcall(function()
					instTweens[prop]:Cancel()
				end)
				instTweens[prop] = nil
			end
		end
	end
	return Spring.Snap(inst, goal)
end

function Creator.Corner(parent, radius)
	return Creator.New("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
		Parent = parent,
	})
end

function Creator.Padding(parent, top, right, bottom, left)
	local t = top or 8
	local r = right ~= nil and right or t
	local b = bottom ~= nil and bottom or t
	local l = left ~= nil and left or r
	return Creator.New("UIPadding", {
		PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r),
		PaddingBottom = UDim.new(0, b),
		PaddingLeft = UDim.new(0, l),
		Parent = parent,
	})
end

function Creator.List(parent, gap, fillDir, hAlign, vAlign)
	return Creator.New("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap or 6),
		FillDirection = fillDir or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		Parent = parent,
	})
end

function Creator.SpecularStroke(parent, thickness, topAlpha, bottomAlpha, tokenName)
	local stroke = Creator.New("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Transparency = 0,
		Parent = parent,
	})
	Theme.Bind(stroke, "Color", tokenName or "Border")

	local tTop = topAlpha ~= nil and topAlpha or 0.62
	local tMid = math.clamp((tTop + (bottomAlpha or 0.92)) * 0.52, 0, 1)
	local tBot = bottomAlpha ~= nil and bottomAlpha or 0.92

	Creator.New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, tTop),
			NumberSequenceKeypoint.new(0.45, tMid),
			NumberSequenceKeypoint.new(1, tBot),
		}),
		Parent = stroke,
	})

	return stroke
end

function Creator.SyncSize(wrapper, content, janitor)
	local function sync()
		local sz = content.AbsoluteSize
		wrapper.Size = UDim2.fromOffset(sz.X, sz.Y)
	end
	local conn = content:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
	if janitor then
		janitor:Add(conn)
	end
	task.defer(sync)
	return nil
end

function Creator.DropShadow()
	return nil
end

function Creator.BindShadowToContent(wrapper, content, _, _, janitor)
	return Creator.SyncSize(wrapper, content, janitor)
end

function Creator.AmbientGlow(parent, tokenName)
	local glow = Creator.New("ImageLabel", {
		Name = "AmbientGlow",
		Position = UDim2.new(0, -80, 0, -90),
		Size = UDim2.new(0, 320, 0, 220),
		BackgroundTransparency = 1,
		Image = "rbxassetid://6014261993",
		ImageTransparency = 0.93,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
		Parent = parent,
	})
	Theme.Bind(glow, "ImageColor3", tokenName or "Accent")
	return glow
end

function Creator.Label(props)
	props = props or {}
	local weight = props.Weight or "Regular"
	local token = props.ColorToken or "Text"
	local lbl = Creator.New("TextLabel", {
		Name = props.Name or "Label",
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.new(1, 0, 0, 18),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.None,
		Text = props.Text or "",
		TextSize = props.TextSize or 13,
		TextTransparency = props.TextTransparency or 0,
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left,
		TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center,
		TextWrapped = props.TextWrapped == true,
		TextTruncate = props.TextTruncate or Enum.TextTruncate.None,
		RichText = props.RichText ~= false,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or 1,
	})
	Creator.ApplyFont(lbl, weight)
	if props.TextColor3 then
		lbl.TextColor3 = props.TextColor3
	else
		Theme.Bind(lbl, "TextColor3", token)
	end
	if props.Parent then
		lbl.Parent = props.Parent
	end
	return lbl
end

function Creator.Icon(iconInput, props)
	props = props or {}
	local size = props.Size or 16
	local img = Creator.New("ImageLabel", {
		Name = props.Name or "Icon",
		BackgroundTransparency = 1,
		Size = typeof(size) == "UDim2" and size or UDim2.fromOffset(size, size),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		ImageTransparency = props.ImageTransparency or 0,
		ScaleType = Enum.ScaleType.Fit,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or 1,
	})
	if props.ImageColor3 then
		img.ImageColor3 = props.ImageColor3
	else
		Theme.Bind(img, "ImageColor3", props.ColorToken or "TextMuted")
	end
	if iconInput and iconInput ~= "" then
		Icons.Apply(img, iconInput)
	end
	if props.Parent then
		img.Parent = props.Parent
	end
	return img
end

function Creator.MakeDraggable(handle, target, janitor, onClickWithoutDrag, options)
	options = options or {}
	local smooth = options.Smooth ~= false
	local clamp = options.Clamp ~= false
	local dragging = false
	local startMouse = Vector2.zero
	local startPos = UDim2.new()
	local maxDelta = 0
	local activeType = nil
	local lastClampedPos = target.Position

	local function clampPosition(rawPos)
		if not clamp then
			return rawPos
		end
		local vp = Env.GetViewportSize()
		local sz = target.AbsoluteSize
		local anc = target.AnchorPoint
		local margin = 8
		if vp.X <= 0 or vp.Y <= 0 or sz.X <= 0 or sz.Y <= 0 then
			return rawPos
		end
		local curX = rawPos.X.Scale * vp.X + rawPos.X.Offset
		local curY = rawPos.Y.Scale * vp.Y + rawPos.Y.Offset
		local minX = margin + anc.X * sz.X
		local maxX = math.max(minX, vp.X - margin - (1 - anc.X) * sz.X)
		local minY = margin + anc.Y * sz.Y
		local maxY = math.max(minY, vp.Y - margin - (1 - anc.Y) * sz.Y)
		local clampedX = math.clamp(curX, minX, maxX)
		local clampedY = math.clamp(curY, minY, maxY)
		return UDim2.fromOffset(math.round(clampedX), math.round(clampedY))
	end

	janitor:Add(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeType = input.UserInputType
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
			lastClampedPos = target.Position
			maxDelta = 0
		end
	end))

	janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMouse
			local dist = delta.Magnitude
			if dist > maxDelta then
				maxDelta = dist
			end
			if dist >= 2 then
				local nextPos = clampPosition(UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				))
				lastClampedPos = nextPos
				if smooth then
					Creator.Spring(target, "Drag", { Position = nextPos })
				else
					target.Position = nextPos
				end
			end
		end
	end))

	janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if activeType == input.UserInputType or input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
				if onClickWithoutDrag and maxDelta < 6 then
					onClickWithoutDrag()
				elseif options.OnDragEnd and maxDelta >= 2 then
					options.OnDragEnd(lastClampedPos)
				end
			end
		end
	end))
end

local function isAncestryVisible(inst)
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

function Creator.AttachTooltip(trigger, text, tooltipController, janitor)
	if not tooltipController or type(text) ~= "string" or #text == 0 then
		return
	end
	local hovered = false
	local delayThread = nil

	local function cancelHover()
		hovered = false
		if delayThread then
			pcall(task.cancel, delayThread)
			delayThread = nil
		end
		tooltipController:Hide(trigger)
	end

	janitor:Add(trigger.MouseEnter:Connect(function()
		hovered = true
		local epochAtEnter = tooltipController._epoch or 0
		if delayThread then
			pcall(task.cancel, delayThread)
		end
		delayThread = task.delay(0.35, function()
			if hovered and (tooltipController._epoch or 0) == epochAtEnter and isAncestryVisible(trigger) then
				tooltipController:Show(text, trigger)
			end
		end)
	end))

	janitor:Add(trigger.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			cancelHover()
		end
	end))

	janitor:Add(trigger.MouseLeave:Connect(cancelHover))
end

return Creator
end

-- Module: Core/Env
__NYX_MODULES["Core/Env"] = function(__require)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local StatsService = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local Env = {
	Services = {
		Players = Players,
		UserInputService = UserInputService,
		TweenService = TweenService,
		RunService = RunService,
		HttpService = HttpService,
		GuiService = GuiService,
		Stats = StatsService,
		Workspace = Workspace,
	},
	IsStudio = RunService:IsStudio(),
}

local function resolveGlobal(name)
	local ok, val = pcall(function()
		local envTable = getfenv and getfenv(0) or _G
		if envTable and envTable[name] ~= nil then
			return envTable[name]
		end
		return _G[name]
	end)
	if ok then
		return val
	end
	return nil
end

function Env.GetLocalPlayer()
	local plr = Players.LocalPlayer
	if not plr and Env.IsStudio then
		plr = Players:GetPlayers()[1]
	end
	return plr
end

function Env.GetGuiParent()
	if Env.IsStudio then
		local player = Env.GetLocalPlayer()
		if player then
			local pGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 5)
			if pGui then
				return pGui
			end
		end
		return game:GetService("StarterGui")
	end

	local gethuiFn = resolveGlobal("gethui")
	if type(gethuiFn) == "function" then
		local ok, target = pcall(gethuiFn)
		if ok and typeof(target) == "Instance" then
			return target
		end
	end

	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		return coreGui
	end

	local player = Env.GetLocalPlayer()
	return player and player:WaitForChild("PlayerGui", 5)
end

function Env.ProtectGui(gui)
	if Env.IsStudio or typeof(gui) ~= "Instance" then
		return
	end
	local synTable = resolveGlobal("syn")
	if type(synTable) == "table" and type(synTable.protect_gui) == "function" then
		pcall(synTable.protect_gui, gui)
	end
end

function Env.MountGui(name)
	local parent = Env.GetGuiParent()
	if parent then
		for _, child in ipairs(parent:GetChildren()) do
			if child:IsA("ScreenGui") and child.Name == name then
				pcall(function()
					child:Destroy()
				end)
			end
		end
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 100
	pcall(function()
		screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)

	Env.ProtectGui(screenGui)
	screenGui.Parent = parent
	return screenGui
end

function Env.IsTouchDevice()
	local ok, preferred = pcall(function()
		return UserInputService.PreferredInput
	end)
	if ok and preferred ~= nil then
		local okEnum, touchEnum = pcall(function()
			return Enum.PreferredInput.Touch
		end)
		if okEnum and preferred == touchEnum then
			return true
		end
		local okKbEnum, kbEnum = pcall(function()
			return Enum.PreferredInput.KeyboardAndMouse
		end)
		if okKbEnum and preferred == kbEnum then
			return false
		end
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function Env.GetViewportSize()
	local cam = Workspace.CurrentCamera
	if cam and cam.ViewportSize.X >= 100 and cam.ViewportSize.Y >= 100 then
		return cam.ViewportSize
	end
	return Vector2.new(1280, 720)
end

function Env.IsCompactViewport()
	local vp = Env.GetViewportSize()
	return Env.IsTouchDevice() or vp.X < 760 or vp.Y < 500
end

function Env.OnInputOrViewportChanged(janitor, callback)
	pcall(function()
		janitor:Add(UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(callback))
	end)

	local camConn
	local function bindCamera()
		if camConn then
			camConn:Disconnect()
			camConn = nil
		end
		local cam = Workspace.CurrentCamera
		if cam then
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(callback)
			janitor:Add(camConn)
		end
	end
	bindCamera()
	janitor:Add(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		bindCamera()
		callback()
	end))
end

local KEY_LABEL_ALIASES = {
	RightControl = "RCtrl",
	LeftControl = "LCtrl",
	RightShift = "RShift",
	LeftShift = "LShift",
	RightAlt = "RAlt",
	LeftAlt = "LAlt",
	MouseButton1 = "MB1",
	MouseButton2 = "MB2",
	MouseButton3 = "MB3",
	Backspace = "Bksp",
	Return = "Enter",
	Escape = "Esc",
	Space = "Space",
	Unknown = "None",
}

function Env.GetKeyLabel(key)
	if key == nil then
		return "None"
	end
	local name = typeof(key) == "EnumItem" and key.Name or tostring(key)
	if KEY_LABEL_ALIASES[name] then
		return KEY_LABEL_ALIASES[name]
	end
	if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
		local ok, str = pcall(function()
			return UserInputService:GetStringForKeyCode(key)
		end)
		if ok and type(str) == "string" and #str > 0 and #str <= 4 and not str:match("^%s+$") then
			return str:upper()
		end
	end
	return name
end

-- Virtual Filesystem Fallback (for Roblox Studio or sandboxed environments)
local virtualFolders = {}
local virtualFiles = {}

local fsIsFolder = resolveGlobal("isfolder")
local fsMakeFolder = resolveGlobal("makefolder")
local fsIsFile = resolveGlobal("isfile")
local fsReadFile = resolveGlobal("readfile")
local fsWriteFile = resolveGlobal("writefile")
local fsListFiles = resolveGlobal("listfiles")
local fsDelFile = resolveGlobal("delfile")

Env.HasRealFS = not Env.IsStudio
	and type(fsIsFolder) == "function"
	and type(fsMakeFolder) == "function"
	and type(fsIsFile) == "function"
	and type(fsReadFile) == "function"
	and type(fsWriteFile) == "function"
	and type(fsListFiles) == "function"
	and type(fsDelFile) == "function"

local function normPath(p)
	return (tostring(p):gsub("\\", "/"):gsub("/+", "/"):gsub("/$", ""))
end

function Env.IsFolder(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok, res = pcall(fsIsFolder, p)
		if ok then
			return res == true
		end
	end
	return virtualFolders[p] == true
end

function Env.MakeFolder(path)
	local p = normPath(path)
	if Env.HasRealFS then
		pcall(fsMakeFolder, p)
	end
	virtualFolders[p] = true
end

function Env.IsFile(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok, res = pcall(fsIsFile, p)
		if ok then
			return res == true
		end
	end
	return virtualFiles[p] ~= nil
end

function Env.ReadFile(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok, res = pcall(fsReadFile, p)
		if ok and type(res) == "string" then
			return res
		end
	end
	return virtualFiles[p]
end

function Env.WriteFile(path, content)
	local p = normPath(path)
	local str = tostring(content)
	if Env.HasRealFS then
		local ok = pcall(fsWriteFile, p, str)
		if ok then
			return true
		end
	end
	virtualFiles[p] = str
	return true
end

function Env.DeleteFile(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok = pcall(fsDelFile, p)
		if ok then
			return true
		end
	end
	virtualFiles[p] = nil
	return true
end

function Env.ListFiles(folder)
	local dir = normPath(folder)
	if Env.HasRealFS then
		local ok, list = pcall(fsListFiles, dir)
		if ok and type(list) == "table" then
			return list
		end
	end
	local out = {}
	local prefix = dir .. "/"
	for path in pairs(virtualFiles) do
		if path:sub(1, #prefix) == prefix then
			table.insert(out, path)
		end
	end
	table.sort(out)
	return out
end

function Env.CopyToClipboard(text)
	local fn = resolveGlobal("setclipboard") or resolveGlobal("toclipboard")
	if type(fn) == "function" then
		local ok = pcall(fn, tostring(text))
		return ok
	end
	return false
end

function Env.HttpGet(url)
	if Env.IsStudio then
		return nil
	end
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" then
		return body
	end
	local req = resolveGlobal("request") or resolveGlobal("http_request")
	if type(req) == "function" then
		local okReq, res = pcall(req, { Url = url, Method = "GET" })
		if okReq and type(res) == "table" and type(res.Body) == "string" then
			return res.Body
		end
	end
	return nil
end

function Env.LoadLuaString(code)
	local loader = resolveGlobal("loadstring")
	if type(loader) ~= "function" then
		return nil
	end
	local ok, fn = pcall(loader, code)
	if ok and type(fn) == "function" then
		return fn
	end
	return nil
end

return Env
end

-- Module: Core/Icons
__NYX_MODULES["Core/Icons"] = function(__require)
local Env = __require("Core/Env")

local Icons = {
	RemoteURL = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua",
	_remoteCache = nil,
	_loading = false,
	_pending = {},
}

-- Verified Core Lucide Icons (embedded for instant 0ms loading in Studio & Standalone)
Icons.Core = {
	["activity"] = "rbxassetid://94212016861936",
	["arrow-down-a-z"] = "rbxassetid://99554596207900",
	["arrow-right"] = "rbxassetid://113692007244654",
	["arrow-up-right"] = "rbxassetid://129280608535523",
	["bell"] = "rbxassetid://97392696311902",
	["bell-ring"] = "rbxassetid://94612128913941",
	["bookmark"] = "rbxassetid://121093149326239",
	["box"] = "rbxassetid://101768155599700",
	["calendar"] = "rbxassetid://114792700814035",
	["check"] = "rbxassetid://93898873302694",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-left"] = "rbxassetid://73780377692148",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-up"] = "rbxassetid://122444883127455",
	["circle-alert"] = "rbxassetid://83898160590116",
	["circle-check"] = "rbxassetid://85262178816537",
	["circle-x"] = "rbxassetid://76821953846248",
	["clock"] = "rbxassetid://121808839832144",
	["code"] = "rbxassetid://107380207681249",
	["cog"] = "rbxassetid://116544501716299",
	["command"] = "rbxassetid://93648221906330",
	["compass"] = "rbxassetid://115123411028382",
	["copy"] = "rbxassetid://78979572434545",
	["corner-down-right"] = "rbxassetid://86512767702085",
	["cpu"] = "rbxassetid://77549309870247",
	["crosshair"] = "rbxassetid://134242818164054",
	["crown"] = "rbxassetid://127843403295538",
	["database"] = "rbxassetid://126791525623846",
	["diamond"] = "rbxassetid://105846996304890",
	["download"] = "rbxassetid://134814648082393",
	["droplet"] = "rbxassetid://100597455015098",
	["ellipsis"] = "rbxassetid://140019550645825",
	["ellipsis-vertical"] = "rbxassetid://117978708573781",
	["expand"] = "rbxassetid://137492887754537",
	["external-link"] = "rbxassetid://129331830773832",
	["eye"] = "rbxassetid://100033680381365",
	["eye-off"] = "rbxassetid://135928786788378",
	["feather"] = "rbxassetid://91872927606406",
	["file"] = "rbxassetid://74748492079329",
	["file-text"] = "rbxassetid://90496405707281",
	["flame"] = "rbxassetid://98218034436456",
	["folder"] = "rbxassetid://80846616596607",
	["funnel"] = "rbxassetid://108829540827529",
	["gauge"] = "rbxassetid://110273524101447",
	["gem"] = "rbxassetid://112904952151156",
	["ghost"] = "rbxassetid://113822048130017",
	["globe"] = "rbxassetid://114238209622913",
	["grid-2x2"] = "rbxassetid://99050491897640",
	["grip-horizontal"] = "rbxassetid://136255899715930",
	["grip-vertical"] = "rbxassetid://137183678565296",
	["hash"] = "rbxassetid://82890331678520",
	["heart"] = "rbxassetid://116559368303288",
	["house"] = "rbxassetid://98755624629571",
	["info"] = "rbxassetid://124560466474914",
	["key"] = "rbxassetid://96510194465420",
	["keyboard"] = "rbxassetid://121474456068237",
	["key-round"] = "rbxassetid://83619031955390",
	["layers"] = "rbxassetid://81973586053257",
	["layout-grid"] = "rbxassetid://81344910161871",
	["leaf"] = "rbxassetid://119951075637174",
	["link"] = "rbxassetid://131607023382430",
	["list"] = "rbxassetid://113179976918783",
	["list-filter"] = "rbxassetid://103321376129527",
	["lock"] = "rbxassetid://134724289526879",
	["lock-open"] = "rbxassetid://93597915325122",
	["log-out"] = "rbxassetid://84895399304975",
	["map"] = "rbxassetid://95107167260947",
	["map-pin"] = "rbxassetid://84279202219901",
	["maximize"] = "rbxassetid://76045941763188",
	["maximize-2"] = "rbxassetid://73085922906397",
	["menu"] = "rbxassetid://77021539815611",
	["minimize"] = "rbxassetid://121304296213645",
	["minimize-2"] = "rbxassetid://116269596042539",
	["minus"] = "rbxassetid://118026365011536",
	["monitor"] = "rbxassetid://72664649203050",
	["moon"] = "rbxassetid://83380517901735",
	["mouse-pointer"] = "rbxassetid://72322454962935",
	["move"] = "rbxassetid://116138709011735",
	["package"] = "rbxassetid://97261141732706",
	["paintbrush"] = "rbxassetid://125572663700289",
	["palette"] = "rbxassetid://86350350950064",
	["panel-left"] = "rbxassetid://97419752870313",
	["panel-left-close"] = "rbxassetid://126579818823552",
	["panel-left-open"] = "rbxassetid://111075816195767",
	["panel-right"] = "rbxassetid://116365035443156",
	["pin"] = "rbxassetid://120978111007514",
	["pipette"] = "rbxassetid://133167932934404",
	["plus"] = "rbxassetid://111774323017047",
	["power"] = "rbxassetid://96479131758775",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["rocket"] = "rbxassetid://87412317685854",
	["save"] = "rbxassetid://126116963775616",
	["search"] = "rbxassetid://121018724060431",
	["settings"] = "rbxassetid://80758916183665",
	["shield"] = "rbxassetid://110987169760162",
	["shield-check"] = "rbxassetid://87354736164608",
	["shrink"] = "rbxassetid://90953687918880",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["sliders-vertical"] = "rbxassetid://101190569086853",
	["smartphone"] = "rbxassetid://96623008834511",
	["sparkles"] = "rbxassetid://138635884129147",
	["star"] = "rbxassetid://136141469398409",
	["sun"] = "rbxassetid://110150589884127",
	["sword"] = "rbxassetid://124448418211665",
	["swords"] = "rbxassetid://81872698913435",
	["tag"] = "rbxassetid://129104970103940",
	["target"] = "rbxassetid://87563802520297",
	["terminal"] = "rbxassetid://106783148545356",
	["trash"] = "rbxassetid://106723740584310",
	["trash-2"] = "rbxassetid://109843431391323",
	["triangle-alert"] = "rbxassetid://125920361880643",
	["type"] = "rbxassetid://133543553793564",
	["upload"] = "rbxassetid://138212042425501",
	["user"] = "rbxassetid://81589895647169",
	["users"] = "rbxassetid://115398113982385",
	["volume-2"] = "rbxassetid://89344380902620",
	["volume-x"] = "rbxassetid://139252359189540",
	["wand-sparkles"] = "rbxassetid://82546429942392",
	["wifi"] = "rbxassetid://104669375183960",
	["wind"] = "rbxassetid://114551690399915",
	["wrench"] = "rbxassetid://112148279212860",
	["x"] = "rbxassetid://110786993356448",
	["zap"] = "rbxassetid://130551565616516",
}

Icons.Aliases = {
	["home"] = "house",
	["alert-triangle"] = "triangle-alert",
	["alert-circle"] = "circle-alert",
	["check-circle"] = "circle-check",
	["x-circle"] = "circle-x",
	["unlock"] = "lock-open",
	["filter"] = "funnel",
	["more-horizontal"] = "ellipsis",
	["more-vertical"] = "ellipsis-vertical",
	["sliders"] = "sliders-horizontal",
	["grid"] = "grid-2x2",
	["wand-2"] = "wand-sparkles",
	["sort-asc"] = "arrow-down-a-z",
}

function Icons.SetSource(url)
	if type(url) == "string" and #url > 0 then
		Icons.RemoteURL = url
		Icons._remoteCache = nil
	end
end

function Icons.Register(name, assetOrTable)
	if type(name) == "string" then
		Icons.Core[name:lower()] = assetOrTable
	end
end

local function applyIconValue(imageLabel, data)
	if typeof(imageLabel) ~= "Instance" then
		return
	end

	if type(data) == "table" then
		imageLabel.Image = data.Image or data[1] or ""
		imageLabel.ImageRectSize = data.ImageRectSize or data[2] or Vector2.zero
		imageLabel.ImageRectOffset = data.ImageRectPosition or data.ImageRectOffset or data[3] or Vector2.zero
		imageLabel.ScaleType = Enum.ScaleType.Fit
	elseif type(data) == "string" then
		imageLabel.Image = data
		imageLabel.ImageRectSize = Vector2.zero
		imageLabel.ImageRectOffset = Vector2.zero
		imageLabel.ScaleType = Enum.ScaleType.Fit
	end
end

function Icons.IsAsset(iconInput)
	if type(iconInput) == "number" then
		return true
	end
	if type(iconInput) ~= "string" or iconInput == "" then
		return false
	end
	return iconInput:match("^rbxassetid://") ~= nil
		or iconInput:match("^rbxthumb://") ~= nil
		or iconInput:match("^https?://") ~= nil
		or iconInput:match("^%d+$") ~= nil
end

function Icons.Resolve(iconInput)
	if iconInput == nil or iconInput == "" then
		return nil
	end
	if type(iconInput) == "table" then
		return iconInput
	end
	if type(iconInput) == "number" then
		return "rbxassetid://" .. tostring(iconInput)
	end
	if type(iconInput) ~= "string" then
		return nil
	end

	if iconInput:match("^rbxassetid://") or iconInput:match("^rbxthumb://") or iconInput:match("^https?://") then
		return iconInput
	end
	if iconInput:match("^%d+$") then
		return "rbxassetid://" .. iconInput
	end

	local key = iconInput:lower():gsub("^lucide:", "")
	local resolvedKey = Icons.Aliases[key] or key

	if Icons.Core[resolvedKey] then
		return Icons.Core[resolvedKey]
	end
	if Icons.Core[key] then
		return Icons.Core[key]
	end

	if Icons._remoteCache then
		return Icons._remoteCache[resolvedKey] or Icons._remoteCache[key]
	end

	return nil
end

local function loadRemotePack()
	if Icons._loading or Icons._remoteCache ~= nil then
		return
	end
	Icons._loading = true
	task.spawn(function()
		local body = Env.HttpGet(Icons.RemoteURL)
		if type(body) == "string" and #body > 0 then
			local fn = Env.LoadLuaString(body)
			if fn then
				local ok, data = pcall(fn)
				if ok and type(data) == "table" then
					Icons._remoteCache = data
					for _, item in ipairs(Icons._pending) do
						local found = Icons.Resolve(item.Key)
						if found then
							pcall(applyIconValue, item.Label, found)
						end
					end
					table.clear(Icons._pending)
					Icons._loading = false
					return
				end
			end
		end
		Icons._remoteCache = {}
		table.clear(Icons._pending)
		Icons._loading = false
	end)
end

function Icons.Apply(imageLabel, iconInput)
	if typeof(imageLabel) ~= "Instance" then
		return false
	end
	local resolved = Icons.Resolve(iconInput)
	if resolved then
		applyIconValue(imageLabel, resolved)
		return true
	end

	if type(iconInput) == "string" and #iconInput > 0 then
		if not Icons._remoteCache then
			table.insert(Icons._pending, {
				Label = imageLabel,
				Key = iconInput,
			})
			loadRemotePack()
		end
	end
	imageLabel.Image = ""
	return false
end

return Icons
end

-- Module: Core/Janitor
__NYX_MODULES["Core/Janitor"] = function(__require)
local Janitor = {}
Janitor.__index = Janitor

local function cleanupItem(item, methodName)
	local itemType = typeof(item)
	if methodName then
		if itemType == "table" or itemType == "Instance" then
			local fn = item[methodName]
			if type(fn) == "function" then
				pcall(fn, item)
			end
		end
		return
	end

	if itemType == "RBXScriptConnection" then
		if item.Connected then
			pcall(function()
				item:Disconnect()
			end)
		end
	elseif itemType == "Instance" then
		pcall(function()
			item:Destroy()
		end)
	elseif itemType == "thread" then
		pcall(task.cancel, item)
	elseif itemType == "function" then
		pcall(item)
	elseif itemType == "table" then
		if type(item.Destroy) == "function" then
			pcall(item.Destroy, item)
		elseif type(item.Disconnect) == "function" then
			pcall(item.Disconnect, item)
		elseif type(item.Clean) == "function" then
			pcall(item.Clean, item)
		end
	end
end

function Janitor.new()
	return setmetatable({
		_items = {},
		_cleaning = false,
	}, Janitor)
end

function Janitor:Add(item, methodName)
	if item == nil then
		return item
	end
	table.insert(self._items, {
		Item = item,
		Method = methodName,
	})
	return item
end

function Janitor:Remove(item)
	for i = #self._items, 1, -1 do
		if self._items[i].Item == item then
			table.remove(self._items, i)
		end
	end
end

function Janitor:Clean()
	if self._cleaning then
		return
	end
	self._cleaning = true
	for i = #self._items, 1, -1 do
		local entry = self._items[i]
		self._items[i] = nil
		cleanupItem(entry.Item, entry.Method)
	end
	self._cleaning = false
end

function Janitor:Destroy()
	self:Clean()
end

return Janitor
end

-- Module: Core/Signal
__NYX_MODULES["Core/Signal"] = function(__require)
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_listeners = {},
	}, Signal)
end

function Signal:Connect(callback)
	assert(type(callback) == "function", "[NyxUI.Signal] Callback must be a function")
	local entry = {
		Callback = callback,
		Connected = true,
	}
	table.insert(self._listeners, entry)

	local connection = { Connected = true }
	function connection.Disconnect()
		if not connection.Connected then
			return
		end
		connection.Connected = false
		entry.Connected = false
		local idx = table.find(self._listeners, entry)
		if idx then
			table.remove(self._listeners, idx)
		end
	end
	connection.Destroy = connection.Disconnect

	return connection
end

function Signal:Once(callback)
	local conn
	conn = self:Connect(function(...)
		if conn then
			conn:Disconnect()
		end
		callback(...)
	end)
	return conn
end

function Signal:Fire(...)
	if #self._listeners == 0 then
		return
	end
	local snapshot = table.clone(self._listeners)
	for _, entry in ipairs(snapshot) do
		if entry.Connected then
			task.spawn(entry.Callback, ...)
		end
	end
end

function Signal:Destroy()
	for _, entry in ipairs(self._listeners) do
		entry.Connected = false
	end
	table.clear(self._listeners)
end

return Signal
end

-- Module: Core/Spring
__NYX_MODULES["Core/Spring"] = function(__require)
local Env = __require("Core/Env")

local RunService = Env.Services.RunService

local Spring = {
	Presets = {
		Snappy = { Frequency = 28, Damping = 1.0 },
		Smooth = { Frequency = 18, Damping = 1.0 },
		MacOpen = { Frequency = 17, Damping = 0.96 },
		MacClose = { Frequency = 22, Damping = 1.0 },
		FadeIn = { Frequency = 19, Damping = 1.0 },
		FadeOut = { Frequency = 24, Damping = 1.0 },
		DockPop = { Frequency = 20, Damping = 0.86 },
		Drag = { Frequency = 36, Damping = 1.0 },
		Pill = { Frequency = 22, Damping = 0.92 },
	},
}

local tracks = {}
local activeCount = 0
local loopConn = nil

local function resolveProfile(profileOrName)
	if type(profileOrName) == "string" and Spring.Presets[profileOrName] then
		return Spring.Presets[profileOrName]
	end
	if type(profileOrName) == "table" then
		return {
			Frequency = math.max(1, tonumber(profileOrName.Frequency) or 22),
			Damping = math.max(0.2, tonumber(profileOrName.Damping) or 1.0),
		}
	end
	return Spring.Presets.Snappy
end

local function stepChannel(x, v, target, freq, damp, dt)
	local offset = x - target
	local nextX, nextV

	if damp >= 0.999 then
		if damp <= 1.001 then
			local decay = math.exp(-freq * dt)
			local c = v + freq * offset
			nextX = target + (offset + c * dt) * decay
			nextV = (v - c * freq * dt) * decay
		else
			local za = -freq * damp
			local zb = freq * math.sqrt(damp * damp - 1)
			local z1 = za - zb
			local z2 = za + zb
			local e1 = math.exp(z1 * dt)
			local e2 = math.exp(z2 * dt)
			local c1 = (v - offset * z2) / (z1 - z2)
			local c2 = offset - c1
			nextX = target + c1 * e1 + c2 * e2
			nextV = c1 * z1 * e1 + c2 * z2 * e2
		end
	else
		local f = freq * damp
		local alpha = freq * math.sqrt(1 - damp * damp)
		local decay = math.exp(-f * dt)
		local cosA = math.cos(alpha * dt)
		local sinA = math.sin(alpha * dt)
		local c = (v + f * offset) / alpha
		nextX = target + decay * (offset * cosA + c * sinA)
		nextV = decay * ((c * alpha - offset * f) * cosA - (offset * alpha + c * f) * sinA)
	end

	if nextX ~= nextX or nextV ~= nextV then
		return target, 0
	end
	return nextX, nextV
end

local function decomposeValue(val)
	local t = typeof(val)
	if t == "number" then
		return "number", { val }, { 0.002 }, { 0.015 }
	elseif t == "UDim2" then
		return "UDim2", { val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset }, { 0.0004, 0.2, 0.0004, 0.2 }, { 0.004, 1.5, 0.004, 1.5 }
	elseif t == "Color3" then
		return "Color3", { val.R, val.G, val.B }, { 0.002, 0.002, 0.002 }, { 0.02, 0.02, 0.02 }
	elseif t == "Vector2" then
		return "Vector2", { val.X, val.Y }, { 0.15, 0.15 }, { 1.5, 1.5 }
	end
	return nil
end

local function composeValue(kind, c)
	if kind == "number" then
		return c[1]
	elseif kind == "UDim2" then
		return UDim2.new(c[1], c[2], c[3], c[4])
	elseif kind == "Color3" then
		return Color3.new(math.clamp(c[1], 0, 1), math.clamp(c[2], 0, 1), math.clamp(c[3], 0, 1))
	elseif kind == "Vector2" then
		return Vector2.new(c[1], c[2])
	end
	return nil
end

local function disconnectIfIdle()
	if activeCount <= 0 and loopConn then
		loopConn:Disconnect()
		loopConn = nil
		activeCount = 0
	end
end

local function removePropTrack(instMap, prop)
	local tr = instMap[prop]
	if tr then
		if tr.group then
			tr.group.cancelled = true
			tr.group = nil
		end
		instMap[prop] = nil
		activeCount = math.max(0, activeCount - 1)
	end
end

local function stepAll(rawDt)
	local dt = math.clamp(rawDt, 0.0001, 0.05)
	local completedCallbacks = {}

	for inst, instMap in pairs(tracks) do
		if typeof(inst) ~= "Instance" or inst.Parent == nil then
			for prop in pairs(instMap) do
				removePropTrack(instMap, prop)
			end
			tracks[inst] = nil
			continue
		end

		local anyLeft = false
		for prop, tr in pairs(instMap) do
			local settled = true
			for i = 1, #tr.cur do
				local nx, nv = stepChannel(tr.cur[i], tr.vel[i], tr.tgt[i], tr.freq, tr.damp, dt)
				if math.abs(nx - tr.tgt[i]) > tr.eps[i] or math.abs(nv) > tr.velEps[i] then
					settled = false
				else
					nx = tr.tgt[i]
					nv = 0
				end
				tr.cur[i] = nx
				tr.vel[i] = nv
			end

			local finalVal = composeValue(tr.kind, tr.cur)
			if finalVal ~= nil then
				pcall(function()
					inst[prop] = finalVal
				end)
			end

			if settled then
				local grp = tr.group
				tr.group = nil
				instMap[prop] = nil
				activeCount = math.max(0, activeCount - 1)
				if grp and not grp.cancelled then
					grp.remaining -= 1
					if grp.remaining <= 0 and type(grp.callback) == "function" then
						table.insert(completedCallbacks, grp.callback)
					end
				end
			else
				anyLeft = true
			end
		end

		if not anyLeft then
			tracks[inst] = nil
		end
	end

	disconnectIfIdle()

	for _, cb in ipairs(completedCallbacks) do
		task.spawn(cb)
	end
end

local function ensureLoop()
	if not loopConn and activeCount > 0 then
		loopConn = RunService.RenderStepped:Connect(stepAll)
	end
end

function Spring.Target(inst, profileOrName, goals, onComplete)
	if typeof(inst) ~= "Instance" or type(goals) ~= "table" then
		return
	end
	local prof = resolveProfile(profileOrName)
	local group = type(onComplete) == "function" and { remaining = 0, callback = onComplete, cancelled = false } or nil

	local instMap = tracks[inst]
	if not instMap then
		instMap = {}
	end

	local addedAny = false
	for prop, targetVal in pairs(goals) do
		local tgtKind, tgtChannels, eps, velEps = decomposeValue(targetVal)
		if not tgtKind then
			pcall(function()
				inst[prop] = targetVal
			end)
			continue
		end

		local existing = instMap[prop]
		local curChannels, velChannels
		if existing and existing.kind == tgtKind then
			curChannels = existing.cur
			velChannels = existing.vel
			if existing.group then
				existing.group.cancelled = true
				existing.group = nil
			end
		else
			local ok, rawCur = pcall(function()
				return inst[prop]
			end)
			local curKind, parsedCur = nil, nil
			if ok then
				curKind, parsedCur = decomposeValue(rawCur)
			end
			if curKind == tgtKind and parsedCur then
				curChannels = parsedCur
			else
				curChannels = table.clone(tgtChannels)
			end
			velChannels = table.create(#tgtChannels, 0)
			if not existing then
				activeCount += 1
			end
		end

		local alreadyAtTarget = true
		for i = 1, #tgtChannels do
			if math.abs(curChannels[i] - tgtChannels[i]) > eps[i] or math.abs(velChannels[i]) > velEps[i] then
				alreadyAtTarget = false
				break
			end
		end

		if alreadyAtTarget then
			if existing then
				instMap[prop] = nil
				activeCount = math.max(0, activeCount - 1)
			else
				activeCount = math.max(0, activeCount - 1)
			end
			pcall(function()
				inst[prop] = targetVal
			end)
			continue
		end

		instMap[prop] = {
			kind = tgtKind,
			cur = curChannels,
			vel = velChannels,
			tgt = tgtChannels,
			eps = eps,
			velEps = velEps,
			freq = prof.Frequency,
			damp = prof.Damping,
			group = group,
		}
		if group then
			group.remaining += 1
		end
		addedAny = true
	end

	if next(instMap) ~= nil then
		tracks[inst] = instMap
	else
		tracks[inst] = nil
	end

	if addedAny then
		ensureLoop()
	else
		disconnectIfIdle()
		if group and not group.cancelled and group.remaining == 0 then
			task.defer(group.callback)
		end
	end
end

function Spring.Stop(inst, propName)
	local instMap = tracks[inst]
	if not instMap then
		return
	end
	if propName ~= nil then
		removePropTrack(instMap, propName)
		if next(instMap) == nil then
			tracks[inst] = nil
		end
	else
		for prop in pairs(instMap) do
			removePropTrack(instMap, prop)
		end
		tracks[inst] = nil
	end
	disconnectIfIdle()
end

function Spring.Snap(inst, goals)
	if typeof(inst) ~= "Instance" or type(goals) ~= "table" then
		return
	end
	for prop, val in pairs(goals) do
		Spring.Stop(inst, prop)
		pcall(function()
			inst[prop] = val
		end)
	end
end

function Spring.IsActive()
	return activeCount > 0
end

function Spring.ActiveCount()
	return activeCount
end

function Spring.DestroyAll()
	for inst, instMap in pairs(tracks) do
		for prop in pairs(instMap) do
			removePropTrack(instMap, prop)
		end
		tracks[inst] = nil
	end
	activeCount = 0
	disconnectIfIdle()
end

return Spring
end

-- Module: Core/Theme
__NYX_MODULES["Core/Theme"] = function(__require)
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
end

-- Module: Layout/Section
__NYX_MODULES["Layout/Section"] = function(__require)
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local Section = {}
Section.__index = Section

-- Component registry populated at module init via Section._RegisterComponent
Section._Components = {}

function Section._RegisterComponent(name, ctor)
	Section._Components[name] = ctor
end

function Section.new(tab, config)
	config = config or {}

	local self = setmetatable({
		Tab = tab,
		Window = tab.Window,
		Nyx = tab.Window.Nyx,
		Janitor = Janitor.new(),
		Title = config.Title or config.Name or "Section",
		Icon = config.Icon or "",
		Side = config.Side or "Auto",
		Collapsed = config.Collapsed == true or config.Folded == true,
		ElementCount = 0,
	}, Section)

	tab.Janitor:Add(self.Janitor)

	local root = Creator.New("Frame", {
		Name = "Section_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Card"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 4,
	})
	Theme.Bind(root, "BackgroundColor3", "CardBg")
	Creator.Corner(root, 11)
	Creator.SpecularStroke(root, 1, 0.62, 0.90, "Border")
	self.Root = root
	self.Janitor:Add(root)

	Creator.List(root, 0, Enum.FillDirection.Vertical)

	-- Header Button
	local header = Creator.New("TextButton", {
		Name = "Header",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = root,
	})

	local headerLeft = Creator.New("Frame", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -72, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = header,
	})
	Creator.List(headerLeft, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	if self.Icon ~= "" then
		Creator.Icon(self.Icon, {
			Size = 15,
			ColorToken = "Accent",
			LayoutOrder = 1,
			ZIndex = 5,
			Parent = headerLeft,
		})
	end

	local titleLabel = Creator.Label({
		Name = "SectionTitle",
		Text = self.Title,
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.new(1, self.Icon ~= "" and -24 or 0, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = headerLeft,
	})
	self._titleLabel = titleLabel

	local headerRight = Creator.New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(48, 22),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = header,
	})
	Creator.List(headerRight, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local countPill = Creator.New("Frame", {
		Name = "CountPill",
		Size = UDim2.fromOffset(22, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = headerRight,
	})
	Theme.Bind(countPill, "BackgroundColor3", "ElementBg")
	Creator.Corner(countPill, 6)
	Creator.Padding(countPill, 0, 5, 0, 5)
	local countLabel = Creator.Label({
		Text = "0",
		TextSize = 10,
		Weight = "SemiBold",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 5,
		Parent = countPill,
	})
	self._countPill = countPill
	self._countLabel = countLabel

	local chevron = Creator.Icon("chevron-down", {
		Size = 14,
		ColorToken = "TextMuted",
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = headerRight,
	})
	chevron.Rotation = self.Collapsed and -90 or 0
	self._chevron = chevron

	-- Divider under Header
	local divider = Creator.New("Frame", {
		Name = "HeaderDivider",
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.68,
		BorderSizePixel = 0,
		Visible = not self.Collapsed,
		LayoutOrder = 2,
		ZIndex = 4,
		Parent = root,
	})
	Theme.Bind(divider, "BackgroundColor3", "Divider")
	self._divider = divider

	-- Body Container
	local body = Creator.New("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not self.Collapsed,
		LayoutOrder = 3,
		ZIndex = 4,
		Parent = root,
	})
	Creator.Padding(body, 8, 8, 9, 8)
	Creator.List(body, 6, Enum.FillDirection.Vertical)
	self.Body = body

	self.Janitor:Add(header.MouseButton1Click:Connect(function()
		self:SetCollapsed(not self.Collapsed)
	end))

	self.Janitor:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(root, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Card") })
	end))

	return self
end

function Section:SetCollapsed(collapsed, instant)
	local nextState = collapsed == true
	if self.Collapsed == nextState then
		return
	end
	self.Collapsed = nextState

	if not nextState and self.Tab.Accordion then
		for _, other in ipairs(self.Tab.Sections) do
			if other ~= self and not other.Collapsed then
				other:SetCollapsed(true, false)
			end
		end
	end

	self.Body.Visible = not nextState
	self._divider.Visible = not nextState

	if instant then
		Creator.SpringSnap(self._chevron, {
			Rotation = nextState and -90 or 0,
		})
	else
		Creator.Spring(self._chevron, "Snappy", {
			Rotation = nextState and -90 or 0,
		})
	end
end

function Section:_OnElementAdded(title, desc, highlightFn)
	self.ElementCount += 1
	self._countLabel.Text = tostring(self.ElementCount)
	self._countPill.Visible = true

	if title and title ~= "" then
		self.Window:_RegisterSearchItem({
			Title = title,
			Desc = desc or "",
			Tab = self.Tab,
			Section = self,
			FocusFn = function()
				self.Window:SelectTab(self.Tab)
				self.Tab:SelectSectionFilter(self)
				self:SetCollapsed(false, true)
				if highlightFn then
					highlightFn()
				end
			end,
		})
	end
end

local function makeComponentCaller(componentName)
	return function(self, config, ...)
		local ctor = Section._Components[componentName]
		assert(ctor, "[NyxUI.Section] Component not registered: " .. tostring(componentName))
		return ctor(self, config, ...)
	end
end

Section.AddToggle = makeComponentCaller("Toggle")
Section.AddButton = makeComponentCaller("Button")
Section.AddSlider = makeComponentCaller("Slider")
Section.AddDropdown = makeComponentCaller("Dropdown")
Section.AddInput = makeComponentCaller("Input")
Section.AddTextbox = Section.AddInput
Section.AddKeybind = makeComponentCaller("Keybind")
Section.AddBind = Section.AddKeybind
Section.AddColorpicker = makeComponentCaller("Colorpicker")
Section.AddSegmented = makeComponentCaller("Segmented")
Section.AddSegment = Section.AddSegmented
Section.AddParagraph = makeComponentCaller("Paragraph")
Section.AddLabel = makeComponentCaller("Label")
Section.AddDivider = makeComponentCaller("Divider")

return Section
end

-- Module: Layout/Tab
__NYX_MODULES["Layout/Tab"] = function(__require)
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")
local Section = __require("Layout/Section")

local Tab = {}
Tab.__index = Tab

local TWO_COL_THRESHOLD = 460

function Tab.new(window, config)
	config = config or {}

	local self = setmetatable({
		Window = window,
		Janitor = Janitor.new(),
		Title = config.Title or config.Name or "Tab",
		Icon = config.Icon or "layers",
		Accordion = config.Accordion == true,
		Sections = {},
		ActiveFilter = "All",
		_pills = {},
		_pillButtons = {},
		_pillHighlightQueued = false,
		_directSection = nil,
		_compactSidebar = false,
		_active = false,
	}, Tab)

	window.Janitor:Add(self.Janitor)

	-- Sidebar Navigation Button
	local navBtn = Creator.New("TextButton", {
		Name = "Tab_" .. self.Title,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = #window.Tabs + 1,
		ZIndex = 5,
		Parent = window._tabList,
	})
	Theme.Bind(navBtn, "BackgroundColor3", "ElementBg")
	Creator.Corner(navBtn, 8)
	self._navButton = navBtn

	local navIcon = Creator.Icon(self.Icon, {
		Size = 16,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 11, 0.5, 0),
		ColorToken = "TextMuted",
		ZIndex = 6,
		Parent = navBtn,
	})
	self._navIcon = navIcon

	local navLabel = Creator.Label({
		Name = "Title",
		Text = self.Title,
		TextSize = 13,
		Weight = "Medium",
		ColorToken = "TextMuted",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -40, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
		Parent = navBtn,
	})
	self._navLabel = navLabel

	self.Janitor:Add(navBtn.MouseEnter:Connect(function()
		if not self._active then
			Creator.Tween(navBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.55 })
			Creator.Tween(navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Text") })
			Creator.Tween(navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
		end
	end))
	self.Janitor:Add(navBtn.MouseLeave:Connect(function()
		if not self._active then
			Creator.Tween(navBtn, Creator.Tweens.Fast, { BackgroundTransparency = 1 })
			Creator.Tween(navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
			Creator.Tween(navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
		end
	end))
	self.Janitor:Add(navBtn.MouseButton1Click:Connect(function()
		window:SelectTab(self)
	end))

	-- Tab Content Page (CanvasGroup for silky tab crossfade)
	local page = Creator.New("CanvasGroup", {
		Name = "Page_" .. self.Title,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = window.ContentHost,
	})
	self.Page = page
	self.Janitor:Add(page)

	-- Auto Section Pill Bar (shown automatically when >= 2 sections exist)
	local pillBar = Creator.New("Frame", {
		Name = "SectionPillBar",
		Size = UDim2.new(1, -7, 0, 36),
		Position = UDim2.fromOffset(1, 1),
		BackgroundTransparency = Theme.GetSurfaceAlpha("PillBar"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Visible = false,
		ZIndex = 5,
		Parent = page,
	})
	Theme.Bind(pillBar, "BackgroundColor3", "CardBg")
	Creator.Corner(pillBar, 9)
	Creator.SpecularStroke(pillBar, 1, 0.65, 0.92, "Border")
	self._pillBar = pillBar

	local pillScroll = Creator.New("ScrollingFrame", {
		Name = "PillScroll",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = pillBar,
	})
	Creator.Corner(pillScroll, 9)

	local pillHighlight = Creator.New("Frame", {
		Name = "PillHighlight",
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(46, 28),
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = pillScroll,
	})
	Theme.Bind(pillHighlight, "BackgroundColor3", "AccentSoft")
	Creator.Corner(pillHighlight, 7)
	local hlStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = pillHighlight,
	})
	Theme.Bind(hlStroke, "Color", "Accent")
	self._pillHighlight = pillHighlight

	local pillList = Creator.New("Frame", {
		Name = "PillList",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = pillScroll,
	})
	Creator.Padding(pillList, 4, 5, 4, 5)
	Creator.List(pillList, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	self._pillList = pillList

	-- Content Scrolling Area
	local scroll = Creator.New("ScrollingFrame", {
		Name = "SectionScroll",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = page,
	})
	Theme.Bind(scroll, "ScrollBarImageColor3", "Divider")
	self.Scroll = scroll

	local gridFrame = Creator.New("Frame", {
		Name = "GridContainer",
		Size = UDim2.new(1, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = scroll,
	})
	Creator.Padding(gridFrame, 2, 1, 12, 1)
	self._gridFrame = gridFrame

	local leftCol = Creator.New("Frame", {
		Name = "LeftColumn",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gridFrame,
	})
	Creator.List(leftCol, 10, Enum.FillDirection.Vertical)
	self._leftCol = leftCol

	local rightCol = Creator.New("Frame", {
		Name = "RightColumn",
		Position = UDim2.new(0.5, 5, 0, 0),
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gridFrame,
	})
	Creator.List(rightCol, 10, Enum.FillDirection.Vertical)
	self._rightCol = rightCol

	local singleCol = Creator.New("Frame", {
		Name = "SingleColumn",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gridFrame,
	})
	Creator.List(singleCol, 10, Enum.FillDirection.Vertical)
	self._singleCol = singleCol

	-- Create default "All" pill (hidden until >= 2 sections)
	self:_CreatePill("All", "All", "layout-grid", 0)

	self.Janitor:Add(window.OnContentWidthChanged:Connect(function()
		self:_Reflow()
		if self.ActiveFilter ~= nil then
			self:_MovePillHighlight(self._pillButtons[self.ActiveFilter], true)
		end
	end))

	self.Janitor:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(pillBar, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("PillBar") })
	end))

	return self
end

function Tab:_SetSidebarCompact(compact)
	self._compactSidebar = compact == true
	self._navLabel.Visible = not self._compactSidebar
	if self._compactSidebar then
		self._navIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		self._navIcon.Position = UDim2.fromScale(0.5, 0.5)
	else
		self._navIcon.AnchorPoint = Vector2.new(0, 0.5)
		self._navIcon.Position = UDim2.new(0, 11, 0.5, 0)
	end
end

function Tab:_SetActive(active, instant)
	self._active = active == true
	if self._active then
		self.Page.Visible = true
		self._navButton.BackgroundTransparency = 1
		Theme.Bind(self._navIcon, "ImageColor3", "Accent", true)
		Theme.Bind(self._navLabel, "TextColor3", "Text", true)
		if instant then
			self._navIcon.ImageColor3 = Theme.Get("Accent")
			self._navLabel.TextColor3 = Theme.Get("Text")
		else
			Creator.Tween(self._navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Accent") })
			Creator.Tween(self._navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
		end
		Creator.ApplyFont(self._navLabel, "Bold")

		if not instant then
			Creator.SpringSnap(self.Page, { GroupTransparency = 0.72 })
			Creator.Spring(self.Page, "FadeIn", { GroupTransparency = 0 })
			Creator.SpringSnap(self._gridFrame, { Position = UDim2.fromOffset(0, 8) })
			Creator.Spring(self._gridFrame, "Smooth", { Position = UDim2.fromOffset(0, 0) })
		else
			Creator.SpringSnap(self.Page, { GroupTransparency = 0 })
		end
		self:_Reflow()
		self:_MovePillHighlight(self._pillButtons[self.ActiveFilter], true)
	else
		self.Page.Visible = false
		Theme.Bind(self._navIcon, "ImageColor3", "TextMuted", true)
		Theme.Bind(self._navLabel, "TextColor3", "TextMuted", true)
		if instant then
			self._navIcon.ImageColor3 = Theme.Get("TextMuted")
			self._navLabel.TextColor3 = Theme.Get("TextMuted")
		else
			Creator.Tween(self._navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
			Creator.Tween(self._navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
		end
		Creator.ApplyFont(self._navLabel, "Medium")
	end
end

function Tab:_CreatePill(key, title, iconName, order)
	local pillBtn = Creator.New("TextButton", {
		Name = "Pill_" .. tostring(title),
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 7,
		Parent = self._pillList,
	})
	Creator.Corner(pillBtn, 7)
	Creator.Padding(pillBtn, 0, 8, 0, 8)
	Creator.List(pillBtn, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	local pIcon
	if iconName and iconName ~= "" then
		pIcon = Creator.Icon(iconName, {
			Size = 12,
			ColorToken = "TextMuted",
			LayoutOrder = 1,
			ZIndex = 7,
			Parent = pillBtn,
		})
	end

	local pText = Creator.Label({
		Text = title,
		TextSize = 12,
		Weight = "SemiBold",
		ColorToken = "TextMuted",
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 7,
		Parent = pillBtn,
	})

	local pillObj = {
		Key = key,
		Button = pillBtn,
		Icon = pIcon,
		Label = pText,
	}
	self._pillButtons[key] = pillObj
	table.insert(self._pills, pillObj)

	self.Janitor:Add(pillBtn.MouseButton1Click:Connect(function()
		self:SelectSectionFilter(key)
	end))

	self.Janitor:Add(pillBtn.MouseEnter:Connect(function()
		if self.ActiveFilter ~= key then
			Creator.Tween(pText, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
			if pIcon then
				Creator.Tween(pIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Text") })
			end
		end
	end))
	self.Janitor:Add(pillBtn.MouseLeave:Connect(function()
		if self.ActiveFilter ~= key then
			Creator.Tween(pText, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
			if pIcon then
				Creator.Tween(pIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
			end
		end
	end))

	return pillObj
end

function Tab:_MovePillHighlight(pillObj, instant)
	if not pillObj or not pillObj.Button or not self._pillBar.Visible then
		return
	end
	if self._pillHighlightQueued and not instant then
		return
	end
	self._pillHighlightQueued = true
	task.defer(function()
		self._pillHighlightQueued = false
		if not self.Page.Parent or not self._pillBar.Visible then
			return
		end
		local relX = pillObj.Button.AbsolutePosition.X - self._pillList.AbsolutePosition.X
		local width = pillObj.Button.AbsoluteSize.X
		if width <= 0 then
			return
		end
		if not self._pillHighlight.Visible or instant then
			Creator.SpringSnap(self._pillHighlight, {
				Position = UDim2.fromOffset(relX, 4),
				Size = UDim2.fromOffset(width, 28),
			})
			self._pillHighlight.Visible = true
		else
			Creator.Spring(self._pillHighlight, "Pill", {
				Position = UDim2.fromOffset(relX, 4),
				Size = UDim2.fromOffset(width, 28),
			})
		end
	end)
end

function Tab:SelectSectionFilter(filterKey, instant)
	self.ActiveFilter = filterKey
	for _, pill in ipairs(self._pills) do
		local selected = (pill.Key == filterKey)
		local labelToken = selected and "Text" or "TextMuted"
		Theme.Bind(pill.Label, "TextColor3", labelToken, true)
		if instant then
			pill.Label.TextColor3 = Theme.Get(labelToken)
		else
			Creator.Tween(pill.Label, Creator.Tweens.Fast, {
				TextColor3 = Theme.Get(labelToken),
			})
		end
		if pill.Icon then
			local iconToken = selected and "Accent" or "TextMuted"
			Theme.Bind(pill.Icon, "ImageColor3", iconToken, true)
			if instant then
				pill.Icon.ImageColor3 = Theme.Get(iconToken)
			else
				Creator.Tween(pill.Icon, Creator.Tweens.Fast, {
					ImageColor3 = Theme.Get(iconToken),
				})
			end
		end
		if selected then
			self:_MovePillHighlight(pill, instant)
		end
	end

	if filterKey ~= "All" and type(filterKey) == "table" then
		filterKey:SetCollapsed(false, true)
	end

	self.Scroll.CanvasPosition = Vector2.zero
	self:_Reflow()

	if not instant then
		Creator.SpringSnap(self._gridFrame, { Position = UDim2.fromOffset(0, 6) })
		Creator.Spring(self._gridFrame, "Smooth", { Position = UDim2.fromOffset(0, 0) })
	end
end

function Tab:_Reflow()
	local total = #self.Sections
	local showBar = total >= 2

	self._pillBar.Visible = showBar
	if showBar then
		self.Scroll.Position = UDim2.fromOffset(0, 44)
		self.Scroll.Size = UDim2.new(1, 0, 1, -44)
	else
		self.Scroll.Position = UDim2.fromOffset(0, 0)
		self.Scroll.Size = UDim2.fromScale(1, 1)
	end

	if total == 0 then
		return
	end

	local contentWidth = self.Window.ContentHost.AbsoluteSize.X
	if contentWidth <= 0 then
		contentWidth = 520
	end

	-- Specific Section Focused View (Zero Scroll, Full Width)
	if self.ActiveFilter ~= "All" and type(self.ActiveFilter) == "table" then
		self._leftCol.Visible = false
		self._rightCol.Visible = false
		self._singleCol.Visible = true

		for _, sec in ipairs(self.Sections) do
			if sec == self.ActiveFilter then
				sec.Root.Visible = true
				sec.Root.LayoutOrder = 1
				sec.Root.Parent = self._singleCol
			else
				sec.Root.Visible = false
				if not sec.Root.Parent then
					sec.Root.Parent = self._singleCol
				end
			end
		end
		return
	end

	-- "All" View: Single Column if only 1 section OR narrow/Mobile viewport
	if total == 1 or contentWidth < TWO_COL_THRESHOLD then
		self._leftCol.Visible = false
		self._rightCol.Visible = false
		self._singleCol.Visible = true

		for idx, sec in ipairs(self.Sections) do
			sec.Root.Visible = true
			sec.Root.LayoutOrder = idx
			sec.Root.Parent = self._singleCol
		end
		return
	end

	-- "All" View: Adaptive 2-Column Grid
	self._leftCol.Visible = true
	self._rightCol.Visible = true
	self._singleCol.Visible = false

	local leftCount = 0
	local rightCount = 0
	for idx, sec in ipairs(self.Sections) do
		sec.Root.Visible = true
		sec.Root.LayoutOrder = idx

		local side = sec.Side
		if side == "Left" then
			sec.Root.Parent = self._leftCol
			leftCount += 1
		elseif side == "Right" then
			sec.Root.Parent = self._rightCol
			rightCount += 1
		else
			if leftCount <= rightCount then
				sec.Root.Parent = self._leftCol
				leftCount += 1
			else
				sec.Root.Parent = self._rightCol
				rightCount += 1
			end
		end
	end
end

function Tab:AddSection(config)
	config = config or {}
	local sec = Section.new(self, config)
	table.insert(self.Sections, sec)

	self:_CreatePill(sec, sec.Title, sec.Icon, #self.Sections)
	if self.ActiveFilter == "All" then
		self:SelectSectionFilter("All", true)
	else
		self:_Reflow()
	end

	return sec
end

function Tab:_EnsureDirectSection()
	if not self._directSection then
		self._directSection = self:AddSection({
			Title = self.Title,
			Icon = self.Icon,
			Side = "Left",
		})
	end
	return self._directSection
end

-- Forward direct element calls on Tab cleanly
for _, methodName in ipairs({
	"AddToggle",
	"AddButton",
	"AddSlider",
	"AddDropdown",
	"AddInput",
	"AddTextbox",
	"AddKeybind",
	"AddBind",
	"AddColorpicker",
	"AddSegmented",
	"AddSegment",
	"AddParagraph",
	"AddLabel",
	"AddDivider",
}) do
	Tab[methodName] = function(self, ...)
		local sec = self:_EnsureDirectSection()
		return sec[methodName](sec, ...)
	end
end

return Tab
end

-- Module: Layout/Window
__NYX_MODULES["Layout/Window"] = function(__require)
local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Signal = __require("Core/Signal")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")
local Tab = __require("Layout/Tab")

local UserInputService = Env.Services.UserInputService

local Window = {}
Window.__index = Window

local SIDEBAR_EXPANDED = 172
local SIDEBAR_COLLAPSED = 58

local function normalizeMinimizeMode(mode)
	if type(mode) == "string" then
		local lower = mode:lower()
		if lower == "logo" or lower == "icon" then
			return "Logo"
		end
	end
	return "Pill"
end

local function toScalePos(pos)
	local vp = Env.GetViewportSize()
	local vx = math.max(1, vp.X)
	local vy = math.max(1, vp.Y)
	return UDim2.fromScale((pos.X.Scale * vx + pos.X.Offset) / vx, (pos.Y.Scale * vy + pos.Y.Offset) / vy)
end

local function applyBrandLogo(imgLabel, imgCorner, iconInput, tintOpt)
	Icons.Apply(imgLabel, iconInput)
	local isAsset = Icons.IsAsset(iconInput)
	local shouldTint
	if tintOpt ~= nil then
		shouldTint = tintOpt == true
	else
		shouldTint = not isAsset
	end

	if shouldTint then
		Theme.Bind(imgLabel, "ImageColor3", "Accent")
		imgLabel.Size = UDim2.fromOffset(20, 20)
		imgLabel.ScaleType = Enum.ScaleType.Fit
		imgCorner.CornerRadius = UDim.new(0, 0)
	else
		Theme.Unbind(imgLabel)
		imgLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
		imgLabel.Size = UDim2.fromOffset(26, 26)
		imgLabel.ScaleType = Enum.ScaleType.Crop
		imgCorner.CornerRadius = UDim.new(0, 13)
	end
end

local function applyMiniLogo(imgLabel, imgCorner, tileFrame, iconInput, tintOpt, lucidePx, assetPx, assetRadius)
	Icons.Apply(imgLabel, iconInput)
	local isAsset = Icons.IsAsset(iconInput)
	local shouldTint
	if tintOpt ~= nil then
		shouldTint = tintOpt == true
	else
		shouldTint = not isAsset
	end

	if shouldTint then
		Theme.Bind(imgLabel, "ImageColor3", "Accent")
		imgLabel.Size = UDim2.fromOffset(lucidePx, lucidePx)
		imgLabel.ScaleType = Enum.ScaleType.Fit
		imgCorner.CornerRadius = UDim.new(0, 0)
		tileFrame.BackgroundTransparency = 0.25
	else
		Theme.Unbind(imgLabel)
		imgLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
		imgLabel.Size = UDim2.fromOffset(assetPx, assetPx)
		imgLabel.ScaleType = Enum.ScaleType.Crop
		imgCorner.CornerRadius = UDim.new(0, assetRadius)
		tileFrame.BackgroundTransparency = 1
	end
end

function Window.new(Nyx, config)
	config = config or {}

	local self = setmetatable({
		Nyx = Nyx,
		Janitor = Janitor.new(),
		Tabs = {},
		ActiveTab = nil,
		SearchItems = {},
		Title = config.Title or "Nyx UI",
		Subtitle = config.Subtitle or "Modern Glass Interface",
		Version = config.Version or "v1.0",
		Icon = config.Logo or config.Icon or "sparkles",
		IconTint = config.IconTint,
		_customMiniIcon = config.MinimizeIcon or config.MiniIcon,
		_customMiniIconTint = config.MinimizeIconTint,
		MinimizeMode = config.MinimizeMode ~= nil and normalizeMinimizeMode(config.MinimizeMode) or (Env.IsTouchDevice() and "Logo" or "Pill"),
		ToggleKey = config.ToggleKey ~= nil and config.ToggleKey or Enum.KeyCode.RightControl,
		ConfirmClose = config.ConfirmClose ~= false,
		Minimized = false,
		SidebarCollapsed = config.CompactSidebar == true,
		Destroyed = false,
		OnContentWidthChanged = Signal.new(),
		_pillUpdateQueued = false,
		_animId = 0,
	}, Window)

	Nyx.Janitor:Add(self.Janitor)
	self.Janitor:Add(self.OnContentWidthChanged)

	if config.Theme and Theme.Presets[config.Theme] then
		Theme.CurrentName = config.Theme
	end
	if config.Acrylic ~= nil then
		Theme.Acrylic = config.Acrylic == true
	end
	if type(config.Opacity) == "number" then
		Theme.Opacity = math.clamp(config.Opacity, 0, 0.5)
	end
	if config.ConfigFolder then
		Nyx.Config.SetFolder(config.ConfigFolder)
	end

	local vp = Env.GetViewportSize()
	local isCompact = Env.IsCompactViewport()
	local minW = (config.MinSize and config.MinSize.X) or 440
	local minH = (config.MinSize and config.MinSize.Y) or 300
	local maxW = (config.MaxSize and config.MaxSize.X) or 980
	local maxH = (config.MaxSize and config.MaxSize.Y) or 720

	local defaultSize = config.Size or (isCompact and UDim2.fromOffset(math.clamp(vp.X - 36, 340, 560), math.clamp(vp.Y - 48, 280, 380)) or UDim2.fromOffset(760, 490))
	local initW = math.clamp(defaultSize.X.Offset, 320, math.max(320, vp.X - 24))
	local initH = math.clamp(defaultSize.Y.Offset, 260, math.max(260, vp.Y - 24))
	self.LastSize = UDim2.fromOffset(initW, initH)
	self.LastPos = UDim2.fromScale(0.5, 0.5)

	if (isCompact or vp.X < 620) and config.CompactSidebar == nil then
		self.SidebarCollapsed = true
	end

	local rootGui = Nyx:_EnsureGui()

	local windowRoot = Creator.New("Frame", {
		Name = "NyxWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = self.LastSize,
		Position = self.LastPos,
		BackgroundTransparency = 1,
		Visible = true,
		ZIndex = 2,
		Parent = rootGui,
	})
	self.Root = windowRoot
	self.Janitor:Add(windowRoot)

	local windowScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = windowRoot,
	})
	self._windowScale = windowScale

	local windowCanvas = Creator.New("CanvasGroup", {
		Name = "WindowCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = windowRoot,
	})
	self._windowCanvas = windowCanvas

	local shell = Creator.New("Frame", {
		Name = "GlassShell",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 1, -6),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		ZIndex = 2,
		Parent = windowCanvas,
	})
	Theme.Bind(shell, "BackgroundColor3", "WindowBg")
	Creator.Corner(shell, 14)
	Creator.SpecularStroke(shell, 1, 0.52, 0.88, "Border")
	Creator.AmbientGlow(shell, "Accent")
	self.Shell = shell

	if config.BackgroundImage and config.BackgroundImage ~= "" then
		local bgImg = Creator.New("ImageLabel", {
			Name = "BackdropImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = config.BackgroundImageTransparency or 0.82,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1,
			Parent = shell,
		})
		Icons.Apply(bgImg, config.BackgroundImage)
		Creator.Corner(bgImg, 14)
	end

	-- TopBar (52px)
	local topBar = Creator.New("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = shell,
	})

	local topDivider = Creator.New("Frame", {
		Name = "TopDivider",
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = topBar,
	})
	Theme.Bind(topDivider, "BackgroundColor3", "Divider")

	-- Left Brand Cluster (frameless logo, no box/card wrapper)
	local dragArea = Creator.New("Frame", {
		Name = "DragArea",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 2,
		Parent = topBar,
	})
	Creator.MakeDraggable(dragArea, windowRoot, self.Janitor, nil, {
		Smooth = true,
		Clamp = true,
		OnDragEnd = function(pos)
			self.LastPos = pos
		end,
	})

	local brandCluster = Creator.New("Frame", {
		Name = "BrandCluster",
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -288, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = topBar,
	})
	Creator.List(brandCluster, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local brandIcon = Creator.Icon(self.Icon, {
		Size = 26,
		ColorToken = "Accent",
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = brandCluster,
	})
	local brandIconCorner = Creator.Corner(brandIcon, 0)
	self._brandIcon = brandIcon
	self._brandIconCorner = brandIconCorner
	applyBrandLogo(brandIcon, brandIconCorner, self.Icon, self.IconTint)

	local titleStack = Creator.New("Frame", {
		Name = "TitleStack",
		Size = UDim2.new(1, -38, 0, 34),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 2,
		Parent = brandCluster,
	})
	Creator.List(titleStack, 1, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local titleRow = Creator.New("Frame", {
		Name = "TitleRow",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Parent = titleStack,
	})
	Creator.List(titleRow, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local titleLabel = Creator.Label({
		Name = "Title",
		Text = self.Title,
		TextSize = 14,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
		Parent = titleRow,
	})
	self._titleLabel = titleLabel

	local versionLabel = Creator.Label({
		Name = "VersionText",
		Text = self.Version,
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextDim",
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = self.Version ~= "",
		LayoutOrder = 2,
		Parent = titleRow,
	})
	self._versionLabel = versionLabel

	local subLabel = Creator.Label({
		Name = "Subtitle",
		Text = self.Subtitle,
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextMuted",
		Size = UDim2.new(1, 0, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = self.Subtitle ~= "",
		LayoutOrder = 2,
		Parent = titleStack,
	})
	self._subLabel = subLabel

	-- Right TopBar Cluster
	local rightCluster = Creator.New("Frame", {
		Name = "RightCluster",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = topBar,
	})
	Creator.List(rightCluster, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	-- Search Trigger Pill
	local searchBtn = Creator.New("TextButton", {
		Name = "SearchButton",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(146, 28),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = rightCluster,
	})
	Theme.Bind(searchBtn, "BackgroundColor3", "ElementBg")
	Creator.Corner(searchBtn, 8)
	Creator.SpecularStroke(searchBtn, 1, 0.65, 0.9, "Border")
	Creator.Padding(searchBtn, 0, 8, 0, 8)

	local searchInner = Creator.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = searchBtn,
	})
	Creator.Icon("search", {
		Size = 13,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ColorToken = "TextMuted",
		Parent = searchInner,
	})
	local searchPlaceholder = Creator.Label({
		Text = "Search...",
		TextSize = 12,
		Weight = "Medium",
		ColorToken = "TextDim",
		Position = UDim2.fromOffset(19, 0),
		Size = UDim2.new(1, -54, 1, 0),
		Parent = searchInner,
	})
	local searchHint = Creator.New("Frame", {
		Name = "KeyHint",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(38, 18),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Parent = searchInner,
	})
	Theme.Bind(searchHint, "BackgroundColor3", "InputBg")
	Creator.Corner(searchHint, 5)
	Creator.Label({
		Text = "Ctrl+K",
		TextSize = 9,
		Weight = "SemiBold",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = searchHint,
	})

	self.Janitor:Add(searchBtn.MouseEnter:Connect(function()
		Creator.Tween(searchBtn, Creator.Tweens.Fast, { BackgroundColor3 = Theme.Get("ElementHover") })
	end))
	self.Janitor:Add(searchBtn.MouseLeave:Connect(function()
		Creator.Tween(searchBtn, Creator.Tweens.Fast, { BackgroundColor3 = Theme.Get("ElementBg") })
	end))
	self.Janitor:Add(searchBtn.MouseButton1Click:Connect(function()
		self:OpenSearch()
	end))

	local function makeTopIconButton(name, iconName, order, isDanger, onClick)
		local btn = Creator.New("TextButton", {
			Name = name,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			LayoutOrder = order,
			ZIndex = 6,
			Parent = rightCluster,
		})
		Theme.Bind(btn, "BackgroundColor3", "ElementBg")
		Creator.Corner(btn, 8)
		Creator.SpecularStroke(btn, 1, 0.72, 0.94, "Border")

		local ico = Creator.Icon(iconName, {
			Size = 14,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "TextMuted",
			Parent = btn,
		})

		self.Janitor:Add(btn.MouseEnter:Connect(function()
			local bgTarget = isDanger and Theme.Get("Danger") or Theme.Get("ElementHover")
			Creator.Tween(btn, Creator.Tweens.Fast, {
				BackgroundColor3 = bgTarget,
				BackgroundTransparency = isDanger and 0.72 or 0.12,
			})
			Creator.Tween(ico, Creator.Tweens.Fast, {
				ImageColor3 = isDanger and Theme.Get("Danger") or Theme.Get("Text"),
			})
		end))
		self.Janitor:Add(btn.MouseLeave:Connect(function()
			Creator.Tween(btn, Creator.Tweens.Fast, {
				BackgroundColor3 = Theme.Get("ElementBg"),
				BackgroundTransparency = 0.35,
			})
			Creator.Tween(ico, Creator.Tweens.Fast, {
				ImageColor3 = Theme.Get("TextMuted"),
			})
		end))
		self.Janitor:Add(btn.MouseButton1Click:Connect(onClick))
		return btn, ico
	end

	local sidebarToggleBtn, sidebarToggleIco = makeTopIconButton(
		"SidebarToggleBtn",
		self.SidebarCollapsed and "panel-left-open" or "panel-left-close",
		2,
		false,
		function()
			self:SetSidebarCollapsed(not self.SidebarCollapsed)
		end
	)
	self._sidebarToggleIco = sidebarToggleIco
	Nyx:_AttachTooltip(sidebarToggleBtn, "Toggle Sidebar", self.Janitor)

	local minBtn = makeTopIconButton("MinimizeBtn", "minus", 3, false, function()
		self:Minimize()
	end)
	Nyx:_AttachTooltip(minBtn, "Minimize", self.Janitor)

	local closeBtn = makeTopIconButton("CloseBtn", "x", 4, true, function()
		if self.ConfirmClose then
			Nyx:Dialog({
				Title = "Close " .. self.Title .. "?",
				Content = "This will unload the interface cleanly from your screen.",
				Icon = "log-out",
				Buttons = {
					{ Title = "Stay", Variant = "Ghost" },
					{
						Title = "Close UI",
						Variant = "Danger",
						Callback = function()
							self:Destroy(false)
						end,
					},
				},
			})
		else
			self:Destroy(false)
		end
	end)
	Nyx:_AttachTooltip(closeBtn, "Close", self.Janitor)

	-- Body Container (below TopBar)
	local body = Creator.New("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 1, -52),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = shell,
	})

	-- Flush Integrated Sidebar
	local sidebarWidth = self.SidebarCollapsed and SIDEBAR_COLLAPSED or SIDEBAR_EXPANDED
	local sidebar = Creator.New("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		BackgroundTransparency = Theme.GetSurfaceAlpha("Sidebar"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = body,
	})
	Theme.Bind(sidebar, "BackgroundColor3", "SidebarBg")
	pcall(function()
		local sc = Creator.Corner(sidebar, 0)
		sc.BottomLeftRadius = UDim.new(0, 14)
	end)
	self.Sidebar = sidebar

	local sidebarDivider = Creator.New("Frame", {
		Name = "SidebarDivider",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = sidebar,
	})
	Theme.Bind(sidebarDivider, "BackgroundColor3", "Divider")

	local tabScroll = Creator.New("ScrollingFrame", {
		Name = "TabScroll",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -1, 1, -62),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = sidebar,
	})
	Theme.Bind(tabScroll, "ScrollBarImageColor3", "Divider")
	self._tabScroll = tabScroll

	local tabInner = Creator.New("Frame", {
		Name = "TabInner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = tabScroll,
	})
	Creator.Padding(tabInner, 10, 8, 8, 8)

	local tabActivePill = Creator.New("Frame", {
		Name = "ActiveTabPill",
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 4,
		Parent = tabInner,
	})
	Theme.Bind(tabActivePill, "BackgroundColor3", "AccentSoft")
	Creator.Corner(tabActivePill, 8)
	local pillStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = tabActivePill,
	})
	Theme.Bind(pillStroke, "Color", "Accent")
	self._tabActivePill = tabActivePill

	local tabListContainer = Creator.New("Frame", {
		Name = "TabList",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = tabInner,
	})
	Creator.List(tabListContainer, 4, Enum.FillDirection.Vertical)
	self._tabList = tabListContainer

	-- Sidebar Footer User Card
	local userCard = Creator.New("Frame", {
		Name = "UserCard",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -8),
		Size = UDim2.new(1, -16, 0, 46),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = sidebar,
	})
	Theme.Bind(userCard, "BackgroundColor3", "ElementBg")
	Creator.Corner(userCard, 9)
	local userStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.84,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = userCard,
	})
	Theme.Bind(userStroke, "Color", "Border")

	local player = Env.GetLocalPlayer()
	local avatarImg = Creator.New("ImageLabel", {
		Name = "Avatar",
		AnchorPoint = self.SidebarCollapsed and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
		Position = self.SidebarCollapsed and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Image = player and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150") or "",
		Parent = userCard,
	})
	self._avatarImg = avatarImg
	Theme.Bind(avatarImg, "BackgroundColor3", "InputBg")
	Creator.Corner(avatarImg, 15)
	local avatarStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.45,
		Parent = avatarImg,
	})
	Theme.Bind(avatarStroke, "Color", "Accent")

	local onlineDot = Creator.New("Frame", {
		Name = "OnlineDot",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.fromOffset(8, 8),
		BorderSizePixel = 0,
		Parent = avatarImg,
	})
	Theme.Bind(onlineDot, "BackgroundColor3", "Success")
	Creator.Corner(onlineDot, 4)
	local dotStroke = Creator.New("UIStroke", {
		Thickness = 1.5,
		Parent = onlineDot,
	})
	Theme.Bind(dotStroke, "Color", "ElementBg")

	local userTextWrap = Creator.New("Frame", {
		Name = "UserInfo",
		Position = UDim2.fromOffset(45, 0),
		Size = UDim2.new(1, -50, 1, 0),
		BackgroundTransparency = 1,
		Visible = not self.SidebarCollapsed,
		Parent = userCard,
	})
	local userName = player and player.DisplayName or "Developer"
	local userHandle = player and ("@" .. player.Name) or "@studio"
	Creator.Label({
		Text = userName,
		TextSize = 12,
		Weight = "Bold",
		ColorToken = "Text",
		Position = UDim2.fromOffset(0, 7),
		Size = UDim2.new(1, 0, 0, 15),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userTextWrap,
	})
	Creator.Label({
		Text = userHandle,
		TextSize = 10,
		Weight = "Medium",
		ColorToken = "TextDim",
		Position = UDim2.fromOffset(0, 23),
		Size = UDim2.new(1, 0, 0, 13),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userTextWrap,
	})
	self._userTextWrap = userTextWrap

	-- Content Host
	local contentHost = Creator.New("Frame", {
		Name = "ContentHost",
		Position = UDim2.fromOffset(sidebarWidth + 12, 10),
		Size = UDim2.new(1, -(sidebarWidth + 24), 1, -20),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = body,
	})
	self.ContentHost = contentHost

	local function updateResponsiveChrome()
		local w = windowRoot.AbsoluteSize.X
		local h = windowRoot.AbsoluteSize.Y
		local compactSearch = w < 540
		searchPlaceholder.Visible = not compactSearch
		searchHint.Visible = not compactSearch
		searchBtn.Size = compactSearch and UDim2.fromOffset(28, 28) or UDim2.fromOffset(146, 28)
		local rightW = compactSearch and 130 or 248
		brandCluster.Size = UDim2.new(1, -(rightW + 40), 1, 0)
		subLabel.Visible = (h >= 340) and (#self.Subtitle > 0)
		self.OnContentWidthChanged:Fire(contentHost.AbsoluteSize.X)
	end

	self.Janitor:Add(contentHost:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		self.OnContentWidthChanged:Fire(contentHost.AbsoluteSize.X)
	end))
	self.Janitor:Add(windowRoot:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateResponsiveChrome))

	-- Resize Handle (Bottom-Right 2-Line Diagonal Corner Grip)
	local resizeTouchSize = Env.IsTouchDevice() and 28 or 20
	local resizeHandle = Creator.New("TextButton", {
		Name = "ResizeHandle",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(resizeTouchSize, resizeTouchSize),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = shell,
	})
	local resizeGrip = Creator.New("Frame", {
		Name = "ResizeGrip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -2, 1, -2),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 16,
		Parent = resizeHandle,
	})
	local gripScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = resizeGrip,
	})
	local gripOuter = Creator.New("Frame", {
		Name = "GripLineOuter",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -7, 1, -7),
		Size = UDim2.fromOffset(10, 2),
		Rotation = -45,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = resizeGrip,
	})
	Theme.Bind(gripOuter, "BackgroundColor3", "TextDim")
	Creator.Corner(gripOuter, 1)

	local gripInner = Creator.New("Frame", {
		Name = "GripLineInner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(5, 2),
		Rotation = -45,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = resizeGrip,
	})
	Theme.Bind(gripInner, "BackgroundColor3", "TextDim")
	Creator.Corner(gripInner, 1)

	Nyx:_AttachTooltip(resizeHandle, "Drag to resize", self.Janitor)

	local resizing = false
	local resizeStart = Vector2.zero
	local resizeInitW = 0
	local resizeInitH = 0
	local resizeInitPos = UDim2.new()

	local function setGripHighlight(active)
		local col = active and Theme.Get("Accent") or Theme.Get("TextDim")
		local alpha = active and 0.05 or 0.42
		Creator.Spring(gripOuter, "Snappy", { BackgroundColor3 = col, BackgroundTransparency = alpha })
		Creator.Spring(gripInner, "Snappy", { BackgroundColor3 = col, BackgroundTransparency = alpha })
		Creator.Spring(gripScale, "Snappy", { Scale = active and 1.1 or 1 })
	end

	self.Janitor:Add(resizeHandle.MouseEnter:Connect(function()
		if not resizing then
			setGripHighlight(true)
		end
	end))
	self.Janitor:Add(resizeHandle.MouseLeave:Connect(function()
		if not resizing then
			setGripHighlight(false)
		end
	end))

	self.Janitor:Add(resizeHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStart = Vector2.new(input.Position.X, input.Position.Y)
			resizeInitW = windowRoot.AbsoluteSize.X
			resizeInitH = windowRoot.AbsoluteSize.Y
			resizeInitPos = windowRoot.Position
			setGripHighlight(true)
		end
	end))
	self.Janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if not resizing then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local curVp = Env.GetViewportSize()
			local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStart
			local newW = math.clamp(resizeInitW + delta.X, minW, math.min(maxW, curVp.X - 20))
			local newH = math.clamp(resizeInitH + delta.Y, minH, math.min(maxH, curVp.Y - 20))
			local dw = newW - resizeInitW
			local dh = newH - resizeInitH
			local newSize = UDim2.fromOffset(newW, newH)
			local newPos = UDim2.new(
				resizeInitPos.X.Scale,
				resizeInitPos.X.Offset + math.floor(dw * 0.5),
				resizeInitPos.Y.Scale,
				resizeInitPos.Y.Offset + math.floor(dh * 0.5)
			)
			Creator.Spring(windowRoot, "Drag", {
				Size = newSize,
				Position = newPos,
			})
			self.LastSize = newSize
			self.LastPos = newPos
		end
	end))
	self.Janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			resizing = false
			setGripHighlight(false)
		end
	end))

	-- Floating Minimized Glass Pill
	local miniWrapper = Creator.New("Frame", {
		Name = "NyxMinimizedWrapper",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(140, 38),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
		Parent = rootGui,
	})

	local miniScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = miniWrapper,
	})
	self._miniScale = miniScale

	local miniCanvas = Creator.New("CanvasGroup", {
		Name = "MiniCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = miniWrapper,
	})
	self._miniCanvas = miniCanvas

	local miniPill = Creator.New("Frame", {
		Name = "NyxMinimizedPill",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 38),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 51,
		Parent = miniCanvas,
	})
	Theme.Bind(miniPill, "BackgroundColor3", "WindowBg")
	local miniCorner = Creator.Corner(miniPill, 19)
	Creator.SpecularStroke(miniPill, 1, 0.48, 0.86, "Border")
	Creator.SyncSize(miniWrapper, miniPill, self.Janitor)
	local miniPad = Creator.Padding(miniPill, 0, 12, 0, 10)
	local miniList = Creator.List(miniPill, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	local miniIconWrap = Creator.New("Frame", {
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 1,
		ZIndex = 52,
		Parent = miniPill,
	})
	Theme.Bind(miniIconWrap, "BackgroundColor3", "AccentSoft")
	local miniIconWrapCorner = Creator.Corner(miniIconWrap, 12)
	local miniIcon = Creator.Icon(self.Icon, {
		Size = 13,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ColorToken = "Accent",
		ZIndex = 53,
		Parent = miniIconWrap,
	})
	local miniIconCorner = Creator.Corner(miniIcon, 0)
	self._miniCorner = miniCorner
	self._miniPad = miniPad
	self._miniList = miniList
	self._miniIconWrap = miniIconWrap
	self._miniIconWrapCorner = miniIconWrapCorner
	self._miniIcon = miniIcon
	self._miniIconCorner = miniIconCorner

	local miniLabel = Creator.Label({
		Text = self.Title,
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 52,
		Parent = miniPill,
	})
	self._miniLabel = miniLabel

	local miniChevron = Creator.Icon("chevron-down", {
		Size = 14,
		ColorToken = "TextMuted",
		LayoutOrder = 3,
		ZIndex = 52,
		Parent = miniPill,
	})
	miniChevron.Rotation = 180
	self._miniChevron = miniChevron

	local miniHitbox = Creator.New("TextButton", {
		Name = "MiniHitbox",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 55,
		Parent = miniWrapper,
	})
	self._miniPill = miniWrapper
	self._miniPillBg = miniPill
	self:_RefreshMinimizeVisuals()

	self.Janitor:Add(miniHitbox.MouseEnter:Connect(function()
		Creator.Spring(self._miniScale, "DockPop", { Scale = 1.06 })
	end))
	self.Janitor:Add(miniHitbox.MouseLeave:Connect(function()
		Creator.Spring(self._miniScale, "Snappy", { Scale = 1 })
	end))

	Creator.MakeDraggable(miniHitbox, miniWrapper, self.Janitor, function()
		self:Restore()
	end, { Smooth = true, Clamp = true })

	-- Acrylic live sync
	self.Janitor:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(shell, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
		Creator.Tween(sidebar, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Sidebar") })
		Creator.Tween(miniPill, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
	end))

	-- Viewport / PreferredInput Auto-Reflow
	Env.OnInputOrViewportChanged(self.Janitor, function()
		if self.Destroyed then
			return
		end
		local nowVp = Env.GetViewportSize()
		if windowRoot.AbsoluteSize.X > nowVp.X - 16 or windowRoot.AbsoluteSize.Y > nowVp.Y - 16 then
			local fitW = math.clamp(windowRoot.AbsoluteSize.X, 320, math.max(320, nowVp.X - 24))
			local fitH = math.clamp(windowRoot.AbsoluteSize.Y, 240, math.max(240, nowVp.Y - 24))
			windowRoot.Size = UDim2.fromOffset(fitW, fitH)
			windowRoot.Position = UDim2.fromScale(0.5, 0.5)
			self.LastSize = windowRoot.Size
			self.LastPos = windowRoot.Position
		end
		updateResponsiveChrome()
	end)

	-- Global Shortcuts: ToggleKey & Ctrl+K Search
	self.Janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or UserInputService:GetFocusedTextBox() then
			return
		end
		if self.ToggleKey and self.ToggleKey ~= Enum.KeyCode.Unknown and input.KeyCode == self.ToggleKey then
			self:Toggle()
			return
		end
		if input.KeyCode == Enum.KeyCode.K then
			local ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			if ctrlHeld then
				self:OpenSearch()
			end
		end
	end))

	-- Optional Quick Intro Animation (deferred if KeySystem gates entry)
	local hasKeyGate = type(config.KeySystem) == "table" and config.KeySystem.Enabled
	if hasKeyGate then
		windowRoot.Visible = false
	elseif config.Intro == true then
		windowRoot.Visible = false
		Nyx:_PlayIntro(self.Title, self.Icon, function()
			if not self.Destroyed then
				self:_ShowWithEntrance()
			end
		end)
	else
		self:_ShowWithEntrance()
	end

	task.defer(updateResponsiveChrome)
	return self
end

function Window:_ShowWithEntrance()
	self._animId += 1
	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	local vp = Env.GetViewportSize()
	local targetPos = toScalePos(self.LastPos)
	local startPos = UDim2.fromScale(targetPos.X.Scale, targetPos.Y.Scale + 18 / math.max(1, vp.Y))
	Creator.SpringSnap(self._windowScale, { Scale = 0.92 })
	Creator.SpringSnap(self.Root, { Position = startPos })
	Creator.SpringSnap(self._windowCanvas, { GroupTransparency = 1 })
	self.Shell.BackgroundTransparency = Theme.GetSurfaceAlpha("Window")
	self.Root.Visible = true
	Creator.Spring(self._windowScale, "MacOpen", { Scale = 1 })
	Creator.Spring(self.Root, "MacOpen", { Position = targetPos })
	Creator.Spring(self._windowCanvas, "FadeIn", { GroupTransparency = 0 })
end

function Window:SetSidebarCollapsed(collapsed)
	self.SidebarCollapsed = collapsed == true
	local targetW = self.SidebarCollapsed and SIDEBAR_COLLAPSED or SIDEBAR_EXPANDED
	Icons.Apply(self._sidebarToggleIco, self.SidebarCollapsed and "panel-left-open" or "panel-left-close")
	self._userTextWrap.Visible = not self.SidebarCollapsed

	self._avatarImg.AnchorPoint = self.SidebarCollapsed and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
	Creator.Spring(self._avatarImg, "Smooth", {
		Position = self.SidebarCollapsed and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 8, 0.5, 0),
	})

	for _, tab in ipairs(self.Tabs) do
		tab:_SetSidebarCompact(self.SidebarCollapsed)
	end

	Creator.Spring(self.Sidebar, "Smooth", {
		Size = UDim2.new(0, targetW, 1, 0),
	})
	Creator.Spring(self.ContentHost, "Smooth", {
		Position = UDim2.fromOffset(targetW + 12, 10),
		Size = UDim2.new(1, -(targetW + 24), 1, -20),
	}, function()
		if not self.Destroyed then
			self.OnContentWidthChanged:Fire(self.ContentHost.AbsoluteSize.X)
			if self.ActiveTab then
				self:_MoveTabPill(self.ActiveTab)
			end
		end
	end)
end

function Window:_MoveTabPill(tab)
	if not tab or not tab._navButton then
		return
	end
	if self._pillUpdateQueued then
		return
	end
	self._pillUpdateQueued = true
	task.defer(function()
		self._pillUpdateQueued = false
		if self.Destroyed or not tab._navButton or not tab._navButton.Parent then
			return
		end
		local relY = tab._navButton.AbsolutePosition.Y - self._tabList.AbsolutePosition.Y
		local btnH = tab._navButton.AbsoluteSize.Y
		if btnH <= 0 then
			btnH = 34
		end
		if not self._tabActivePill.Visible then
			Creator.SpringSnap(self._tabActivePill, {
				Position = UDim2.fromOffset(0, relY),
				Size = UDim2.new(1, 0, 0, btnH),
			})
			self._tabActivePill.Visible = true
		else
			Creator.Spring(self._tabActivePill, "Pill", {
				Position = UDim2.fromOffset(0, relY),
				Size = UDim2.new(1, 0, 0, btnH),
			})
		end
	end)
end

function Window:AddTab(tabConfig)
	local newTab = Tab.new(self, tabConfig)
	table.insert(self.Tabs, newTab)
	newTab:_SetSidebarCompact(self.SidebarCollapsed)

	if not self.ActiveTab then
		self:SelectTab(newTab, true)
	end
	return newTab
end

function Window:SelectTab(targetTab, instant)
	if not targetTab or self.ActiveTab == targetTab then
		return
	end
	for _, tab in ipairs(self.Tabs) do
		local isTarget = (tab == targetTab)
		tab:_SetActive(isTarget, instant)
	end
	self.ActiveTab = targetTab
	self:_MoveTabPill(targetTab)
end

function Window:_RefreshMinimizeVisuals()
	local targetIcon = self._customMiniIcon or self.Icon
	local targetTint = (self._customMiniIcon ~= nil) and self._customMiniIconTint or self.IconTint
	local touch = Env.IsTouchDevice()

	if self.MinimizeMode == "Logo" then
		local boxPx = touch and 50 or 46
		local cornerPx = touch and 15 or 14
		local innerPx = touch and 38 or 36
		local assetRad = touch and 11 or 10
		self._miniPillBg.AutomaticSize = Enum.AutomaticSize.None
		self._miniPillBg.Size = UDim2.fromOffset(boxPx, boxPx)
		self._miniCorner.CornerRadius = UDim.new(0, cornerPx)
		self._miniPad.PaddingTop = UDim.new(0, 0)
		self._miniPad.PaddingRight = UDim.new(0, 0)
		self._miniPad.PaddingBottom = UDim.new(0, 0)
		self._miniPad.PaddingLeft = UDim.new(0, 0)
		self._miniList.Padding = UDim.new(0, 0)
		self._miniIconWrap.Size = UDim2.fromOffset(innerPx, innerPx)
		self._miniIconWrapCorner.CornerRadius = UDim.new(0, assetRad)
		self._miniLabel.Visible = false
		self._miniChevron.Visible = false
		applyMiniLogo(self._miniIcon, self._miniIconCorner, self._miniIconWrap, targetIcon, targetTint, 20, innerPx, assetRad)
		self._miniPill.Size = UDim2.fromOffset(boxPx, boxPx)
	else
		local pillH = touch and 42 or 38
		local pillRad = touch and 21 or 19
		self._miniPillBg.AutomaticSize = Enum.AutomaticSize.X
		self._miniPillBg.Size = UDim2.fromOffset(0, pillH)
		self._miniCorner.CornerRadius = UDim.new(0, pillRad)
		self._miniPad.PaddingTop = UDim.new(0, 0)
		self._miniPad.PaddingRight = UDim.new(0, 12)
		self._miniPad.PaddingBottom = UDim.new(0, 0)
		self._miniPad.PaddingLeft = UDim.new(0, 10)
		self._miniList.Padding = UDim.new(0, 8)
		self._miniIconWrap.Size = UDim2.fromOffset(24, 24)
		self._miniIconWrapCorner.CornerRadius = UDim.new(0, 12)
		self._miniLabel.Visible = true
		self._miniChevron.Visible = true
		applyMiniLogo(self._miniIcon, self._miniIconCorner, self._miniIconWrap, targetIcon, targetTint, 13, 22, 11)
		task.defer(function()
			if not self.Destroyed and self._miniPillBg and self._miniPill then
				local sz = self._miniPillBg.AbsoluteSize
				if sz.X > 0 and sz.Y > 0 then
					self._miniPill.Size = UDim2.fromOffset(sz.X, sz.Y)
				end
			end
		end)
	end
end

function Window:_GetPillCenterPos()
	local vp = Env.GetViewportSize()
	local pos = self._miniPill.Position
	local touch = Env.IsTouchDevice()
	local halfH = self.MinimizeMode == "Logo" and (touch and 25 or 23) or (touch and 21 or 19)
	return UDim2.fromOffset(
		math.floor(pos.X.Scale * vp.X + pos.X.Offset),
		math.floor(pos.Y.Scale * vp.Y + pos.Y.Offset + halfH)
	)
end

function Window:Minimize()
	if self.Minimized or self.Destroyed then
		return
	end
	self.Minimized = true
	self._animId += 1
	local myAnim = self._animId
	self.Nyx:_HideTooltip()

	if self._windowScale.Scale > 0.92 then
		self.LastPos = toScalePos(self.Root.Position)
		self.LastSize = self.Root.Size
	end

	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	Creator.SpringStop(self._miniScale)
	Creator.SpringStop(self._miniCanvas)

	local basePos = toScalePos(self.LastPos)
	local pillPos = toScalePos(self:_GetPillCenterPos())
	local glidePos = UDim2.fromScale(
		basePos.X.Scale + (pillPos.X.Scale - basePos.X.Scale) * 0.22,
		basePos.Y.Scale + (pillPos.Y.Scale - basePos.Y.Scale) * 0.22
	)

	Creator.Spring(self.Root, "MacClose", { Position = glidePos })
	Creator.Spring(self._windowScale, "MacClose", { Scale = 0.88 })
	Creator.Spring(self._windowCanvas, "FadeOut", { GroupTransparency = 1 }, function()
		if not self.Destroyed and self.Minimized and self._animId == myAnim then
			self.Root.Visible = false
			Creator.SpringSnap(self.Root, { Position = self.LastPos })
		end
	end)

	task.delay(0.08, function()
		if not self.Destroyed and self.Minimized and self._animId == myAnim then
			Creator.SpringSnap(self._miniScale, { Scale = 0.84 })
			Creator.SpringSnap(self._miniCanvas, { GroupTransparency = 1 })
			self._miniPill.Visible = true
			Creator.Spring(self._miniScale, "DockPop", { Scale = 1 })
			Creator.Spring(self._miniCanvas, "FadeIn", { GroupTransparency = 0 })
		end
	end)
end

function Window:Restore()
	if not self.Minimized or self.Destroyed then
		return
	end
	self.Minimized = false
	self._animId += 1
	local myAnim = self._animId
	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	Creator.SpringStop(self._miniScale)
	Creator.SpringStop(self._miniCanvas)

	if self._miniPill.Visible then
		Creator.Spring(self._miniScale, "MacClose", { Scale = 0.84 })
		Creator.Spring(self._miniCanvas, "FadeOut", { GroupTransparency = 1 }, function()
			if not self.Destroyed and not self.Minimized and self._animId == myAnim then
				self._miniPill.Visible = false
			end
		end)
	end

	local basePos = toScalePos(self.LastPos)
	local pillPos = toScalePos(self:_GetPillCenterPos())
	local startPos = UDim2.fromScale(
		basePos.X.Scale + (pillPos.X.Scale - basePos.X.Scale) * 0.20,
		basePos.Y.Scale + (pillPos.Y.Scale - basePos.Y.Scale) * 0.20
	)

	Creator.SpringSnap(self.Root, {
		Position = startPos,
		Size = self.LastSize,
	})
	Creator.SpringSnap(self._windowScale, { Scale = 0.90 })
	Creator.SpringSnap(self._windowCanvas, { GroupTransparency = 1 })
	self.Shell.BackgroundTransparency = Theme.GetSurfaceAlpha("Window")
	self.Root.Visible = true
	Creator.Spring(self._windowScale, "MacOpen", { Scale = 1 })
	Creator.Spring(self.Root, "MacOpen", { Position = basePos })
	Creator.Spring(self._windowCanvas, "FadeIn", { GroupTransparency = 0 })
end

function Window:Toggle()
	if self.Minimized then
		self:Restore()
	else
		self:Minimize()
	end
end

function Window:SetTitle(newTitle, newSubtitle)
	if type(newTitle) == "string" then
		self.Title = newTitle
		self._titleLabel.Text = newTitle
		self._miniLabel.Text = newTitle
	end
	if type(newSubtitle) == "string" then
		self.Subtitle = newSubtitle
		self._subLabel.Text = newSubtitle
		self._subLabel.Visible = #newSubtitle > 0
	end
end

function Window:SetIcon(iconInput, tint)
	if iconInput ~= nil then
		self.Icon = iconInput
	end
	if tint ~= nil then
		self.IconTint = tint
	end
	applyBrandLogo(self._brandIcon, self._brandIconCorner, self.Icon, self.IconTint)
	self:_RefreshMinimizeVisuals()
end

function Window:SetMinimizeIcon(iconInput, tint)
	self._customMiniIcon = iconInput
	self._customMiniIconTint = tint
	self:_RefreshMinimizeVisuals()
end

function Window:SetMinimizeMode(mode)
	self.MinimizeMode = normalizeMinimizeMode(mode)
	self:_RefreshMinimizeVisuals()
end

function Window:SetOpacity(alpha)
	Theme.SetAcrylic(Theme.Acrylic, alpha)
end

function Window:_RegisterSearchItem(item)
	table.insert(self.SearchItems, item)
end

function Window:OpenSearch()
	if self.Nyx._OpenSearchPalette then
		self.Nyx:_OpenSearchPalette(self)
	end
end

function Window:AddSettingsTab(cfg)
	if self.Nyx._BuildSettingsTab then
		return self.Nyx:_BuildSettingsTab(self, cfg)
	end
	return nil
end

function Window:Destroy(instant)
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	self._animId += 1
	self.Nyx:_HideTooltip()

	if instant == true or not self.Root.Visible then
		self.Janitor:Destroy()
		return
	end

	local curPos = toScalePos(self.Root.Position)
	local vp = Env.GetViewportSize()
	local endPos = UDim2.fromScale(curPos.X.Scale, curPos.Y.Scale + 14 / math.max(1, vp.Y))
	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	Creator.Spring(self.Root, "MacClose", { Position = endPos })
	Creator.Spring(self._windowScale, "MacClose", { Scale = 0.92 })
	Creator.Spring(self._windowCanvas, "FadeOut", { GroupTransparency = 1 }, function()
		self.Janitor:Destroy()
	end)
end

return Window
end

-- Module: Overlays/ConfigTab
__NYX_MODULES["Overlays/ConfigTab"] = function(__require)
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
end

-- Module: Overlays/Dialog
__NYX_MODULES["Overlays/Dialog"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

return function(Nyx, config)
	config = config or {}
	Nyx:_HideTooltip()
	local gui = Nyx:_EnsureGui()

	local backdrop = Creator.New("TextButton", {
		Name = "NyxDialogBackdrop",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 150,
		Parent = gui,
	})

	local modalWrapper = Creator.New("Frame", {
		Name = "DialogWrapper",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 10),
		Size = UDim2.fromOffset(340, 140),
		BackgroundTransparency = 1,
		ZIndex = 151,
		Parent = backdrop,
	})

	local modalCanvas = Creator.New("CanvasGroup", {
		Name = "DialogCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = modalWrapper,
	})

	local modal = Creator.New("Frame", {
		Name = "DialogModal",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 340, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = modalCanvas,
	})
	Theme.Bind(modal, "BackgroundColor3", "WindowBg")
	Creator.Corner(modal, 13)
	Creator.SpecularStroke(modal, 1, 0.45, 0.88, "Border")
	Creator.SyncSize(modalWrapper, modal)
	Creator.Padding(modal, 16, 16, 16, 16)
	Creator.List(modal, 12, Enum.FillDirection.Vertical)

	local modalScale = Creator.New("UIScale", {
		Scale = 0.88,
		Parent = modalWrapper,
	})

	local header = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 152,
		Parent = modal,
	})
	Creator.List(header, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	if config.Icon and config.Icon ~= "" then
		local icoWrap = Creator.New("Frame", {
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 153,
			Parent = header,
		})
		Theme.Bind(icoWrap, "BackgroundColor3", "AccentSoft")
		Creator.Corner(icoWrap, 7)
		Creator.Icon(config.Icon, {
			Size = 14,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "Accent",
			ZIndex = 154,
			Parent = icoWrap,
		})
	end

	Creator.Label({
		Text = config.Title or "Confirm",
		TextSize = 15,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.new(1, -38, 1, 0),
		LayoutOrder = 2,
		ZIndex = 153,
		Parent = header,
	})

	if config.Content and config.Content ~= "" then
		Creator.Label({
			Text = config.Content,
			TextSize = 12,
			Weight = "Regular",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 153,
			Parent = modal,
		})
	end

	local btnRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 152,
		Parent = modal,
	})
	Creator.List(btnRow, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local buttons = config.Buttons
	if type(buttons) ~= "table" or #buttons == 0 then
		buttons = {
			{ Title = config.NoText or "Cancel", Variant = "Ghost" },
			{ Title = config.YesText or "Confirm", Variant = "Accent", Callback = config.Callback },
		}
	end

	local closed = false
	local function close()
		if closed then
			return
		end
		closed = true
		Creator.Spring(backdrop, "FadeOut", { BackgroundTransparency = 1 })
		Creator.Spring(modalWrapper, "MacClose", { Position = UDim2.new(0.5, 0, 0.5, 10) })
		Creator.Spring(modalScale, "MacClose", { Scale = 0.92 })
		Creator.Spring(modalCanvas, "FadeOut", { GroupTransparency = 1 }, function()
			if backdrop.Parent then
				backdrop:Destroy()
			end
		end)
	end

	for idx, btnData in ipairs(buttons) do
		local variant = btnData.Variant or "Ghost"
		local btn = Creator.New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			LayoutOrder = idx,
			ZIndex = 154,
			Parent = btnRow,
		})
		Creator.Corner(btn, 7)
		Creator.Padding(btn, 0, 14, 0, 14)

		local textToken = "Text"
		if variant == "Accent" or variant == "Primary" then
			Theme.Bind(btn, "BackgroundColor3", "Accent")
			textToken = "AccentText"
		elseif variant == "Danger" then
			Theme.Bind(btn, "BackgroundColor3", "Danger")
			textToken = "AccentText"
		else
			Theme.Bind(btn, "BackgroundColor3", "ElementBg")
			local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.72, Parent = btn })
			Theme.Bind(st, "Color", "Border")
			textToken = "TextMuted"
		end

		Creator.Label({
			Text = btnData.Title or "OK",
			TextSize = 12,
			Weight = "SemiBold",
			ColorToken = textToken,
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 155,
			Parent = btn,
		})

		btn.MouseButton1Click:Connect(function()
			close()
			if btnData.Callback then
				task.spawn(btnData.Callback)
			end
		end)
	end

	if config.DismissOnBackdrop ~= false then
		backdrop.MouseButton1Click:Connect(close)
	end

	Creator.SpringSnap(modalScale, { Scale = 0.92 })
	Creator.Spring(backdrop, "FadeIn", { BackgroundTransparency = 0.45 })
	Creator.Spring(modalWrapper, "MacOpen", { Position = UDim2.fromScale(0.5, 0.5) })
	Creator.Spring(modalScale, "MacOpen", { Scale = 1 })
	Creator.Spring(modalCanvas, "FadeIn", { GroupTransparency = 0 })

	return { Close = close }
end
end

-- Module: Overlays/KeybindHUD
__NYX_MODULES["Overlays/KeybindHUD"] = function(__require)
local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

return function(Nyx, config)
	config = config or {}
	local title = config.Title or "Active Keybinds"
	local initVisible = config.Visible == true

	local jan = Janitor.new()
	Nyx.Janitor:Add(jan)

	local gui = Nyx:_EnsureGui()

	local wrapper = Creator.New("Frame", {
		Name = "NyxKeybindHUD",
		AnchorPoint = config.AnchorPoint or Vector2.new(0, 0),
		Position = config.Position or UDim2.new(0, 18, 0, 72),
		Size = UDim2.fromOffset(198, 40),
		BackgroundTransparency = 1,
		Visible = initVisible,
		ZIndex = 58,
		Parent = gui,
	})
	jan:Add(wrapper)

	local scale = Creator.New("UIScale", {
		Scale = 1,
		Parent = wrapper,
	})

	local canvas = Creator.New("CanvasGroup", {
		Name = "HUDCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = initVisible and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 59,
		Parent = wrapper,
	})

	local card = Creator.New("Frame", {
		Name = "HUDCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 198, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		BorderSizePixel = 0,
		ZIndex = 59,
		Parent = canvas,
	})
	Theme.Bind(card, "BackgroundColor3", "WindowBg")
	Creator.Corner(card, 11)
	Creator.SpecularStroke(card, 1, 0.50, 0.88, "Border")
	Creator.SyncSize(wrapper, card, jan)
	Creator.List(card, 0, Enum.FillDirection.Vertical)

	local header = Creator.New("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Active = true,
		LayoutOrder = 1,
		ZIndex = 60,
		Parent = card,
	})
	Creator.Padding(header, 0, 10, 0, 10)

	Creator.Icon("keyboard", {
		Size = 13,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ColorToken = "Accent",
		ZIndex = 61,
		Parent = header,
	})

	local titleLbl = Creator.Label({
		Text = title,
		TextSize = 12,
		Weight = "Bold",
		ColorToken = "Text",
		Position = UDim2.fromOffset(19, 0),
		Size = UDim2.new(1, -68, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 61,
		Parent = header,
	})

	local countLbl = Creator.Label({
		Name = "ActiveCount",
		Text = "0 active",
		TextSize = 10,
		Weight = "SemiBold",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(50, 20),
		ZIndex = 61,
		Parent = header,
	})

	local divider = Creator.New("Frame", {
		Name = "HeaderDivider",
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 60,
		Parent = card,
	})
	Theme.Bind(divider, "BackgroundColor3", "Divider")

	local listWrap = Creator.New("Frame", {
		Name = "List",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 60,
		Parent = card,
	})
	Creator.Padding(listWrap, 7, 8, 8, 8)
	Creator.List(listWrap, 4, Enum.FillDirection.Vertical)

	Creator.MakeDraggable(header, wrapper, jan, nil, {
		Smooth = true,
		Clamp = true,
	})

	local function refresh()
		for _, child in ipairs(listWrap:GetChildren()) do
			if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end

		local activeEntries = {}
		for _, entry in ipairs(Nyx._keybinds or {}) do
			local key = entry.GetKey and entry.GetKey() or Enum.KeyCode.Unknown
			local isOn = entry.GetState and entry.GetState() or false
			if isOn and key ~= nil and key ~= Enum.KeyCode.Unknown then
				table.insert(activeEntries, {
					Title = entry.Title or "Keybind",
					KeyLabel = Env.GetKeyLabel(key),
					Mode = entry.GetMode and entry.GetMode() or "Toggle",
				})
			end
		end

		countLbl.Text = tostring(#activeEntries) .. " active"

		if #activeEntries == 0 then
			Creator.Label({
				Name = "EmptyState",
				Text = "No active keybinds",
				TextSize = 11,
				Weight = "Medium",
				ColorToken = "TextDim",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.new(1, 0, 0, 22),
				ZIndex = 61,
				Parent = listWrap,
			})
			return
		end

		for idx, item in ipairs(activeEntries) do
			local rowFrame = Creator.New("Frame", {
				Name = "BindRow_" .. tostring(item.Title),
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				LayoutOrder = idx,
				ZIndex = 61,
				Parent = listWrap,
			})
			Theme.Bind(rowFrame, "BackgroundColor3", "ElementBg")
			Creator.Corner(rowFrame, 6)
			Creator.Padding(rowFrame, 0, 6, 0, 8)

			Creator.Label({
				Text = item.Title,
				TextSize = 11,
				Weight = "SemiBold",
				ColorToken = "Text",
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.new(1, -54, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 62,
				Parent = rowFrame,
			})

			local keyPill = Creator.New("Frame", {
				Name = "KeyPill",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 62,
				Parent = rowFrame,
			})
			Theme.Bind(keyPill, "BackgroundColor3", "InputBg")
			Creator.Corner(keyPill, 5)
			Creator.Padding(keyPill, 0, 6, 0, 6)
			local keyStroke = Creator.New("UIStroke", {
				Thickness = 1,
				Transparency = 0.72,
				Parent = keyPill,
			})
			Theme.Bind(keyStroke, "Color", "Border")

			local tagText = item.Mode == "Hold" and (item.KeyLabel .. " H") or item.KeyLabel
			Creator.Label({
				Text = tagText,
				TextSize = 10,
				Weight = "Bold",
				ColorToken = "Accent",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromOffset(0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				ZIndex = 63,
				Parent = keyPill,
			})
		end
	end

	jan:Add(Nyx.KeybindsChanged:Connect(refresh))
	jan:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(card, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
	end))
	refresh()

	local animEpoch = 0
	local isVisible = initVisible

	local handle = {}
	function handle:SetVisible(nextVis)
		local target = nextVis == true
		if isVisible == target and wrapper.Visible == target then
			return
		end
		isVisible = target
		animEpoch += 1
		local myEpoch = animEpoch
		if target then
			refresh()
			Creator.SpringSnap(scale, { Scale = 0.92 })
			Creator.SpringSnap(canvas, { GroupTransparency = 1 })
			wrapper.Visible = true
			Creator.Spring(scale, "MacOpen", { Scale = 1 })
			Creator.Spring(canvas, "FadeIn", { GroupTransparency = 0 })
		else
			Creator.Spring(scale, "MacClose", { Scale = 0.92 })
			Creator.Spring(canvas, "FadeOut", { GroupTransparency = 1 }, function()
				if animEpoch == myEpoch and not isVisible and wrapper.Parent then
					wrapper.Visible = false
				end
			end)
		end
	end
	function handle:IsVisible()
		return isVisible
	end
	function handle:SetTitle(newTitle)
		titleLbl.Text = tostring(newTitle or "Keybinds")
	end
	function handle:Refresh()
		refresh()
	end
	function handle:Destroy()
		jan:Destroy()
	end

	return handle
end
end

-- Module: Overlays/KeySystem
__NYX_MODULES["Overlays/KeySystem"] = function(__require)
local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")

local Lighting = game:GetService("Lighting")
local RunService = Env.Services.RunService
local UserInputService = Env.Services.UserInputService

local renderCounter = 0

local function cloneCharacterSafe(char)
	if typeof(char) ~= "Instance" then
		return nil
	end
	local prevArch = char.Archivable
	local okSet = pcall(function()
		char.Archivable = true
	end)
	if not okSet then
		return nil
	end
	local okClone, cloned = pcall(function()
		return char:Clone()
	end)
	pcall(function()
		char.Archivable = prevArch
	end)
	if not okClone or typeof(cloned) ~= "Instance" then
		return nil
	end

	for _, desc in ipairs(cloned:GetDescendants()) do
		if desc:IsA("LuaSourceContainer")
			or desc:IsA("Sound")
			or desc:IsA("BillboardGui")
			or desc:IsA("SurfaceGui")
			or desc:IsA("Highlight")
			or desc:IsA("ParticleEmitter")
			or desc:IsA("ForceField")
		then
			desc:Destroy()
		elseif desc:IsA("Humanoid") then
			pcall(function()
				desc.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				desc.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			end)
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
		end
	end
	return cloned
end

local function normalizeProviders(keyCfg)
	if type(keyCfg.Providers) == "table" and #keyCfg.Providers > 0 then
		return keyCfg.Providers
	end
	if type(keyCfg.Link) == "string" and #keyCfg.Link > 0 then
		return {
			{
				Title = keyCfg.LinkTitle or "Get Access Key",
				Desc = keyCfg.LinkDesc or "Copy checkpoint URL to clipboard",
				Link = keyCfg.Link,
				Image = keyCfg.LinkImage,
			},
		}
	end
	return {}
end

return function(Nyx, keyCfg, onUnlocked, onClosed)
	keyCfg = keyCfg or {}
	local folder = keyCfg.Folder or "NyxUI_Keys"
	local saveFile = folder .. "/_key.txt"
	local saveKeyEnabled = keyCfg.SaveKey ~= false
	local use3D = (keyCfg.Style or "3D") ~= "2D"
	local useBlur = keyCfg.Blur ~= false
	local targetBlurSize = math.clamp(tonumber(keyCfg.BlurSize) or 4, 2, 16)
	local providers = normalizeProviders(keyCfg)
	local hasProviders = #providers > 0
	local showGetKey = hasProviders or type(keyCfg.OnGetKey) == "function"

	local function runVerify(candidate)
		local trimmed = tostring(candidate or ""):gsub("^%s*(.-)%s*$", "%1")
		if #trimmed == 0 then
			return false, "Please enter a key first."
		end
		local fn = keyCfg.OnVerify or keyCfg.Verify
		if type(fn) == "function" then
			local ok, valid, msg = pcall(fn, trimmed)
			if not ok then
				return false, "Verification error: " .. tostring(valid)
			end
			if valid == true then
				return true, type(msg) == "string" and msg or "Access granted."
			end
			return false, type(msg) == "string" and msg or "Invalid key. Please try again."
		end
		if type(keyCfg.Keys) == "table" then
			if table.find(keyCfg.Keys, trimmed) ~= nil then
				return true, "Access granted."
			end
			return false, "Invalid key. Please try again."
		end
		return false, "No key verifier configured."
	end

	local function persistKey(k)
		pcall(function()
			if not Env.IsFolder(folder) then
				Env.MakeFolder(folder)
			end
			Env.WriteFile(saveFile, k)
		end)
	end

	local function clearSavedKey()
		pcall(function()
			if Env.IsFile(saveFile) then
				Env.DeleteFile(saveFile)
			end
		end)
	end

	local jan = Janitor.new()
	Nyx.Janitor:Add(jan)

	local blurEffect
	local renderStepName
	local destroyed = false
	local closing = false

	local function cleanupAll()
		if destroyed then
			return
		end
		destroyed = true
		if renderStepName then
			pcall(function()
				RunService:UnbindFromRenderStep(renderStepName)
			end)
			renderStepName = nil
		end
		if blurEffect and blurEffect.Parent then
			blurEffect:Destroy()
			blurEffect = nil
		end
		jan:Destroy()
	end

	local function finishAndShow(callbackAfter)
		if closing then
			return
		end
		closing = true
		task.spawn(function()
			if blurEffect and blurEffect.Parent then
				Creator.Spring(blurEffect, "FadeOut", { Size = 0 })
			end
			task.wait(0.26)
			cleanupAll()
			if type(callbackAfter) == "function" then
				callbackAfter()
			end
		end)
	end

	local function mountUI()
		if destroyed then
			return
		end
		local guiParent = Env.GetGuiParent()
		local player = Env.GetLocalPlayer()
		local isCompact = Env.IsCompactViewport()
		if isCompact then
			use3D = false
		end

		if useBlur then
			blurEffect = Creator.New("BlurEffect", {
				Name = "_NyxKeyBlur",
				Size = 0,
				Parent = Lighting,
			})
			jan:Add(blurEffect)
			Creator.Spring(blurEffect, "FadeIn", { Size = targetBlurSize })
		end

		local leftParent, rightParent, leftCard, rightCard, leftCanvas, rightCanvas
		local leftScale, rightScale, backdrop2D
		local partLeft, partRight
		local leftContainer, rightContainer

		if use3D then
			local rigFolder = Creator.New("Folder", {
				Name = "_NyxKey3D_Rig",
				Parent = workspace,
			})
			jan:Add(rigFolder)

			partLeft = Creator.New("Part", {
				Name = "_NyxKeyPanelLeft",
				Anchored = true,
				CanCollide = false,
				CanQuery = true,
				CanTouch = false,
				CastShadow = false,
				Transparency = 1,
				Size = Vector3.new(3.6, 3.6, 0.05),
				Parent = rigFolder,
			})
			partRight = Creator.New("Part", {
				Name = "_NyxKeyPanelRight",
				Anchored = true,
				CanCollide = false,
				CanQuery = true,
				CanTouch = false,
				CastShadow = false,
				Transparency = 1,
				Size = Vector3.new(2.9, 3.6, 0.05),
				Parent = rigFolder,
			})
			jan:Add(partLeft)
			jan:Add(partRight)

			local guiLeft = Creator.New("SurfaceGui", {
				Name = "NyxKey3D_Left",
				Adornee = partLeft,
				Face = Enum.NormalId.Front,
				LightInfluence = 0,
				AlwaysOnTop = false,
				Active = true,
				ResetOnSpawn = false,
				SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
				CanvasSize = Vector2.new(440, 440),
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Parent = guiParent,
			})
			local guiRight = Creator.New("SurfaceGui", {
				Name = "NyxKey3D_Right",
				Adornee = partRight,
				Face = Enum.NormalId.Front,
				LightInfluence = 0,
				AlwaysOnTop = false,
				Active = true,
				ResetOnSpawn = false,
				SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
				CanvasSize = Vector2.new(360, 440),
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Parent = guiParent,
			})
			Env.ProtectGui(guiLeft)
			Env.ProtectGui(guiRight)
			jan:Add(guiLeft)
			jan:Add(guiRight)

			leftContainer = Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(424, 424),
				BackgroundTransparency = 1,
				Parent = guiLeft,
			})
			rightContainer = Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(344, 424),
				BackgroundTransparency = 1,
				Parent = guiRight,
			})
			leftParent = leftContainer
			rightParent = rightContainer
		else
			local flatGui = Env.MountGui("NyxKeyBackdrop")
			jan:Add(flatGui)
			backdrop2D = Creator.New("Frame", {
				Name = "Backdrop2D",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = true,
				ZIndex = 160,
				Parent = flatGui,
			})
			Creator.Spring(backdrop2D, "FadeIn", { BackgroundTransparency = 0.42 })

			local holder = Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(isCompact and 360 or 710, isCompact and 360 or 380),
				BackgroundTransparency = 1,
				ZIndex = 161,
				Parent = backdrop2D,
			})
			Creator.List(holder, 14, isCompact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

			leftContainer = Creator.New("Frame", {
				Size = UDim2.fromOffset(isCompact and 350 or 380, isCompact and 320 or 370),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				ZIndex = 162,
				Parent = holder,
			})
			rightContainer = Creator.New("Frame", {
				Size = UDim2.fromOffset(isCompact and 350 or 310, isCompact and 220 or 370),
				BackgroundTransparency = 1,
				Visible = not isCompact or #providers > 0,
				LayoutOrder = 2,
				ZIndex = 162,
				Parent = holder,
			})
			leftParent = leftContainer
			rightParent = rightContainer
		end

		leftScale = Creator.New("UIScale", { Scale = 0.86, Parent = leftParent })
		rightScale = Creator.New("UIScale", { Scale = 0.86, Parent = rightParent })

		leftCanvas = Creator.New("Frame", {
			Name = "LeftCanvas",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 6, 1, 6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = leftParent,
		})
		leftCard = Creator.New("Frame", {
			Name = "KeyAuthCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -6, 1, -6),
			BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 10,
			Parent = leftCanvas,
		})
		Theme.Bind(leftCard, "BackgroundColor3", "WindowBg")
		Creator.Corner(leftCard, 15)
		Creator.SpecularStroke(leftCard, 1, 0.44, 0.88, "Border")
		Creator.AmbientGlow(leftCard, "Accent")

		rightCanvas = Creator.New("Frame", {
			Name = "RightCanvas",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 6, 1, 6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = rightParent,
		})
		rightCard = Creator.New("Frame", {
			Name = "KeySideCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -6, 1, -6),
			BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 10,
			Parent = rightCanvas,
		})
		Theme.Bind(rightCard, "BackgroundColor3", "WindowBg")
		Creator.Corner(rightCard, 15)
		Creator.SpecularStroke(rightCard, 1, 0.44, 0.88, "Border")
		Creator.AmbientGlow(rightCard, "Accent")

		-- ==================== PANEL 1: KEY AUTH UI ====================
		local leftInner = Creator.New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 12,
			Parent = leftCard,
		})
		Creator.Padding(leftInner, 22, 22, 20, 22)

		local closeBtn = Creator.New("TextButton", {
			Name = "KeyCloseBtn",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(30, 30),
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = leftInner,
		})
		Theme.Bind(closeBtn, "BackgroundColor3", "ElementBg")
		Creator.Corner(closeBtn, 8)
		Creator.SpecularStroke(closeBtn, 1, 0.68, 0.92, "Border")
		local closeIco = Creator.Icon("x", {
			Size = 14,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "TextMuted",
			ZIndex = 21,
			Parent = closeBtn,
		})
		jan:Add(closeBtn.MouseEnter:Connect(function()
			Creator.Spring(closeBtn, "Snappy", { BackgroundColor3 = Theme.Get("Danger"), BackgroundTransparency = 0.72 })
			Creator.Tween(closeIco, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Danger") })
		end))
		jan:Add(closeBtn.MouseLeave:Connect(function()
			Creator.Spring(closeBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementBg"), BackgroundTransparency = 0.28 })
			Creator.Tween(closeIco, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
		end))

		-- Header with Frameless Brand Logo
		local headerRow = Creator.New("Frame", {
			Size = UDim2.new(1, -38, 0, 44),
			BackgroundTransparency = 1,
			ZIndex = 13,
			Parent = leftInner,
		})
		Creator.List(headerRow, 12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

		local brandIconInput = keyCfg.Icon or "key-round"
		local isAssetLogo = Icons.IsAsset(brandIconInput)
		local logoImg = Creator.Icon(brandIconInput, {
			Size = isAssetLogo and 32 or 22,
			ImageColor3 = (not isAssetLogo) and nil or Color3.fromRGB(255, 255, 255),
			ColorToken = (not isAssetLogo) and "Accent" or nil,
			LayoutOrder = 1,
			ZIndex = 14,
			Parent = headerRow,
		})
		if isAssetLogo then
			logoImg.ScaleType = Enum.ScaleType.Crop
			Creator.Corner(logoImg, 16)
		end

		local titleCol = Creator.New("Frame", {
			Size = UDim2.new(1, -46, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ZIndex = 13,
			Parent = headerRow,
		})
		Creator.List(titleCol, 2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

		Creator.Label({
			Text = keyCfg.Title or "Nyx Access",
			TextSize = 18,
			Weight = "Bold",
			ColorToken = "Text",
			Size = UDim2.new(1, 0, 0, 22),
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			ZIndex = 14,
			Parent = titleCol,
		})
		Creator.Label({
			Text = keyCfg.Subtitle or "Enter your access key to continue.",
			TextSize = 12,
			Weight = "Medium",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 2,
			ZIndex = 14,
			Parent = titleCol,
		})

		local headDivider = Creator.New("Frame", {
			Position = UDim2.fromOffset(0, 56),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			ZIndex = 13,
			Parent = leftInner,
		})
		Theme.Bind(headDivider, "BackgroundColor3", "Divider")

		local formArea = Creator.New("Frame", {
			Position = UDim2.fromOffset(0, 72),
			Size = UDim2.new(1, 0, 1, -72),
			BackgroundTransparency = 1,
			ZIndex = 13,
			Parent = leftInner,
		})

		Creator.Label({
			Text = "ACCESS KEY",
			TextSize = 10,
			Weight = "Bold",
			ColorToken = "TextDim",
			Position = UDim2.fromOffset(2, 0),
			Size = UDim2.new(1, 0, 0, 14),
			ZIndex = 14,
			Parent = formArea,
		})

		local boxWrap = Creator.New("Frame", {
			Name = "KeyInputBox",
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ZIndex = 14,
			Parent = formArea,
		})
		Theme.Bind(boxWrap, "BackgroundColor3", "InputBg")
		Creator.Corner(boxWrap, 9)
		Creator.Padding(boxWrap, 0, 12, 0, 12)
		local boxStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.62,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = boxWrap,
		})
		Theme.Bind(boxStroke, "Color", "Border")

		Creator.Icon("key-round", {
			Size = 15,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			ColorToken = "TextDim",
			ZIndex = 15,
			Parent = boxWrap,
		})

		local keyInput = Creator.New("TextBox", {
			Name = "KeyInput",
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -24, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = keyCfg.Placeholder or "Paste your key here...",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			ZIndex = 15,
			Parent = boxWrap,
		})
		Creator.ApplyFont(keyInput, "Medium")
		Theme.Bind(keyInput, "TextColor3", "Text")
		Theme.Bind(keyInput, "PlaceholderColor3", "TextDim")

		jan:Add(keyInput.Focused:Connect(function()
			Theme.Bind(boxStroke, "Color", "Accent", true)
			Creator.Spring(boxStroke, "Snappy", { Color = Theme.Get("Accent"), Transparency = 0.15 })
		end))
		jan:Add(keyInput.FocusLost:Connect(function()
			Theme.Bind(boxStroke, "Color", "Border", true)
			Creator.Spring(boxStroke, "Snappy", { Color = Theme.Get("Border"), Transparency = 0.62 })
		end))

		-- Remember Key Checkbox (auto-verify only)
		local saveRow = Creator.New("TextButton", {
			Name = "SaveKeyToggle",
			Text = "",
			AutoButtonColor = false,
			Position = UDim2.fromOffset(0, 74),
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = formArea,
		})
		local checkBox = Creator.New("Frame", {
			Name = "Checkbox",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = saveKeyEnabled and 0 or 0.1,
			BorderSizePixel = 0,
			ZIndex = 15,
			Parent = saveRow,
		})
		Theme.Bind(checkBox, "BackgroundColor3", saveKeyEnabled and "Accent" or "InputBg")
		Creator.Corner(checkBox, 5)
		local checkStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = saveKeyEnabled and 0.15 or 0.62,
			Parent = checkBox,
		})
		Theme.Bind(checkStroke, "Color", saveKeyEnabled and "Accent" or "Border")
		local checkMark = Creator.Icon("check", {
			Size = 12,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "AccentText",
			ImageTransparency = saveKeyEnabled and 0 or 1,
			ZIndex = 16,
			Parent = checkBox,
		})
		Creator.Label({
			Text = "Remember key for auto-verify",
			TextSize = 12,
			Weight = "Medium",
			ColorToken = "TextMuted",
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -26, 1, 0),
			ZIndex = 15,
			Parent = saveRow,
		})

		local function refreshCheckbox()
			Theme.Bind(checkBox, "BackgroundColor3", saveKeyEnabled and "Accent" or "InputBg", true)
			Theme.Bind(checkStroke, "Color", saveKeyEnabled and "Accent" or "Border", true)
			Creator.Spring(checkBox, "Snappy", {
				BackgroundColor3 = Theme.Get(saveKeyEnabled and "Accent" or "InputBg"),
				BackgroundTransparency = saveKeyEnabled and 0 or 0.1,
			})
			Creator.Spring(checkStroke, "Snappy", {
				Color = Theme.Get(saveKeyEnabled and "Accent" or "Border"),
				Transparency = saveKeyEnabled and 0.15 or 0.62,
			})
			Creator.Spring(checkMark, "Snappy", { ImageTransparency = saveKeyEnabled and 0 or 1 })
		end

		jan:Add(saveRow.MouseButton1Click:Connect(function()
			saveKeyEnabled = not saveKeyEnabled
			refreshCheckbox()
		end))

		-- Status Notice
		local statusLbl = Creator.Label({
			Name = "StatusLabel",
			Text = "",
			TextSize = 12,
			Weight = "SemiBold",
			ColorToken = "TextMuted",
			Position = UDim2.fromOffset(2, 112),
			Size = UDim2.new(1, -4, 0, 32),
			TextWrapped = true,
			Visible = false,
			ZIndex = 14,
			Parent = formArea,
		})

		local function setStatus(msg, token)
			if not msg or msg == "" then
				statusLbl.Visible = false
				return
			end
			Theme.Bind(statusLbl, "TextColor3", token or "TextMuted", true)
			statusLbl.TextColor3 = Theme.Get(token or "TextMuted")
			statusLbl.Text = msg
			statusLbl.Visible = true
		end

		-- Bottom Action Buttons
		local actionsWrap = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, showGetKey and 86 or 42),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = formArea,
		})
		Creator.List(actionsWrap, 8, Enum.FillDirection.Vertical)

		local verifyBtn = Creator.New("TextButton", {
			Name = "VerifyBtn",
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 15,
			Parent = actionsWrap,
		})
		Theme.Bind(verifyBtn, "BackgroundColor3", "Accent")
		Creator.Corner(verifyBtn, 9)
		Creator.List(verifyBtn, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local verifyScale = Creator.New("UIScale", { Scale = 1, Parent = verifyBtn })
		local verifyIcon = Creator.Icon("shield-check", {
			Size = 15,
			ColorToken = "AccentText",
			LayoutOrder = 1,
			ZIndex = 16,
			Parent = verifyBtn,
		})
		local verifyLabel = Creator.Label({
			Text = "Verify Key",
			TextSize = 13,
			Weight = "Bold",
			ColorToken = "AccentText",
			Size = UDim2.fromOffset(0, 40),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 16,
			Parent = verifyBtn,
		})

		jan:Add(verifyBtn.MouseEnter:Connect(function()
			Creator.Spring(verifyBtn, "Snappy", { BackgroundColor3 = Theme.Get("AccentHover") })
		end))
		jan:Add(verifyBtn.MouseLeave:Connect(function()
			Creator.Spring(verifyBtn, "Snappy", { BackgroundColor3 = Theme.Get("Accent") })
			Creator.Spring(verifyScale, "Snappy", { Scale = 1 })
		end))
		jan:Add(verifyBtn.MouseButton1Down:Connect(function()
			Creator.Spring(verifyScale, "Snappy", { Scale = 0.98 })
		end))
		jan:Add(verifyBtn.MouseButton1Up:Connect(function()
			Creator.Spring(verifyScale, "DockPop", { Scale = 1 })
		end))

		local getKeyBtn = Creator.New("TextButton", {
			Name = "GetKeyBtn",
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 0.16,
			BorderSizePixel = 0,
			Visible = showGetKey,
			LayoutOrder = 2,
			ZIndex = 15,
			Parent = actionsWrap,
		})
		Theme.Bind(getKeyBtn, "BackgroundColor3", "ElementBg")
		Creator.Corner(getKeyBtn, 9)
		Creator.SpecularStroke(getKeyBtn, 1, 0.65, 0.92, "Border")
		Creator.List(getKeyBtn, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local getKeyScale = Creator.New("UIScale", { Scale = 1, Parent = getKeyBtn })
		Creator.Icon("link", {
			Size = 14,
			ColorToken = "TextMuted",
			LayoutOrder = 1,
			ZIndex = 16,
			Parent = getKeyBtn,
		})
		Creator.Label({
			Text = #providers > 0 and "Get Key Providers" or "Get Key",
			TextSize = 12,
			Weight = "SemiBold",
			ColorToken = "Text",
			Size = UDim2.fromOffset(0, 36),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 16,
			Parent = getKeyBtn,
		})

		jan:Add(getKeyBtn.MouseEnter:Connect(function()
			Creator.Spring(getKeyBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementHover") })
		end))
		jan:Add(getKeyBtn.MouseLeave:Connect(function()
			Creator.Spring(getKeyBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementBg") })
			Creator.Spring(getKeyScale, "Snappy", { Scale = 1 })
		end))
		jan:Add(getKeyBtn.MouseButton1Down:Connect(function()
			Creator.Spring(getKeyScale, "Snappy", { Scale = 0.98 })
		end))
		jan:Add(getKeyBtn.MouseButton1Up:Connect(function()
			Creator.Spring(getKeyScale, "DockPop", { Scale = 1 })
		end))

		-- ==================== PANEL 2: CHARACTER HERO + PROVIDER CARDS ====================
		local rightInner = Creator.New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 12,
			Parent = rightCard,
		})
		Creator.Padding(rightInner, 18, 18, 18, 18)

		local activeSideTab = "Profile"

		local segTrack, segPill, tabProfileLbl, tabGetKeyLbl
		if hasProviders then
			segTrack = Creator.New("Frame", {
				Name = "SideTabTrack",
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				ZIndex = 14,
				Parent = rightInner,
			})
			Theme.Bind(segTrack, "BackgroundColor3", "InputBg")
			Creator.Corner(segTrack, 8)
			local stStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.75, Parent = segTrack })
			Theme.Bind(stStroke, "Color", "Border")
			Creator.Padding(segTrack, 3, 3, 3, 3)

			local segInner = Creator.New("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 15,
				Parent = segTrack,
			})

			segPill = Creator.New("Frame", {
				Name = "ActiveTabPill",
				Size = UDim2.fromScale(0.5, 1),
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 15,
				Parent = segInner,
			})
			Theme.Bind(segPill, "BackgroundColor3", "AccentSoft")
			Creator.Corner(segPill, 6)
			local spStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = segPill })
			Theme.Bind(spStroke, "Color", "Accent")

			local tabProfileBtn = Creator.New("TextButton", {
				Name = "TabProfile",
				Text = "",
				AutoButtonColor = false,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(0.5, 1),
				BackgroundTransparency = 1,
				ZIndex = 16,
				Parent = segInner,
			})
			tabProfileLbl = Creator.Label({
				Text = "Profile",
				TextSize = 11,
				Weight = "Bold",
				ColorToken = "Text",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 17,
				Parent = tabProfileBtn,
			})

			local tabGetKeyBtn = Creator.New("TextButton", {
				Name = "TabGetKey",
				Text = "",
				AutoButtonColor = false,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(0.5, 1),
				BackgroundTransparency = 1,
				ZIndex = 16,
				Parent = segInner,
			})
			tabGetKeyLbl = Creator.Label({
				Text = "Get Key",
				TextSize = 11,
				Weight = "Medium",
				ColorToken = "TextMuted",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 17,
				Parent = tabGetKeyBtn,
			})
		else
			local topHead = Creator.New("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				ZIndex = 14,
				Parent = rightInner,
			})
			Creator.List(topHead, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
			Creator.Icon("user", { Size = 14, ColorToken = "Accent", LayoutOrder = 1, ZIndex = 15, Parent = topHead })
			Creator.Label({
				Text = "Verified User",
				TextSize = 13,
				Weight = "Bold",
				ColorToken = "Text",
				Size = UDim2.new(1, -24, 1, 0),
				LayoutOrder = 2,
				ZIndex = 15,
				Parent = topHead,
			})
		end

		local pageTopOffset = hasProviders and 44 or 34

		-- Page A: User Character 3D Hero
		local profilePage = Creator.New("Frame", {
			Name = "ProfilePage",
			Position = UDim2.fromOffset(0, pageTopOffset),
			Size = UDim2.new(1, 0, 1, -pageTopOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = true,
			ZIndex = 13,
			Parent = rightInner,
		})

		local charStage = Creator.New("Frame", {
			Name = "CharacterStage",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 1, -64),
			BackgroundTransparency = 0.14,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 14,
			Parent = profilePage,
		})
		Theme.Bind(charStage, "BackgroundColor3", "InputBg")
		Creator.Corner(charStage, 12)
		Creator.SpecularStroke(charStage, 1, 0.58, 0.90, "Border")
		Creator.AmbientGlow(charStage, "Accent")

		local avatarFallback = Creator.New("ImageLabel", {
			Name = "AvatarFallback",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.88, 0.88),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = player and ("rbxthumb://type=Avatar&id=" .. tostring(player.UserId) .. "&w=420&h=420") or "",
			ZIndex = 15,
			Parent = charStage,
		})

		local charViewport = Creator.New("ViewportFrame", {
			Name = "CharacterViewport",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(225, 232, 246),
			LightColor = Color3.fromRGB(255, 250, 245),
			LightDirection = Vector3.new(-0.5, -0.7, -0.6),
			Visible = false,
			ZIndex = 16,
			Parent = charStage,
		})
		local vpWorld = Creator.New("WorldModel", {
			Parent = charViewport,
		})
		local vpCam = Creator.New("Camera", {
			FieldOfView = 32,
			Parent = charViewport,
		})
		charViewport.CurrentCamera = vpCam

		local baseCamCF = CFrame.new()
		local lookFocus = Vector3.zero
		local camRadius = 4.2
		local camHeightDelta = 0.25

		local function loadCharacterRig(char)
			if destroyed then
				return
			end
			for _, old in ipairs(vpWorld:GetChildren()) do
				old:Destroy()
			end
			local cloned = cloneCharacterSafe(char)
			if not cloned then
				charViewport.Visible = false
				avatarFallback.Visible = true
				return
			end
			cloned.Parent = vpWorld
			local okBox, boxCF, boxSize = pcall(function()
				return cloned:GetBoundingBox()
			end)
			if not okBox or not boxCF or boxSize.Y <= 0.1 then
				cloned:Destroy()
				charViewport.Visible = false
				avatarFallback.Visible = true
				return
			end
			local hrp = cloned:FindFirstChild("HumanoidRootPart") or cloned.PrimaryPart
			local frontVec = hrp and hrp.CFrame.LookVector or Vector3.new(0, 0, -1)
			local flatFront = Vector3.new(frontVec.X, 0, frontVec.Z)
			if flatFront.Magnitude < 0.05 then
				flatFront = Vector3.new(0, 0, -1)
			else
				flatFront = flatFront.Unit
			end
			local halfFov = math.rad(vpCam.FieldOfView * 0.5)
			local tanHalf = math.tan(halfFov)
			local distY = (boxSize.Y * 0.58) / tanHalf
			local distX = (boxSize.X * 0.68) / (tanHalf * 1.05)
			camRadius = math.max(distY, distX, 4.5)
			lookFocus = Vector3.new(boxCF.Position.X, boxCF.Position.Y + boxSize.Y * 0.05, boxCF.Position.Z)
			camHeightDelta = boxSize.Y * 0.04
			local heroDir = (CFrame.Angles(0, math.rad(10), 0) * flatFront).Unit
			baseCamCF = CFrame.lookAt(lookFocus + heroDir * camRadius + Vector3.new(0, camHeightDelta, 0), lookFocus)
			vpCam.CFrame = baseCamCF
			charViewport.Visible = true
			avatarFallback.Visible = false
		end

		if player then
			if player.Character then
				loadCharacterRig(player.Character)
			end
			jan:Add(player.CharacterAdded:Connect(function(newChar)
				task.wait(0.35)
				loadCharacterRig(newChar)
			end))
		end

		-- User Identity Footer under Character
		local idFooter = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
			ZIndex = 14,
			Parent = profilePage,
		})
		Theme.Bind(idFooter, "BackgroundColor3", "ElementBg")
		Creator.Corner(idFooter, 10)
		Creator.Padding(idFooter, 8, 12, 8, 12)
		local idStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.80, Parent = idFooter })
		Theme.Bind(idStroke, "Color", "Border")

		Creator.Label({
			Text = player and player.DisplayName or "Player",
			TextSize = 14,
			Weight = "Bold",
			ColorToken = "Text",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, -78, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = idFooter,
		})
		Creator.Label({
			Text = player and ("@" .. player.Name) or "@guest",
			TextSize = 11,
			Weight = "Medium",
			ColorToken = "TextMuted",
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, -78, 0, 15),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = idFooter,
		})

		local stateBadge = Creator.New("Frame", {
			Name = "StateBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 15,
			Parent = idFooter,
		})
		Theme.Bind(stateBadge, "BackgroundColor3", "InputBg")
		Creator.Corner(stateBadge, 6)
		Creator.Padding(stateBadge, 0, 8, 0, 8)
		Creator.List(stateBadge, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local stateDot = Creator.New("Frame", {
			Size = UDim2.fromOffset(6, 6),
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 16,
			Parent = stateBadge,
		})
		Theme.Bind(stateDot, "BackgroundColor3", "Warning")
		Creator.Corner(stateDot, 3)
		local stateLbl = Creator.Label({
			Text = "Locked",
			TextSize = 10,
			Weight = "Bold",
			ColorToken = "TextMuted",
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 16,
			Parent = stateBadge,
		})

		-- Page B: Get Key Provider Cards
		local providersPage = Creator.New("Frame", {
			Name = "ProvidersPage",
			Position = UDim2.fromOffset(0, pageTopOffset),
			Size = UDim2.new(1, 0, 1, -pageTopOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 13,
			Parent = rightInner,
		})

		local provScroll = Creator.New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ZIndex = 14,
			Parent = providersPage,
		})
		Theme.Bind(provScroll, "ScrollBarImageColor3", "Divider")
		Creator.Padding(provScroll, 2, 4, 4, 2)
		Creator.List(provScroll, 8, Enum.FillDirection.Vertical)

		for idx, prov in ipairs(providers) do
			local pTitle = tostring(prov.Title or prov.Name or ("Provider " .. idx))
			local pDesc = tostring(prov.Desc or prov.Subtitle or prov.Link or "")
			local pImg = prov.Image or prov.Icon
			local hasImg = type(pImg) == "string" and pImg ~= ""

			local cardBtn = Creator.New("TextButton", {
				Name = "ProviderCard_" .. tostring(idx),
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(1, 0, 0, 62),
				BackgroundTransparency = 0.22,
				BorderSizePixel = 0,
				LayoutOrder = idx,
				ZIndex = 15,
				Parent = provScroll,
			})
			Theme.Bind(cardBtn, "BackgroundColor3", "ElementBg")
			Creator.Corner(cardBtn, 10)
			Creator.Padding(cardBtn, 10, 12, 10, 10)
			local cStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.78, Parent = cardBtn })
			Theme.Bind(cStroke, "Color", "Border")

			local textLeftX = 0
			if hasImg then
				local isAsset = Icons.IsAsset(pImg)
				local imgHolder = Creator.New("Frame", {
					Name = "ProviderMedia",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.fromOffset(42, 42),
					BackgroundTransparency = isAsset and 0.1 or 0.2,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 16,
					Parent = cardBtn,
				})
				Theme.Bind(imgHolder, "BackgroundColor3", isAsset and "InputBg" or "AccentSoft")
				Creator.Corner(imgHolder, 8)
				local imgView = Creator.Icon(pImg, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = isAsset and UDim2.fromScale(1, 1) or UDim2.fromOffset(20, 20),
					ImageColor3 = isAsset and Color3.fromRGB(255, 255, 255) or nil,
					ColorToken = (not isAsset) and "Accent" or nil,
					ZIndex = 17,
					Parent = imgHolder,
				})
				if isAsset then
					imgView.ScaleType = Enum.ScaleType.Crop
					Creator.Corner(imgView, 8)
				end
				textLeftX = 52
			end

			local textWrap = Creator.New("Frame", {
				Position = UDim2.fromOffset(textLeftX, 0),
				Size = UDim2.new(1, -(textLeftX + 62), 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 16,
				Parent = cardBtn,
			})
			Creator.List(textWrap, 2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
			Creator.Label({
				Text = pTitle,
				TextSize = 13,
				Weight = "Bold",
				ColorToken = "Text",
				Size = UDim2.new(1, 0, 0, 17),
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 1,
				ZIndex = 17,
				Parent = textWrap,
			})
			Creator.Label({
				Text = pDesc,
				TextSize = 11,
				Weight = "Medium",
				ColorToken = "TextMuted",
				Size = UDim2.new(1, 0, 0, 14),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Visible = pDesc ~= "",
				LayoutOrder = 2,
				ZIndex = 17,
				Parent = textWrap,
			})

			local actionBadge = Creator.New("Frame", {
				Name = "ActionBadge",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(52, 24),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 16,
				Parent = cardBtn,
			})
			Theme.Bind(actionBadge, "BackgroundColor3", "AccentSoft")
			Creator.Corner(actionBadge, 6)
			local badgeLbl = Creator.Label({
				Text = "Copy",
				TextSize = 11,
				Weight = "SemiBold",
				ColorToken = "Accent",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 17,
				Parent = actionBadge,
			})

			jan:Add(cardBtn.MouseEnter:Connect(function()
				Creator.Spring(cardBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementHover") })
				Creator.Spring(cStroke, "Snappy", { Transparency = 0.52 })
			end))
			jan:Add(cardBtn.MouseLeave:Connect(function()
				Creator.Spring(cardBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementBg") })
				Creator.Spring(cStroke, "Snappy", { Transparency = 0.78 })
			end))
			jan:Add(cardBtn.MouseButton1Click:Connect(function()
				if type(prov.Callback) == "function" then
					task.spawn(prov.Callback, prov)
				end
				if type(prov.Link) == "string" and #prov.Link > 0 then
					Env.CopyToClipboard(prov.Link)
					setStatus("Copied link for " .. pTitle .. " to clipboard.", "Success")
					Nyx:Notify({
						Title = pTitle,
						Content = "Key link copied to clipboard.",
						Type = "Info",
						Duration = 3,
					})
				end
				badgeLbl.Text = "Copied"
				Theme.Bind(badgeLbl, "TextColor3", "Success", true)
				badgeLbl.TextColor3 = Theme.Get("Success")
				task.delay(1.8, function()
					if not destroyed and badgeLbl.Parent then
						badgeLbl.Text = "Copy"
						Theme.Bind(badgeLbl, "TextColor3", "Accent", true)
						badgeLbl.TextColor3 = Theme.Get("Accent")
					end
				end)
			end))
		end

		local tabPulse = 0
		local function switchSideTab(targetTab)
			if not hasProviders then
				return
			end
			activeSideTab = targetTab
			tabPulse = 1
			local toProviders = (targetTab == "Providers")
			if segPill then
				Creator.Spring(segPill, "Pill", { Position = UDim2.fromScale(toProviders and 0.5 or 0, 0) })
			end
			if tabProfileLbl and tabGetKeyLbl then
				Theme.Bind(tabProfileLbl, "TextColor3", toProviders and "TextMuted" or "Text", true)
				Theme.Bind(tabGetKeyLbl, "TextColor3", toProviders and "Text" or "TextMuted", true)
				Creator.ApplyFont(tabProfileLbl, toProviders and "Medium" or "Bold")
				Creator.ApplyFont(tabGetKeyLbl, toProviders and "Bold" or "Medium")
				Creator.Spring(tabProfileLbl, "Snappy", { TextColor3 = Theme.Get(toProviders and "TextMuted" or "Text") })
				Creator.Spring(tabGetKeyLbl, "Snappy", { TextColor3 = Theme.Get(toProviders and "Text" or "TextMuted") })
			end
			if toProviders then
				profilePage.Visible = false
				Creator.SpringSnap(providersPage, { Position = UDim2.fromOffset(18, pageTopOffset) })
				providersPage.Visible = true
				Creator.Spring(providersPage, "MacOpen", { Position = UDim2.fromOffset(0, pageTopOffset) })
			else
				providersPage.Visible = false
				Creator.SpringSnap(profilePage, { Position = UDim2.fromOffset(-18, pageTopOffset) })
				profilePage.Visible = true
				Creator.Spring(profilePage, "MacOpen", { Position = UDim2.fromOffset(0, pageTopOffset) })
			end
		end

		if hasProviders and segTrack then
			local segButtons = segTrack:GetDescendants()
			for _, obj in ipairs(segButtons) do
				if obj:IsA("TextButton") and obj.Name == "TabProfile" then
					jan:Add(obj.MouseButton1Click:Connect(function()
						switchSideTab("Profile")
					end))
				elseif obj:IsA("TextButton") and obj.Name == "TabGetKey" then
					jan:Add(obj.MouseButton1Click:Connect(function()
						switchSideTab("Providers")
					end))
				end
			end
		end

		-- ==================== ANIMATION & 3D PARALLAX ====================
		Creator.Spring(leftScale, "MacOpen", { Scale = 1 })
		task.delay(0.12, function()
			if not destroyed and not closing then
				Creator.Spring(rightScale, "MacOpen", { Scale = 1 })
			end
		end)

		local enterProgress = 0
		local p2Progress = 0
		local p2Open = false
		local shakeStrength = 0
		local mx, my = 0, 0
		local unlockSlide = 0

		task.delay(0.12, function()
			if not destroyed then
				p2Open = true
			end
		end)

		if use3D then
			renderCounter += 1
			renderStepName = "NyxKey3D_" .. tostring(renderCounter)
			RunService:BindToRenderStep(renderStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
				local cam = workspace.CurrentCamera
				if destroyed or not cam or not partLeft.Parent then
					return
				end
				local clampedDt = math.clamp(dt, 0.0001, 0.05)
				local vp = Env.GetViewportSize()
				local loc = UserInputService:GetMouseLocation()
				local targetMx = math.clamp((loc.X / math.max(1, vp.X) - 0.5) * 2, -1, 1)
				local targetMy = math.clamp((loc.Y / math.max(1, vp.Y) - 0.5) * 2, -1, 1)
				local lerpAlpha = 1 - math.exp(-10 * clampedDt)
				mx += (targetMx - mx) * lerpAlpha
				my += (targetMy - my) * lerpAlpha

				enterProgress += (1 - enterProgress) * (1 - math.exp(-9 * clampedDt))
				local p2Target = closing and 0 or (p2Open and 1 or 0)
				local p2Speed = closing and 12 or 8.5
				p2Progress += (p2Target - p2Progress) * (1 - math.exp(-p2Speed * clampedDt))

				if closing then
					unlockSlide += (1 - unlockSlide) * (1 - math.exp(-9 * clampedDt))
				end
				shakeStrength = shakeStrength * math.exp(-14 * clampedDt)
				tabPulse = tabPulse * math.exp(-11 * clampedDt)

				local baseDepth = 5.2
				local depth = baseDepth + (1 - enterProgress) * 1.4 + unlockSlide * 2.2
				local visH = 2 * depth * math.tan(math.rad(cam.FieldOfView * 0.5))
				local aspect = vp.X / math.max(1, vp.Y)
				local visW = visH * aspect
				local hStuds = math.min(visH * 0.64, visW * 0.43)
				local wLeft = hStuds
				local wRight = hStuds * (360 / 440)
				local gap = hStuds * 0.09

				partLeft.Size = Vector3.new(wLeft, hStuds, 0.05)
				partRight.Size = Vector3.new(wRight, hStuds, 0.05)

				local shakeX = math.sin(os.clock() * 44) * shakeStrength * 0.14
				local camCF = cam.CFrame
				local faceCam = camCF.Rotation * CFrame.Angles(0, math.pi, 0)
				local pitchOffset = (1 - enterProgress) * math.rad(-4)

				local baseLeftX = -(wRight * 0.5 + gap * 0.5)
				local leftOffsetX = baseLeftX * p2Progress + shakeX
				local leftPos = (camCF * CFrame.new(leftOffsetX, 0, -depth)).Position
				local leftRot = faceCam * CFrame.Angles(math.rad(-my * 2.8) + pitchOffset, math.rad(12 + mx * 3.8), 0)
				partLeft.CFrame = CFrame.new(leftPos) * leftRot

				local rightTargetX = (wLeft * 0.5 + gap * 0.5)
				local rightStartX = leftOffsetX + 0.1
				local rightOffsetX = rightStartX + (rightTargetX - rightStartX) * p2Progress
				local rightDepth = depth + (1 - p2Progress) * 0.45 - tabPulse * 0.12
				local rightPos = (camCF * CFrame.new(rightOffsetX, 0, -rightDepth)).Position
				local rightRot = faceCam * CFrame.Angles(math.rad(-my * 2.8) + pitchOffset, math.rad(-14 + mx * 3.8 + (1 - p2Progress) * 14), 0)
				partRight.CFrame = CFrame.new(rightPos) * rightRot

				if charViewport.Visible and activeSideTab == "Profile" then
					local rotAngle = math.rad(-mx * 11)
					local yawMat = CFrame.new(lookFocus) * CFrame.Angles(0, rotAngle, 0) * CFrame.new(-lookFocus)
					vpCam.CFrame = yawMat * baseCamCF
				end
			end)
		end

		-- ==================== BUTTON HANDLERS ====================
		local unlocked = false
		local verifying = false

		local function triggerExit(afterFn)
			Creator.Spring(leftScale, "MacClose", { Scale = 0.01 })
			Creator.Spring(rightScale, "MacClose", { Scale = 0.01 })
			if backdrop2D then
				Creator.Spring(backdrop2D, "FadeOut", { BackgroundTransparency = 1 })
			end
			finishAndShow(afterFn)
		end

		jan:Add(closeBtn.MouseButton1Click:Connect(function()
			if unlocked or verifying then
				return
			end
			triggerExit(function()
				if type(keyCfg.OnClose) == "function" then
					task.spawn(keyCfg.OnClose)
				end
				if type(onClosed) == "function" then
					onClosed()
				end
			end)
		end))

		jan:Add(getKeyBtn.MouseButton1Click:Connect(function()
			if type(keyCfg.OnGetKey) == "function" then
				task.spawn(keyCfg.OnGetKey)
			end
			if hasProviders then
				switchSideTab("Providers")
				if #providers == 1 and type(providers[1].Link) == "string" and #providers[1].Link > 0 then
					Env.CopyToClipboard(providers[1].Link)
					setStatus("Copied key link to clipboard.", "Success")
					Nyx:Notify({ Title = "Key Link", Content = "Link copied to clipboard.", Type = "Info", Duration = 3 })
				end
			else
				setStatus("No provider links configured.", "Warning")
			end
		end))

		local function handleVerify()
			if unlocked or verifying or closing then
				return
			end
			verifying = true
			verifyLabel.Text = "Verifying..."
			verifyIcon.Visible = false
			setStatus("Checking access key...", "Accent")

			local candidate = keyInput.Text
			task.spawn(function()
				local ok, msg = runVerify(candidate)
				verifying = false
				if destroyed or closing then
					return
				end
				if ok then
					unlocked = true
					local trimmed = tostring(candidate or ""):gsub("^%s*(.-)%s*$", "%1")
					if saveKeyEnabled then
						persistKey(trimmed)
					else
						clearSavedKey()
					end
					verifyLabel.Text = "Unlocked"
					verifyIcon.Visible = true
					Theme.Bind(verifyBtn, "BackgroundColor3", "Success", true)
					Creator.Spring(verifyBtn, "Snappy", { BackgroundColor3 = Theme.Get("Success") })
					Theme.Bind(stateDot, "BackgroundColor3", "Success", true)
					stateDot.BackgroundColor3 = Theme.Get("Success")
					stateLbl.Text = "Verified"
					Theme.Bind(stateLbl, "TextColor3", "Success", true)
					stateLbl.TextColor3 = Theme.Get("Success")
					setStatus(msg or "Access granted.", "Success")
					task.wait(0.24)
					triggerExit(onUnlocked)
				else
					verifyLabel.Text = "Verify Key"
					verifyIcon.Visible = true
					shakeStrength = 1
					Theme.Bind(boxStroke, "Color", "Danger", true)
					Creator.Spring(boxStroke, "Snappy", { Color = Theme.Get("Danger"), Transparency = 0.15 })
					setStatus(msg or "Invalid key. Please try again.", "Danger")
				end
			end)
		end

		jan:Add(verifyBtn.MouseButton1Click:Connect(handleVerify))
		jan:Add(keyInput.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				handleVerify()
			end
		end))
	end

	-- Auto-verify saved key strictly when SaveKey is enabled and file exists
	if keyCfg.SaveKey == true and Env.IsFile(saveFile) then
		local saved = Env.ReadFile(saveFile)
		task.spawn(function()
			local ok = runVerify(saved)
			if ok then
				cleanupAll()
				if type(onUnlocked) == "function" then
					onUnlocked()
				end
			else
				clearSavedKey()
				mountUI()
			end
		end)
	else
		mountUI()
	end

	return {
		Destroy = cleanupAll,
	}
end
end

-- Module: Overlays/Notification
__NYX_MODULES["Overlays/Notification"] = function(__require)
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local Notification = {}
Notification.__index = Notification

local TYPE_CONFIG = {
	Info = { Token = "Accent", Icon = "info" },
	Success = { Token = "Success", Icon = "circle-check" },
	Warning = { Token = "Warning", Icon = "triangle-alert" },
	Error = { Token = "Danger", Icon = "circle-x" },
}

function Notification.new(Nyx)
	local self = setmetatable({
		Nyx = Nyx,
		Holder = nil,
	}, Notification)
	return self
end

function Notification:_EnsureHolder()
	if self.Holder and self.Holder.Parent then
		return self.Holder
	end
	local gui = self.Nyx:_EnsureGui()
	local holder = Creator.New("Frame", {
		Name = "NyxNotifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 310, 1, -36),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = gui,
	})
	Creator.List(holder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	self.Nyx.Janitor:Add(holder)
	self.Holder = holder
	return holder
end

function Notification:Push(config)
	config = config or {}
	local title = config.Title or config.Name or "Notification"
	local content = config.Content or config.Desc or ""
	local duration = config.Duration or config.Time or 4
	local kind = TYPE_CONFIG[config.Type or "Info"] or TYPE_CONFIG.Info
	local iconName = config.Icon or config.Image or kind.Icon
	local accentToken = kind.Token

	local holder = self:_EnsureHolder()

	local wrapper = Creator.New("Frame", {
		Name = "ToastWrapper",
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = holder,
	})

	local toastCanvas = Creator.New("CanvasGroup", {
		Name = "ToastCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 36, 0.5, 0),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 201,
		Parent = wrapper,
	})

	local card = Creator.New("TextButton", {
		Name = "ToastCard",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 201,
		Parent = toastCanvas,
	})
	Theme.Bind(card, "BackgroundColor3", "CardBg")
	Creator.Corner(card, 11)
	Creator.SpecularStroke(card, 1, 0.52, 0.88, "Border")
	Creator.SyncSize(wrapper, card)

	local body = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 202,
		Parent = card,
	})
	Creator.Padding(body, 10, 12, 16, 12)
	Creator.List(body, 4, Enum.FillDirection.Vertical)

	local headerRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 202,
		Parent = body,
	})

	local iconBadge = Creator.New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 203,
		Parent = headerRow,
	})
	Theme.Bind(iconBadge, "BackgroundColor3", "ElementBg")
	Creator.Corner(iconBadge, 6)
	Creator.Icon(iconName, {
		Size = 13,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ColorToken = accentToken,
		ZIndex = 204,
		Parent = iconBadge,
	})

	Creator.Label({
		Text = title,
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -27, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 203,
		Parent = headerRow,
	})

	if content ~= "" then
		Creator.Label({
			Text = content,
			TextSize = 12,
			Weight = "Regular",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 203,
			Parent = body,
		})
	end

	-- Bottom timer progress bar (inset with rounded ends inside toast corner radius)
	local progressBg = Creator.New("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -6),
		Size = UDim2.new(1, -20, 0, 3),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 205,
		Parent = card,
	})
	Theme.Bind(progressBg, "BackgroundColor3", "Divider")
	Creator.Corner(progressBg, 2)

	local progressFill = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 206,
		Parent = progressBg,
	})
	Theme.Bind(progressFill, "BackgroundColor3", accentToken)
	Creator.Corner(progressFill, 2)

	local dismissed = false
	local function dismiss()
		if dismissed or not card.Parent then
			return
		end
		dismissed = true
		Creator.Spring(toastCanvas, "MacClose", {
			Position = UDim2.new(0.5, 32, 0.5, 0),
		})
		Creator.Spring(toastCanvas, "FadeOut", {
			GroupTransparency = 1,
		}, function()
			if wrapper and wrapper.Parent then
				wrapper:Destroy()
			end
		end)
	end

	card.MouseButton1Click:Connect(dismiss)

	-- Slide in & start progress countdown
	Creator.Spring(toastCanvas, "MacOpen", { Position = UDim2.fromScale(0.5, 0.5) })
	Creator.Spring(toastCanvas, "FadeIn", { GroupTransparency = 0 })
	Creator.Tween(progressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 1, 0),
	})

	task.delay(duration, dismiss)
	return { Dismiss = dismiss }
end

return Notification
end

-- Module: Overlays/SearchPalette
__NYX_MODULES["Overlays/SearchPalette"] = function(__require)
local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local UserInputService = Env.Services.UserInputService

return function(Nyx, window)
	Nyx:_HideTooltip()
	local gui = Nyx:_EnsureGui()
	local existing = gui:FindFirstChild("NyxSearchBackdrop")
	if existing then
		existing:Destroy()
		return
	end

	local backdrop = Creator.New("TextButton", {
		Name = "NyxSearchBackdrop",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 100,
		Parent = gui,
	})

	local paletteW = math.min(440, Env.GetViewportSize().X - 32)
	local paletteWrapper = Creator.New("Frame", {
		Name = "SearchWrapper",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.16, 10),
		Size = UDim2.fromOffset(paletteW, 200),
		BackgroundTransparency = 1,
		ZIndex = 101,
		Parent = backdrop,
	})

	local paletteCanvas = Creator.New("CanvasGroup", {
		Name = "SearchCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = paletteWrapper,
	})

	local palette = Creator.New("Frame", {
		Name = "SearchPalette",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, paletteW, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = paletteCanvas,
	})
	Theme.Bind(palette, "BackgroundColor3", "WindowBg")
	Creator.Corner(palette, 13)
	Creator.SpecularStroke(palette, 1, 0.44, 0.88, "Border")
	Creator.SyncSize(paletteWrapper, palette)
	Creator.List(palette, 0, Enum.FillDirection.Vertical)

	local scale = Creator.New("UIScale", { Scale = 0.88, Parent = paletteWrapper })

	-- Search Input Header
	local inputBar = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 102,
		Parent = palette,
	})
	Creator.Padding(inputBar, 0, 14, 0, 14)

	Creator.Icon("search", {
		Size = 15,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ColorToken = "Accent",
		ZIndex = 103,
		Parent = inputBar,
	})

	local searchBox = Creator.New("TextBox", {
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -68, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Jump to any feature, tab, or section...",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 103,
		Parent = inputBar,
	})
	Creator.ApplyFont(searchBox, "Medium")
	Theme.Bind(searchBox, "TextColor3", "Text")
	Theme.Bind(searchBox, "PlaceholderColor3", "TextDim")

	local escPill = Creator.New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(36, 20),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 103,
		Parent = inputBar,
	})
	Theme.Bind(escPill, "BackgroundColor3", "ElementBg")
	Creator.Corner(escPill, 5)
	Creator.Label({
		Text = "ESC",
		TextSize = 10,
		Weight = "SemiBold",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 104,
		Parent = escPill,
	})

	local divider = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 102,
		Parent = palette,
	})
	Theme.Bind(divider, "BackgroundColor3", "Divider")

	local resultScroll = Creator.New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 220),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		LayoutOrder = 3,
		ZIndex = 102,
		Parent = palette,
	})
	Theme.Bind(resultScroll, "ScrollBarImageColor3", "Divider")
	Creator.Padding(resultScroll, 6, 8, 8, 8)
	Creator.List(resultScroll, 4, Enum.FillDirection.Vertical)

	local emptyLabel = Creator.Label({
		Text = "No matching controls found.",
		TextSize = 12,
		Weight = "Medium",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 48),
		Visible = false,
		ZIndex = 103,
		Parent = resultScroll,
	})

	local closed = false
	local keyConn
	local function close()
		if closed then
			return
		end
		closed = true
		if keyConn then
			keyConn:Disconnect()
		end
		Creator.Spring(backdrop, "FadeOut", { BackgroundTransparency = 1 })
		Creator.Spring(paletteWrapper, "MacClose", { Position = UDim2.new(0.5, 0, 0.16, 10) })
		Creator.Spring(scale, "MacClose", { Scale = 0.92 })
		Creator.Spring(paletteCanvas, "FadeOut", { GroupTransparency = 1 }, function()
			if backdrop.Parent then
				backdrop:Destroy()
			end
		end)
	end

	local topMatch = nil
	local rendered = {}

	local function renderResults(query)
		for _, r in ipairs(rendered) do
			r:Destroy()
		end
		table.clear(rendered)
		topMatch = nil

		local q = (query or ""):lower()
		local count = 0
		for _, item in ipairs(window.SearchItems) do
			local hay = (item.Title .. " " .. item.Desc .. " " .. item.Tab.Title .. " " .. item.Section.Title):lower()
			if q == "" or hay:find(q, 1, true) then
				count += 1
				if count > 24 then
					break
				end
				if not topMatch then
					topMatch = item
				end

				local rowBtn = Creator.New("TextButton", {
					Text = "",
					AutoButtonColor = false,
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundTransparency = count == 1 and 0.25 or 0.75,
					BorderSizePixel = 0,
					LayoutOrder = count,
					ZIndex = 103,
					Parent = resultScroll,
				})
				Theme.Bind(rowBtn, "BackgroundColor3", count == 1 and "AccentSoft" or "ElementBg")
				Creator.Corner(rowBtn, 8)
				Creator.Padding(rowBtn, 0, 10, 0, 10)

				Creator.Label({
					Text = item.Title,
					TextSize = 12,
					Weight = "SemiBold",
					ColorToken = "Text",
					Position = UDim2.fromOffset(0, 4),
					Size = UDim2.new(1, -24, 0, 15),
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 104,
					Parent = rowBtn,
				})
				Creator.Label({
					Text = item.Tab.Title .. "  ›  " .. item.Section.Title,
					TextSize = 10,
					Weight = "Medium",
					ColorToken = "TextMuted",
					Position = UDim2.fromOffset(0, 20),
					Size = UDim2.new(1, -24, 0, 13),
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 104,
					Parent = rowBtn,
				})
				Creator.Icon("corner-down-right", {
					Size = 13,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					ColorToken = "TextDim",
					ZIndex = 104,
					Parent = rowBtn,
				})

				rowBtn.MouseButton1Click:Connect(function()
					close()
					if item.FocusFn then
						item.FocusFn()
					end
				end)
				table.insert(rendered, rowBtn)
			end
		end

		emptyLabel.Visible = (count == 0)
		local listH = math.clamp(count * 42 + 14, 62, 240)
		resultScroll.Size = UDim2.new(1, 0, 0, listH)
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		renderResults(searchBox.Text)
	end)

	searchBox.FocusLost:Connect(function(enterPressed)
		if enterPressed and topMatch then
			local target = topMatch
			close()
			if target.FocusFn then
				target.FocusFn()
			end
		end
	end)

	keyConn = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			close()
		end
	end)

	backdrop.MouseButton1Click:Connect(close)

	renderResults("")
	Creator.SpringSnap(scale, { Scale = 0.92 })
	Creator.Spring(backdrop, "FadeIn", { BackgroundTransparency = 0.45 })
	Creator.Spring(paletteWrapper, "MacOpen", { Position = UDim2.new(0.5, 0, 0.16, 0) })
	Creator.Spring(scale, "MacOpen", { Scale = 1 })
	Creator.Spring(paletteCanvas, "FadeIn", { GroupTransparency = 0 })
	task.defer(function()
		if searchBox.Parent then
			searchBox:CaptureFocus()
		end
	end)
end
end

-- Module: Overlays/Watermark
__NYX_MODULES["Overlays/Watermark"] = function(__require)
local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")

local StatsService = Env.Services.Stats

return function(Nyx, config)
	config = config or {}
	local title = config.Title or "Nyx UI"
	local icon = config.Icon or "sparkles"
	local showFps = config.ShowFPS ~= false
	local showPing = config.ShowPing ~= false

	local jan = Janitor.new()
	Nyx.Janitor:Add(jan)

	local gui = Nyx:_EnsureGui()

	local wrapper = Creator.New("Frame", {
		Name = "NyxWatermark",
		AnchorPoint = config.AnchorPoint or Vector2.new(1, 0),
		Position = config.Position or UDim2.new(1, -18, 0, 14),
		Size = UDim2.fromOffset(120, 32),
		BackgroundTransparency = 1,
		Visible = config.Visible ~= false,
		Active = true,
		ZIndex = 60,
		Parent = gui,
	})
	jan:Add(wrapper)

	local pill = Creator.New("Frame", {
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		BorderSizePixel = 0,
		ZIndex = 61,
		Parent = wrapper,
	})
	Theme.Bind(pill, "BackgroundColor3", "WindowBg")
	Creator.Corner(pill, 16)
	Creator.SpecularStroke(pill, 1, 0.48, 0.88, "Border")
	Creator.SyncSize(wrapper, pill, jan)
	Creator.Padding(pill, 0, 12, 0, 10)
	Creator.List(pill, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local isAssetIcon = Icons.IsAsset(icon)
	local useTint = (config.IconTint ~= nil) and (config.IconTint == true) or (not isAssetIcon)
	local wmIcon = Creator.Icon(icon, {
		Size = isAssetIcon and 18 or 13,
		ImageColor3 = (not useTint) and Color3.fromRGB(255, 255, 255) or nil,
		ColorToken = useTint and "Accent" or nil,
		LayoutOrder = 1,
		ZIndex = 62,
		Parent = pill,
	})
	if isAssetIcon and not useTint then
		wmIcon.ScaleType = Enum.ScaleType.Crop
		Creator.Corner(wmIcon, 9)
	end

	local titleLbl = Creator.Label({
		Text = title,
		TextSize = 12,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 62,
		Parent = pill,
	})

	local metricsLbl = Creator.Label({
		Text = "",
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextMuted",
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = showFps or showPing,
		LayoutOrder = 3,
		ZIndex = 62,
		Parent = pill,
	})

	local hitbox = Creator.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 65,
		Parent = wrapper,
	})
	Creator.MakeDraggable(hitbox, wrapper, jan)

	jan:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(pill, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
	end))

	if showFps or showPing then
		local thread = task.spawn(function()
			while wrapper.Parent do
				local parts = {}
				if showFps then
					local fps = math.floor(1 / math.max(Env.Services.RunService.RenderStepped:Wait(), 0.001))
					table.insert(parts, tostring(math.clamp(fps, 1, 999)) .. " FPS")
				end
				if showPing then
					local pingMs = 0
					pcall(function()
						pingMs = math.round(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue())
					end)
					table.insert(parts, tostring(pingMs) .. " ms")
				end
				metricsLbl.Text = "|  " .. table.concat(parts, "  |  ")
				task.wait(0.6)
			end
		end)
		jan:Add(thread)
	end

	local handle = {}
	function handle:SetTitle(newTitle)
		titleLbl.Text = tostring(newTitle or "")
	end
	function handle:SetVisible(visible)
		wrapper.Visible = visible == true
	end
	function handle:Destroy()
		jan:Destroy()
	end
	return handle
end
end

-- Module: init
__NYX_MODULES["init"] = function(__require)
local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Signal = __require("Core/Signal")
local Spring = __require("Core/Spring")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")
local Config = __require("Core/Config")

local Section = __require("Layout/Section")
local Window = __require("Layout/Window")

-- Register all interactive components
Section._RegisterComponent("Toggle", __require("Components/Toggle"))
Section._RegisterComponent("Button", __require("Components/Button"))
Section._RegisterComponent("Slider", __require("Components/Slider"))
Section._RegisterComponent("Dropdown", __require("Components/Dropdown"))
Section._RegisterComponent("Input", __require("Components/Input"))
Section._RegisterComponent("Keybind", __require("Components/Keybind"))
Section._RegisterComponent("Colorpicker", __require("Components/Colorpicker"))
Section._RegisterComponent("Segmented", __require("Components/Segmented"))
Section._RegisterComponent("Paragraph", __require("Components/Paragraph"))
Section._RegisterComponent("Label", __require("Components/Label"))
Section._RegisterComponent("Divider", __require("Components/Divider"))

local Notification = __require("Overlays/Notification")
local DialogOverlay = __require("Overlays/Dialog")
local SearchPalette = __require("Overlays/SearchPalette")
local WatermarkOverlay = __require("Overlays/Watermark")
local KeySystemOverlay = __require("Overlays/KeySystem")
local KeybindHUD = __require("Overlays/KeybindHUD")
local ConfigTabBuilder = __require("Overlays/ConfigTab")

local UserInputService = Env.Services.UserInputService

local Nyx = {
	Version = "1.0.0",
	Janitor = Janitor.new(),
	Flags = {},
	Theme = Theme,
	Themes = Theme.Presets,
	Icons = Icons,
	Config = Config,
	KeybindsChanged = Signal.new(),
	_gui = nil,
	_tooltip = nil,
	_notifier = nil,
	_keybindHUD = nil,
	_activeKeySystem = nil,
	_keybinds = {},
	_windows = {},
}

Nyx._notifier = Notification.new(Nyx)

function Nyx:_EnsureGui()
	if self._gui and self._gui.Parent then
		return self._gui
	end
	local gui = Env.MountGui("NyxUI_Root")
	self._gui = gui
	self.Janitor:Add(gui)
	self.Janitor:Add(gui.Destroying:Connect(function()
		self:Destroy()
	end))
	return gui
end

function Nyx:_EnsureTooltip()
	if self._tooltip and self._tooltip.Frame and self._tooltip.Frame.Parent then
		return self._tooltip
	end
	local gui = self:_EnsureGui()
	local frame = Creator.New("Frame", {
		Name = "NyxTooltip",
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 80,
		Parent = gui,
	})
	Theme.Bind(frame, "BackgroundColor3", "WindowBg")
	Creator.Corner(frame, 7)
	Creator.SpecularStroke(frame, 1, 0.5, 0.88, "Border")
	Creator.Padding(frame, 0, 9, 0, 9)

	local textLbl = Creator.Label({
		Text = "",
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 81,
		Parent = frame,
	})

	local owner = nil
	local controller = { _epoch = 0, Frame = frame }
	function controller:Show(text, trigger)
		owner = trigger
		textLbl.Text = text
		local loc = UserInputService:GetMouseLocation()
		local guiOrigin = gui.AbsolutePosition
		local vp = Env.GetViewportSize()
		local relX = loc.X - guiOrigin.X
		local relY = loc.Y - guiOrigin.Y
		local posX = math.clamp(relX + 12, 8, math.max(8, vp.X - 180))
		local posY = math.clamp(relY - 30, 8, math.max(8, vp.Y - 34))
		frame.Position = UDim2.fromOffset(posX, posY)
		frame.Visible = true
	end
	function controller:Hide(trigger)
		if trigger == nil or owner == trigger then
			frame.Visible = false
			owner = nil
		end
	end

	self.Janitor:Add(frame)
	self._tooltip = controller
	self._tooltipFrame = frame
	return controller
end

function Nyx:_HideTooltip()
	if self._tooltip then
		self._tooltip._epoch = (self._tooltip._epoch or 0) + 1
		self._tooltip:Hide(nil)
	elseif self._tooltipFrame then
		self._tooltipFrame.Visible = false
	end
end

function Nyx:_AttachTooltip(trigger, text, janitor)
	if type(text) == "string" and #text > 0 then
		Creator.AttachTooltip(trigger, text, self:_EnsureTooltip(), janitor)
	end
end

function Nyx:_PlayIntro(title, iconName, onDone)
	local gui = self:_EnsureGui()
	local overlay = Creator.New("Frame", {
		Name = "NyxIntro",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 250,
		Parent = gui,
	})
	local pillWrapper = Creator.New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(140, 48),
		BackgroundTransparency = 1,
		ZIndex = 251,
		Parent = overlay,
	})
	local pill = Creator.New("Frame", {
		Size = UDim2.fromOffset(0, 48),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 252,
		Parent = pillWrapper,
	})
	Theme.Bind(pill, "BackgroundColor3", "WindowBg")
	Creator.Corner(pill, 24)
	Creator.SpecularStroke(pill, 1, 0.45, 0.85, "Border")
	Creator.SyncSize(pillWrapper, pill)
	Creator.Padding(pill, 0, 20, 0, 16)
	Creator.List(pill, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	local scale = Creator.New("UIScale", { Scale = 0.85, Parent = pillWrapper })
	Creator.Icon(iconName or "sparkles", {
		Size = 20,
		ColorToken = "Accent",
		LayoutOrder = 1,
		ZIndex = 252,
		Parent = pill,
	})
	Creator.Label({
		Text = title or "Nyx UI",
		TextSize = 16,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 48),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 252,
		Parent = pill,
	})

	Creator.Tween(overlay, Creator.Tweens.Fast, { BackgroundTransparency = 0.5 })
	Creator.Tween(scale, Creator.Tweens.Spring, { Scale = 1 })

	task.delay(0.55, function()
		if overlay.Parent then
			Creator.Tween(overlay, Creator.Tweens.Fast, { BackgroundTransparency = 1 })
			local out = Creator.Tween(scale, Creator.Tweens.Fast, { Scale = 0.9 })
			out.Completed:Once(function()
				if overlay.Parent then
					overlay:Destroy()
				end
				onDone()
			end)
		else
			onDone()
		end
	end)
end

function Nyx:_OpenSearchPalette(window)
	SearchPalette(self, window)
end

function Nyx:_BuildSettingsTab(window, cfg)
	return ConfigTabBuilder(self, window, cfg)
end

function Nyx:ShowKeySystem(keyCfg, onUnlocked, onClosed)
	if self._activeKeySystem and self._activeKeySystem.Destroy then
		self._activeKeySystem.Destroy()
		self._activeKeySystem = nil
	end
	local cfg = type(keyCfg) == "table" and table.clone(keyCfg) or {}
	local handle
	handle = KeySystemOverlay(self, cfg, function()
		if self._activeKeySystem == handle then
			self._activeKeySystem = nil
		end
		if type(onUnlocked) == "function" then
			onUnlocked()
		end
	end, function()
		if self._activeKeySystem == handle then
			self._activeKeySystem = nil
		end
		if type(onClosed) == "function" then
			onClosed()
		end
	end)
	self._activeKeySystem = handle
	return handle
end

function Nyx:CreateWindow(config)
	config = config or {}
	local win = Window.new(self, config)
	table.insert(self._windows, win)

	if type(config.KeySystem) == "table" and config.KeySystem.Enabled then
		win.Root.Visible = false
		local ksCfg = table.clone(config.KeySystem)
		if ksCfg.Icon == nil then
			ksCfg.Icon = win.Icon
		end
		self:ShowKeySystem(ksCfg, function()
			if win.Destroyed then
				return
			end
			if config.Intro == true then
				self:_PlayIntro(win.Title, win.Icon, function()
					if not win.Destroyed then
						win:_ShowWithEntrance()
					end
				end)
			else
				win:_ShowWithEntrance()
			end
		end, function()
			if not win.Destroyed then
				win:Destroy(true)
			end
		end)
	end

	return win
end
Nyx.MakeWindow = Nyx.CreateWindow

function Nyx:Notify(config)
	return self._notifier:Push(config)
end
Nyx.MakeNotification = Nyx.Notify

function Nyx:Dialog(config)
	return DialogOverlay(self, config)
end

function Nyx:_NotifyKeybindChanged()
	self.KeybindsChanged:Fire()
end

function Nyx:_RegisterKeybind(entry)
	table.insert(self._keybinds, entry)
	self:_NotifyKeybindChanged()
	return function()
		local idx = table.find(self._keybinds, entry)
		if idx then
			table.remove(self._keybinds, idx)
			self:_NotifyKeybindChanged()
		end
	end
end

function Nyx:CreateKeybindHUD(config)
	if self._keybindHUD then
		self._keybindHUD:Destroy()
		self._keybindHUD = nil
	end
	local hud = KeybindHUD(self, config)
	self._keybindHUD = hud
	return hud
end

function Nyx:GetKeybindHUD()
	if not self._keybindHUD then
		self._keybindHUD = KeybindHUD(self, { Visible = false })
	end
	return self._keybindHUD
end

function Nyx:CreateWatermark(config)
	return WatermarkOverlay(self, config)
end

function Nyx:Init()
	return Config.LoadAutoLoad(self.Flags)
end

function Nyx:Destroy()
	if self._activeKeySystem and self._activeKeySystem.Destroy then
		self._activeKeySystem.Destroy()
		self._activeKeySystem = nil
	end
	Spring.DestroyAll()
	self.Janitor:Destroy()
	table.clear(self._windows)
	table.clear(self._keybinds)
	table.clear(self.Flags)
	self._gui = nil
	self._tooltip = nil
	self._keybindHUD = nil
end

return Nyx
end

return __nyx_require("init")
