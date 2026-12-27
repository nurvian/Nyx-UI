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
