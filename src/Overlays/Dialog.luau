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
