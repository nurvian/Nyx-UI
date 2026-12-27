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
