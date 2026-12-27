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
