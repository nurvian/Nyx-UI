local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local Section = {}
Section.__index = Section

-- Component registry populated at module init via Section._RegisterComponent
Section._Components = {}

function Section._RegisterComponent(name, ctor)
	Section._Components[name] = ctor
end

function Section.new(tab, config)
	config = config or {}

	local self = setmetatable({
		Tab = tab,
		Window = tab.Window,
		Nyx = tab.Window.Nyx,
		Janitor = Janitor.new(),
		Title = config.Title or config.Name or "Section",
		Icon = config.Icon or "",
		Side = config.Side or "Auto",
		Collapsed = config.Collapsed == true or config.Folded == true,
		ElementCount = 0,
	}, Section)

	tab.Janitor:Add(self.Janitor)

	local root = Creator.New("Frame", {
		Name = "Section_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Card"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 4,
	})
	Theme.Bind(root, "BackgroundColor3", "CardBg")
	Creator.Corner(root, 11)
	Creator.SpecularStroke(root, 1, 0.62, 0.90, "Border")
	self.Root = root
	self.Janitor:Add(root)

	Creator.List(root, 0, Enum.FillDirection.Vertical)

	-- Header Button
	local header = Creator.New("TextButton", {
		Name = "Header",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = root,
	})

	local headerLeft = Creator.New("Frame", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -72, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = header,
	})
	Creator.List(headerLeft, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	if self.Icon ~= "" then
		Creator.Icon(self.Icon, {
			Size = 15,
			ColorToken = "Accent",
			LayoutOrder = 1,
			ZIndex = 5,
			Parent = headerLeft,
		})
	end

	local titleLabel = Creator.Label({
		Name = "SectionTitle",
		Text = self.Title,
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.new(1, self.Icon ~= "" and -24 or 0, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = headerLeft,
	})
	self._titleLabel = titleLabel

	local headerRight = Creator.New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(48, 22),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = header,
	})
	Creator.List(headerRight, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local countPill = Creator.New("Frame", {
		Name = "CountPill",
		Size = UDim2.fromOffset(22, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = headerRight,
	})
	Theme.Bind(countPill, "BackgroundColor3", "ElementBg")
	Creator.Corner(countPill, 6)
	Creator.Padding(countPill, 0, 5, 0, 5)
	local countLabel = Creator.Label({
		Text = "0",
		TextSize = 10,
		Weight = "SemiBold",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 5,
		Parent = countPill,
	})
	self._countPill = countPill
	self._countLabel = countLabel

	local chevron = Creator.Icon("chevron-down", {
		Size = 14,
		ColorToken = "TextMuted",
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = headerRight,
	})
	chevron.Rotation = self.Collapsed and -90 or 0
	self._chevron = chevron

	-- Divider under Header
	local divider = Creator.New("Frame", {
		Name = "HeaderDivider",
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.68,
		BorderSizePixel = 0,
		Visible = not self.Collapsed,
		LayoutOrder = 2,
		ZIndex = 4,
		Parent = root,
	})
	Theme.Bind(divider, "BackgroundColor3", "Divider")
	self._divider = divider

	-- Body Container
	local body = Creator.New("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not self.Collapsed,
		LayoutOrder = 3,
		ZIndex = 4,
		Parent = root,
	})
	Creator.Padding(body, 8, 8, 9, 8)
	Creator.List(body, 6, Enum.FillDirection.Vertical)
	self.Body = body

	self.Janitor:Add(header.MouseButton1Click:Connect(function()
		self:SetCollapsed(not self.Collapsed)
	end))

	self.Janitor:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(root, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Card") })
	end))

	return self
end

function Section:SetCollapsed(collapsed, instant)
	local nextState = collapsed == true
	if self.Collapsed == nextState then
		return
	end
	self.Collapsed = nextState

	if not nextState and self.Tab.Accordion then
		for _, other in ipairs(self.Tab.Sections) do
			if other ~= self and not other.Collapsed then
				other:SetCollapsed(true, false)
			end
		end
	end

	self.Body.Visible = not nextState
	self._divider.Visible = not nextState

	if instant then
		Creator.SpringSnap(self._chevron, {
			Rotation = nextState and -90 or 0,
		})
	else
		Creator.Spring(self._chevron, "Snappy", {
			Rotation = nextState and -90 or 0,
		})
	end
end

function Section:_OnElementAdded(title, desc, highlightFn)
	self.ElementCount += 1
	self._countLabel.Text = tostring(self.ElementCount)
	self._countPill.Visible = true

	if title and title ~= "" then
		self.Window:_RegisterSearchItem({
			Title = title,
			Desc = desc or "",
			Tab = self.Tab,
			Section = self,
			FocusFn = function()
				self.Window:SelectTab(self.Tab)
				self.Tab:SelectSectionFilter(self)
				self:SetCollapsed(false, true)
				if highlightFn then
					highlightFn()
				end
			end,
		})
	end
end

local function makeComponentCaller(componentName)
	return function(self, config, ...)
		local ctor = Section._Components[componentName]
		assert(ctor, "[NyxUI.Section] Component not registered: " .. tostring(componentName))
		return ctor(self, config, ...)
	end
end

Section.AddToggle = makeComponentCaller("Toggle")
Section.AddButton = makeComponentCaller("Button")
Section.AddSlider = makeComponentCaller("Slider")
Section.AddDropdown = makeComponentCaller("Dropdown")
Section.AddInput = makeComponentCaller("Input")
Section.AddTextbox = Section.AddInput
Section.AddKeybind = makeComponentCaller("Keybind")
Section.AddBind = Section.AddKeybind
Section.AddColorpicker = makeComponentCaller("Colorpicker")
Section.AddSegmented = makeComponentCaller("Segmented")
Section.AddSegment = Section.AddSegmented
Section.AddParagraph = makeComponentCaller("Paragraph")
Section.AddLabel = makeComponentCaller("Label")
Section.AddDivider = makeComponentCaller("Divider")

return Section
