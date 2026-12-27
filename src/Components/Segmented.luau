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
