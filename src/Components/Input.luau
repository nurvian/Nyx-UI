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
