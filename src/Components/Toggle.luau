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
