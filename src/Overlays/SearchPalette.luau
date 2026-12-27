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
