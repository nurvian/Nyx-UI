local Signal = __require("Core/Signal")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local BaseElement = {}

function BaseElement.Create(section, config, options)
	config = config or {}
	options = options or {}

	local title = config.Title or config.Name or ""
	local desc = config.Desc or config.Description or ""
	local flag = config.Flag
	local save = flag ~= nil and (config.Save ~= false)
	local interactive = options.Interactive ~= false

	local changedSignal = Signal.new()
	section.Janitor:Add(changedSignal)

	local row = Creator.New("Frame", {
		Name = "Element_" .. (title ~= "" and title or options.Kind or "Item"),
		Size = UDim2.new(1, 0, 0, options.FixedHeight or 0),
		AutomaticSize = options.FixedHeight and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = options.TransparentBg and 1 or Theme.GetSurfaceAlpha("Element"),
		BorderSizePixel = 0,
		ClipsDescendants = options.ClipsDescendants == true,
		LayoutOrder = section.ElementCount + 1,
		ZIndex = 5,
		Parent = section.Body,
	})
	Creator.Corner(row, 7)

	local stroke
	if not options.TransparentBg then
		Theme.Bind(row, "BackgroundColor3", "ElementBg")
		stroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.88,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = row,
		})
		Theme.Bind(stroke, "Color", "Border")

		section.Janitor:Add(Theme.AcrylicChanged:Connect(function()
			Creator.Tween(row, Creator.Tweens.Smooth, {
				BackgroundTransparency = Theme.GetSurfaceAlpha("Element"),
			})
		end))
	end

	local pTop = options.PadTop or 9
	local pRight = options.PadRight or 11
	local pBot = options.PadBottom or 9
	local pLeft = options.PadLeft or 11

	local contentPad = Creator.Padding(row, pTop, pRight, pBot, pLeft)

	-- Optional Hover Elevation
	if interactive and not options.TransparentBg then
		section.Janitor:Add(row.MouseEnter:Connect(function()
			Creator.Tween(row, Creator.Tweens.Fast, {
				BackgroundColor3 = Theme.Get("ElementHover"),
			})
			if stroke then
				Creator.Tween(stroke, Creator.Tweens.Fast, { Transparency = 0.72 })
			end
		end))
		section.Janitor:Add(row.MouseLeave:Connect(function()
			Creator.Tween(row, Creator.Tweens.Fast, {
				BackgroundColor3 = Theme.Get("ElementBg"),
			})
			if stroke then
				Creator.Tween(stroke, Creator.Tweens.Fast, { Transparency = 0.88 })
			end
		end))
	end

	-- Lock Veil Overlay (hidden until :Lock() is called)
	local lockVeil = Creator.New("TextButton", {
		Name = "LockOverlay",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(-pLeft, -pTop),
		Size = UDim2.new(1, pLeft + pRight, 1, pTop + pBot),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 30,
		Parent = row,
	})
	Theme.Bind(lockVeil, "BackgroundColor3", "WindowBg")
	Creator.Corner(lockVeil, 7)
	local lockInner = Creator.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 31,
		Parent = lockVeil,
	})
	Creator.List(lockInner, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	Creator.Icon("lock", {
		Size = 13,
		ColorToken = "TextMuted",
		ZIndex = 31,
		Parent = lockInner,
	})
	local lockText = Creator.Label({
		Text = "Locked",
		TextSize = 11,
		Weight = "SemiBold",
		ColorToken = "TextMuted",
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 31,
		Parent = lockInner,
	})

	if config.Tooltip then
		section.Nyx:_AttachTooltip(row, config.Tooltip, section.Janitor)
	end

	-- Standard Text Block Builder
	local function buildTextBlock(parent, rightReserve, iconName)
		local wrap = Creator.New("Frame", {
			Name = "TextBlock",
			Size = UDim2.new(1, -(rightReserve or 0), 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = parent,
		})
		Creator.List(wrap, 2, Enum.FillDirection.Vertical)

		local titleRow = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 6,
			Parent = wrap,
		})
		Creator.List(titleRow, 7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

		if iconName and iconName ~= "" then
			Creator.Icon(iconName, {
				Size = 15,
				ColorToken = options.IconToken or "Accent",
				LayoutOrder = 1,
				ZIndex = 6,
				Parent = titleRow,
			})
		end

		local titleLbl = Creator.Label({
			Name = "Title",
			Text = title,
			TextSize = 13,
			Weight = "SemiBold",
			ColorToken = "Text",
			Size = UDim2.new(1, (iconName and iconName ~= "") and -22 or 0, 0, 17),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 6,
			Parent = titleRow,
		})

		local descLbl = Creator.Label({
			Name = "Desc",
			Text = desc,
			TextSize = 11,
			Weight = "Regular",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			Visible = desc ~= "",
			LayoutOrder = 2,
			ZIndex = 6,
			Parent = wrap,
		})

		return wrap, titleLbl, descLbl
	end

	local handle = {
		Row = row,
		Padding = contentPad,
		Stroke = stroke,
		Changed = changedSignal,
		Save = save,
		Flag = flag,
		Type = options.Kind or "Element",
		_titleLabel = nil,
		_descLabel = nil,
	}

	function handle:BuildTextBlock(parent, rightReserve, iconName)
		local wrap, tLbl, dLbl = buildTextBlock(parent, rightReserve, iconName)
		self._titleLabel = tLbl
		self._descLabel = dLbl
		return wrap, tLbl, dLbl
	end

	function handle:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	function handle:SetTitle(newTitle)
		if self._titleLabel then
			self._titleLabel.Text = tostring(newTitle or "")
		end
	end

	function handle:SetDesc(newDesc)
		if self._descLabel then
			local str = tostring(newDesc or "")
			self._descLabel.Text = str
			self._descLabel.Visible = #str > 0
		end
	end

	function handle:SetVisible(visible)
		row.Visible = visible == true
	end

	function handle:Lock(reason)
		lockText.Text = (type(reason) == "string" and #reason > 0) and reason or "Locked"
		lockVeil.Visible = true
	end

	function handle:Unlock()
		lockVeil.Visible = false
	end

	function handle:Highlight()
		if not stroke then
			return
		end
		Creator.Tween(stroke, Creator.Tweens.Fast, {
			Color = Theme.Get("Accent"),
			Transparency = 0.05,
			Thickness = 1.5,
		})
		task.delay(0.85, function()
			if stroke and stroke.Parent then
				Creator.Tween(stroke, Creator.Tweens.Smooth, {
					Color = Theme.Get("Border"),
					Transparency = 0.88,
					Thickness = 1,
				})
			end
		end)
	end

	function handle:Register(getVal, setVal)
		self.Get = function(arg1, ...)
			if arg1 == self then
				return getVal(...)
			end
			return getVal(arg1, ...)
		end
		self.Set = function(arg1, ...)
			if arg1 == self then
				return setVal(...)
			end
			return setVal(arg1, ...)
		end
		if flag and type(flag) == "string" and #flag > 0 then
			section.Nyx.Flags[flag] = self
		end
	end

	section:_OnElementAdded(title, desc, function()
		handle:Highlight()
	end)

	return handle
end

return BaseElement
