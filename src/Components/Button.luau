local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	config = config or {}
	local variant = config.Variant or "Default"
	local callback = config.Callback or function() end

	local el = BaseElement.Create(section, config, {
		Kind = "Button",
		Interactive = (variant == "Default"),
	})
	local row = el.Row

	local scale = Creator.New("UIScale", {
		Scale = 1,
		Parent = row,
	})

	if variant == "Accent" then
		Theme.Unbind(row)
		Theme.Bind(row, "BackgroundColor3", "AccentSoft")
		if el.Stroke then
			Theme.Unbind(el.Stroke)
			Theme.Bind(el.Stroke, "Color", "Accent")
			el.Stroke.Transparency = 0.45
		end
	elseif variant == "Danger" then
		Theme.Bind(row, "BackgroundColor3", "DangerSoft")
		if el.Stroke then
			Theme.Bind(el.Stroke, "Color", "Danger")
			el.Stroke.Transparency = 0.45
		end
	end

	local layout = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})

	local hasSub = type(config.SubButton) == "table"
	local reserve = hasSub and 74 or 28
	el:BuildTextBlock(layout, reserve, config.Icon)

	if hasSub then
		local subCfg = config.SubButton
		local subBtn = Creator.New("TextButton", {
			Name = "SubAction",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 12,
			Parent = layout,
		})
		Theme.Bind(subBtn, "BackgroundColor3", "AccentSoft")
		Creator.Corner(subBtn, 6)
		Creator.Padding(subBtn, 0, 9, 0, 9)
		local subStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.48,
			Parent = subBtn,
		})
		Theme.Bind(subStroke, "Color", "Accent")

		Creator.Label({
			Text = subCfg.Title or "Action",
			TextSize = 11,
			Weight = "SemiBold",
			ColorToken = "Accent",
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 13,
			Parent = subBtn,
		})

		section.Janitor:Add(subBtn.MouseButton1Click:Connect(function()
			if subCfg.Callback then
				task.spawn(subCfg.Callback)
			end
		end))
	else
		Creator.Icon(config.RightIcon or "chevron-right", {
			Size = 15,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			ColorToken = variant == "Danger" and "Danger" or (variant == "Accent" and "Accent" or "TextMuted"),
			ZIndex = 7,
			Parent = layout,
		})
	end

	local hitbox = Creator.New("TextButton", {
		Name = "Hitbox",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, hasSub and -70 or 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = layout,
	})

	section.Janitor:Add(hitbox.MouseButton1Down:Connect(function()
		Creator.Spring(scale, "Snappy", { Scale = 0.985 })
	end))
	section.Janitor:Add(hitbox.MouseButton1Up:Connect(function()
		Creator.Spring(scale, "DockPop", { Scale = 1 })
	end))
	section.Janitor:Add(hitbox.MouseLeave:Connect(function()
		Creator.Spring(scale, "Snappy", { Scale = 1 })
		if variant ~= "Default" then
			Creator.Tween(row, Creator.Tweens.Fast, { BackgroundTransparency = Theme.GetSurfaceAlpha("Element") })
		end
	end))
	if variant ~= "Default" then
		section.Janitor:Add(hitbox.MouseEnter:Connect(function()
			Creator.Tween(row, Creator.Tweens.Fast, { BackgroundTransparency = 0.04 })
		end))
	end
	section.Janitor:Add(hitbox.MouseButton1Click:Connect(function()
		task.spawn(callback)
	end))

	el:Register(function()
		return nil
	end, function() end)

	return el
end
