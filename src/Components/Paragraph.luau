local Icons = __require("Core/Icons")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local desc = config.Desc or config.Content or ""
	local imgInput = config.Image or config.Icon
	local imgSize = config.ImageSize or 40
	local buttons = config.Buttons or {}

	local el = BaseElement.Create(section, {
		Title = config.Title or "Info",
		Desc = desc,
		Tooltip = config.Tooltip,
	}, {
		Kind = "Paragraph",
		Interactive = false,
	})
	local row = el.Row

	local container = Creator.New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(container, 9, Enum.FillDirection.Vertical)

	local topRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = container,
	})
	Creator.List(topRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)

	local thumbImg
	if imgInput and imgInput ~= "" then
		local isAssetUrl = type(imgInput) == "string"
			and (imgInput:match("^rbxthumb://") or imgInput:match("^rbxassetid://") or imgInput:match("^https?://"))

		local mediaHolder = Creator.New("Frame", {
			Size = UDim2.fromOffset(imgSize, imgSize),
			BackgroundTransparency = isAssetUrl and 0.1 or 0.2,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = 1,
			ZIndex = 7,
			Parent = topRow,
		})
		Theme.Bind(mediaHolder, "BackgroundColor3", isAssetUrl and "InputBg" or "AccentSoft")
		Creator.Corner(mediaHolder, 8)
		local mediaStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.78,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = mediaHolder,
		})
		Theme.Bind(mediaStroke, "Color", isAssetUrl and "Border" or "Accent")

		thumbImg = Creator.New("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = isAssetUrl and UDim2.fromScale(1, 1) or UDim2.fromOffset(math.floor(imgSize * 0.52), math.floor(imgSize * 0.52)),
			BackgroundTransparency = 1,
			ScaleType = isAssetUrl and Enum.ScaleType.Crop or Enum.ScaleType.Fit,
			ZIndex = 8,
			Parent = mediaHolder,
		})
		if isAssetUrl then
			Creator.Corner(thumbImg, 8)
		else
			Theme.Bind(thumbImg, "ImageColor3", "Accent")
		end
		Icons.Apply(thumbImg, imgInput)
	end

	local textWrap = Creator.New("Frame", {
		Size = UDim2.new(1, (imgInput and imgInput ~= "") and -(imgSize + 10) or 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = topRow,
	})
	Creator.List(textWrap, 3, Enum.FillDirection.Vertical)

	local titleLbl = Creator.Label({
		Text = config.Title or "Info",
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = textWrap,
	})

	local descLbl = Creator.Label({
		Text = desc,
		TextSize = 12,
		Weight = "Regular",
		ColorToken = "TextMuted",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		Visible = desc ~= "",
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = textWrap,
	})

	el._titleLabel = titleLbl
	el._descLabel = descLbl

	if #buttons > 0 then
		local btnBar = Creator.New("Frame", {
			Name = "Buttons",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ZIndex = 7,
			Parent = container,
		})
		local wrapLayout = Creator.New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = btnBar,
		})
		local _ = wrapLayout

		for idx, btnData in ipairs(buttons) do
			local variant = btnData.Variant or "Default"
			local actBtn = Creator.New("TextButton", {
				Name = "InlineBtn_" .. tostring(btnData.Title or idx),
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.fromOffset(0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 0.16,
				BorderSizePixel = 0,
				LayoutOrder = idx,
				ZIndex = 8,
				Parent = btnBar,
			})
			Creator.Corner(actBtn, 7)
			Creator.Padding(actBtn, 0, 11, 0, 11)
			Creator.List(actBtn, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

			if variant == "Accent" then
				Theme.Bind(actBtn, "BackgroundColor3", "AccentSoft")
				local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = actBtn })
				Theme.Bind(st, "Color", "Accent")
			elseif variant == "Danger" then
				Theme.Bind(actBtn, "BackgroundColor3", "DangerSoft")
				local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = actBtn })
				Theme.Bind(st, "Color", "Danger")
			else
				Theme.Bind(actBtn, "BackgroundColor3", "InputBg")
				local st = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.7, Parent = actBtn })
				Theme.Bind(st, "Color", "Border")
			end

			local textToken = (variant == "Accent" or variant == "Danger") and "Text" or "Text"
			if variant == "Danger" then
				textToken = "Danger"
			end
			if btnData.Icon and btnData.Icon ~= "" then
				Creator.Icon(btnData.Icon, {
					Size = 12,
					ColorToken = textToken,
					LayoutOrder = 1,
					ZIndex = 9,
					Parent = actBtn,
				})
			end
			Creator.Label({
				Text = btnData.Title or "Button",
				TextSize = 11,
				Weight = "SemiBold",
				ColorToken = textToken,
				Size = UDim2.fromOffset(0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				LayoutOrder = 2,
				ZIndex = 9,
				Parent = actBtn,
			})

			section.Janitor:Add(actBtn.MouseEnter:Connect(function()
				Creator.Tween(actBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.04 })
			end))
			section.Janitor:Add(actBtn.MouseLeave:Connect(function()
				Creator.Tween(actBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.16 })
			end))
			section.Janitor:Add(actBtn.MouseButton1Click:Connect(function()
				if btnData.Callback then
					task.spawn(btnData.Callback)
				end
			end))
		end
	end

	function el:SetImage(newImg)
		if thumbImg then
			Icons.Apply(thumbImg, newImg)
		end
	end

	el:Register(function()
		return nil
	end, function() end)

	return el
end
