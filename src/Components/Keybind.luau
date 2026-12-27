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
