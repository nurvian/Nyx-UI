local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")
local BaseElement = __require("Components/BaseElement")

return function(section, config)
	if type(config) == "string" then
		config = { Title = config }
	end
	config = config or {}

	local el = BaseElement.Create(section, {
		Title = config.Title or config.Text or "Label",
		Tooltip = config.Tooltip,
	}, {
		Kind = "Label",
		Interactive = false,
		PadTop = 7,
		PadBottom = 7,
	})
	local row = el.Row

	local layout = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	Creator.List(layout, 7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local icon
	if config.Icon and config.Icon ~= "" then
		icon = Creator.Icon(config.Icon, {
			Size = 14,
			ColorToken = config.ColorToken or "TextMuted",
			LayoutOrder = 1,
			ZIndex = 6,
			Parent = layout,
		})
	end

	local label = Creator.Label({
		Text = config.Title or config.Text or "Label",
		TextSize = 12,
		Weight = "Medium",
		ColorToken = config.ColorToken or "TextMuted",
		Size = UDim2.new(1, icon and -21 or 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = layout,
	})
	el._titleLabel = label

	local function set(newText, colorToken)
		label.Text = tostring(newText or "")
		if colorToken and Theme.Get(colorToken) then
			Theme.Unbind(label)
			Theme.Bind(label, "TextColor3", colorToken)
			if icon then
				Theme.Unbind(icon)
				Theme.Bind(icon, "ImageColor3", colorToken)
			end
		end
	end

	local function get()
		return label.Text
	end

	el:Register(get, set)
	return el
end
