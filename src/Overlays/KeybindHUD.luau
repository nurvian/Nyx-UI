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
