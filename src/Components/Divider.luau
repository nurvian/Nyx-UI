local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

return function(section, title)
	local labelStr = type(title) == "table" and (title.Title or title.Text or "") or tostring(title or "")
	section.ElementCount += 1
	section._countLabel.Text = tostring(section.ElementCount)
	section._countPill.Visible = true

	local wrap = Creator.New("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, labelStr ~= "" and 18 or 8),
		BackgroundTransparency = 1,
		LayoutOrder = section.ElementCount,
		ZIndex = 5,
		Parent = section.Body,
	})

	if labelStr == "" then
		local line = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Parent = wrap,
		})
		Theme.Bind(line, "BackgroundColor3", "Divider")
	else
		Creator.List(wrap, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		Creator.Label({
			Text = labelStr:upper(),
			TextSize = 10,
			Weight = "Bold",
			ColorToken = "TextDim",
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 1,
			Parent = wrap,
		})
		local flexLine = Creator.New("Frame", {
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Parent = wrap,
		})
		Theme.Bind(flexLine, "BackgroundColor3", "Divider")
		Creator.New("UIFlexItem", {
			FlexMode = Enum.UIFlexMode.Fill,
			Parent = flexLine,
		})
	end

	return wrap
end
