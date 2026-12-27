local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")
local Section = __require("Layout/Section")

local Tab = {}
Tab.__index = Tab

local TWO_COL_THRESHOLD = 460

function Tab.new(window, config)
	config = config or {}

	local self = setmetatable({
		Window = window,
		Janitor = Janitor.new(),
		Title = config.Title or config.Name or "Tab",
		Icon = config.Icon or "layers",
		Accordion = config.Accordion == true,
		Sections = {},
		ActiveFilter = "All",
		_pills = {},
		_pillButtons = {},
		_pillHighlightQueued = false,
		_directSection = nil,
		_compactSidebar = false,
		_active = false,
	}, Tab)

	window.Janitor:Add(self.Janitor)

	-- Sidebar Navigation Button
	local navBtn = Creator.New("TextButton", {
		Name = "Tab_" .. self.Title,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = #window.Tabs + 1,
		ZIndex = 5,
		Parent = window._tabList,
	})
	Theme.Bind(navBtn, "BackgroundColor3", "ElementBg")
	Creator.Corner(navBtn, 8)
	self._navButton = navBtn

	local navIcon = Creator.Icon(self.Icon, {
		Size = 16,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 11, 0.5, 0),
		ColorToken = "TextMuted",
		ZIndex = 6,
		Parent = navBtn,
	})
	self._navIcon = navIcon

	local navLabel = Creator.Label({
		Name = "Title",
		Text = self.Title,
		TextSize = 13,
		Weight = "Medium",
		ColorToken = "TextMuted",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -40, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
		Parent = navBtn,
	})
	self._navLabel = navLabel

	self.Janitor:Add(navBtn.MouseEnter:Connect(function()
		if not self._active then
			Creator.Tween(navBtn, Creator.Tweens.Fast, { BackgroundTransparency = 0.55 })
			Creator.Tween(navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Text") })
			Creator.Tween(navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
		end
	end))
	self.Janitor:Add(navBtn.MouseLeave:Connect(function()
		if not self._active then
			Creator.Tween(navBtn, Creator.Tweens.Fast, { BackgroundTransparency = 1 })
			Creator.Tween(navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
			Creator.Tween(navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
		end
	end))
	self.Janitor:Add(navBtn.MouseButton1Click:Connect(function()
		window:SelectTab(self)
	end))

	-- Tab Content Page (CanvasGroup for silky tab crossfade)
	local page = Creator.New("CanvasGroup", {
		Name = "Page_" .. self.Title,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = window.ContentHost,
	})
	self.Page = page
	self.Janitor:Add(page)

	-- Auto Section Pill Bar (shown automatically when >= 2 sections exist)
	local pillBar = Creator.New("Frame", {
		Name = "SectionPillBar",
		Size = UDim2.new(1, -7, 0, 36),
		Position = UDim2.fromOffset(1, 1),
		BackgroundTransparency = Theme.GetSurfaceAlpha("PillBar"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Visible = false,
		ZIndex = 5,
		Parent = page,
	})
	Theme.Bind(pillBar, "BackgroundColor3", "CardBg")
	Creator.Corner(pillBar, 9)
	Creator.SpecularStroke(pillBar, 1, 0.65, 0.92, "Border")
	self._pillBar = pillBar

	local pillScroll = Creator.New("ScrollingFrame", {
		Name = "PillScroll",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = pillBar,
	})
	Creator.Corner(pillScroll, 9)

	local pillHighlight = Creator.New("Frame", {
		Name = "PillHighlight",
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(46, 28),
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = pillScroll,
	})
	Theme.Bind(pillHighlight, "BackgroundColor3", "AccentSoft")
	Creator.Corner(pillHighlight, 7)
	local hlStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = pillHighlight,
	})
	Theme.Bind(hlStroke, "Color", "Accent")
	self._pillHighlight = pillHighlight

	local pillList = Creator.New("Frame", {
		Name = "PillList",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = pillScroll,
	})
	Creator.Padding(pillList, 4, 5, 4, 5)
	Creator.List(pillList, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	self._pillList = pillList

	-- Content Scrolling Area
	local scroll = Creator.New("ScrollingFrame", {
		Name = "SectionScroll",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = page,
	})
	Theme.Bind(scroll, "ScrollBarImageColor3", "Divider")
	self.Scroll = scroll

	local gridFrame = Creator.New("Frame", {
		Name = "GridContainer",
		Size = UDim2.new(1, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = scroll,
	})
	Creator.Padding(gridFrame, 2, 1, 12, 1)
	self._gridFrame = gridFrame

	local leftCol = Creator.New("Frame", {
		Name = "LeftColumn",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gridFrame,
	})
	Creator.List(leftCol, 10, Enum.FillDirection.Vertical)
	self._leftCol = leftCol

	local rightCol = Creator.New("Frame", {
		Name = "RightColumn",
		Position = UDim2.new(0.5, 5, 0, 0),
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gridFrame,
	})
	Creator.List(rightCol, 10, Enum.FillDirection.Vertical)
	self._rightCol = rightCol

	local singleCol = Creator.New("Frame", {
		Name = "SingleColumn",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gridFrame,
	})
	Creator.List(singleCol, 10, Enum.FillDirection.Vertical)
	self._singleCol = singleCol

	-- Create default "All" pill (hidden until >= 2 sections)
	self:_CreatePill("All", "All", "layout-grid", 0)

	self.Janitor:Add(window.OnContentWidthChanged:Connect(function()
		self:_Reflow()
		if self.ActiveFilter ~= nil then
			self:_MovePillHighlight(self._pillButtons[self.ActiveFilter], true)
		end
	end))

	self.Janitor:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(pillBar, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("PillBar") })
	end))

	return self
end

function Tab:_SetSidebarCompact(compact)
	self._compactSidebar = compact == true
	self._navLabel.Visible = not self._compactSidebar
	if self._compactSidebar then
		self._navIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		self._navIcon.Position = UDim2.fromScale(0.5, 0.5)
	else
		self._navIcon.AnchorPoint = Vector2.new(0, 0.5)
		self._navIcon.Position = UDim2.new(0, 11, 0.5, 0)
	end
end

function Tab:_SetActive(active, instant)
	self._active = active == true
	if self._active then
		self.Page.Visible = true
		self._navButton.BackgroundTransparency = 1
		Theme.Bind(self._navIcon, "ImageColor3", "Accent", true)
		Theme.Bind(self._navLabel, "TextColor3", "Text", true)
		if instant then
			self._navIcon.ImageColor3 = Theme.Get("Accent")
			self._navLabel.TextColor3 = Theme.Get("Text")
		else
			Creator.Tween(self._navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Accent") })
			Creator.Tween(self._navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
		end
		Creator.ApplyFont(self._navLabel, "Bold")

		if not instant then
			Creator.SpringSnap(self.Page, { GroupTransparency = 0.72 })
			Creator.Spring(self.Page, "FadeIn", { GroupTransparency = 0 })
			Creator.SpringSnap(self._gridFrame, { Position = UDim2.fromOffset(0, 8) })
			Creator.Spring(self._gridFrame, "Smooth", { Position = UDim2.fromOffset(0, 0) })
		else
			Creator.SpringSnap(self.Page, { GroupTransparency = 0 })
		end
		self:_Reflow()
		self:_MovePillHighlight(self._pillButtons[self.ActiveFilter], true)
	else
		self.Page.Visible = false
		Theme.Bind(self._navIcon, "ImageColor3", "TextMuted", true)
		Theme.Bind(self._navLabel, "TextColor3", "TextMuted", true)
		if instant then
			self._navIcon.ImageColor3 = Theme.Get("TextMuted")
			self._navLabel.TextColor3 = Theme.Get("TextMuted")
		else
			Creator.Tween(self._navIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
			Creator.Tween(self._navLabel, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
		end
		Creator.ApplyFont(self._navLabel, "Medium")
	end
end

function Tab:_CreatePill(key, title, iconName, order)
	local pillBtn = Creator.New("TextButton", {
		Name = "Pill_" .. tostring(title),
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 7,
		Parent = self._pillList,
	})
	Creator.Corner(pillBtn, 7)
	Creator.Padding(pillBtn, 0, 8, 0, 8)
	Creator.List(pillBtn, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	local pIcon
	if iconName and iconName ~= "" then
		pIcon = Creator.Icon(iconName, {
			Size = 12,
			ColorToken = "TextMuted",
			LayoutOrder = 1,
			ZIndex = 7,
			Parent = pillBtn,
		})
	end

	local pText = Creator.Label({
		Text = title,
		TextSize = 12,
		Weight = "SemiBold",
		ColorToken = "TextMuted",
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 7,
		Parent = pillBtn,
	})

	local pillObj = {
		Key = key,
		Button = pillBtn,
		Icon = pIcon,
		Label = pText,
	}
	self._pillButtons[key] = pillObj
	table.insert(self._pills, pillObj)

	self.Janitor:Add(pillBtn.MouseButton1Click:Connect(function()
		self:SelectSectionFilter(key)
	end))

	self.Janitor:Add(pillBtn.MouseEnter:Connect(function()
		if self.ActiveFilter ~= key then
			Creator.Tween(pText, Creator.Tweens.Fast, { TextColor3 = Theme.Get("Text") })
			if pIcon then
				Creator.Tween(pIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Text") })
			end
		end
	end))
	self.Janitor:Add(pillBtn.MouseLeave:Connect(function()
		if self.ActiveFilter ~= key then
			Creator.Tween(pText, Creator.Tweens.Fast, { TextColor3 = Theme.Get("TextMuted") })
			if pIcon then
				Creator.Tween(pIcon, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
			end
		end
	end))

	return pillObj
end

function Tab:_MovePillHighlight(pillObj, instant)
	if not pillObj or not pillObj.Button or not self._pillBar.Visible then
		return
	end
	if self._pillHighlightQueued and not instant then
		return
	end
	self._pillHighlightQueued = true
	task.defer(function()
		self._pillHighlightQueued = false
		if not self.Page.Parent or not self._pillBar.Visible then
			return
		end
		local relX = pillObj.Button.AbsolutePosition.X - self._pillList.AbsolutePosition.X
		local width = pillObj.Button.AbsoluteSize.X
		if width <= 0 then
			return
		end
		if not self._pillHighlight.Visible or instant then
			Creator.SpringSnap(self._pillHighlight, {
				Position = UDim2.fromOffset(relX, 4),
				Size = UDim2.fromOffset(width, 28),
			})
			self._pillHighlight.Visible = true
		else
			Creator.Spring(self._pillHighlight, "Pill", {
				Position = UDim2.fromOffset(relX, 4),
				Size = UDim2.fromOffset(width, 28),
			})
		end
	end)
end

function Tab:SelectSectionFilter(filterKey, instant)
	self.ActiveFilter = filterKey
	for _, pill in ipairs(self._pills) do
		local selected = (pill.Key == filterKey)
		local labelToken = selected and "Text" or "TextMuted"
		Theme.Bind(pill.Label, "TextColor3", labelToken, true)
		if instant then
			pill.Label.TextColor3 = Theme.Get(labelToken)
		else
			Creator.Tween(pill.Label, Creator.Tweens.Fast, {
				TextColor3 = Theme.Get(labelToken),
			})
		end
		if pill.Icon then
			local iconToken = selected and "Accent" or "TextMuted"
			Theme.Bind(pill.Icon, "ImageColor3", iconToken, true)
			if instant then
				pill.Icon.ImageColor3 = Theme.Get(iconToken)
			else
				Creator.Tween(pill.Icon, Creator.Tweens.Fast, {
					ImageColor3 = Theme.Get(iconToken),
				})
			end
		end
		if selected then
			self:_MovePillHighlight(pill, instant)
		end
	end

	if filterKey ~= "All" and type(filterKey) == "table" then
		filterKey:SetCollapsed(false, true)
	end

	self.Scroll.CanvasPosition = Vector2.zero
	self:_Reflow()

	if not instant then
		Creator.SpringSnap(self._gridFrame, { Position = UDim2.fromOffset(0, 6) })
		Creator.Spring(self._gridFrame, "Smooth", { Position = UDim2.fromOffset(0, 0) })
	end
end

function Tab:_Reflow()
	local total = #self.Sections
	local showBar = total >= 2

	self._pillBar.Visible = showBar
	if showBar then
		self.Scroll.Position = UDim2.fromOffset(0, 44)
		self.Scroll.Size = UDim2.new(1, 0, 1, -44)
	else
		self.Scroll.Position = UDim2.fromOffset(0, 0)
		self.Scroll.Size = UDim2.fromScale(1, 1)
	end

	if total == 0 then
		return
	end

	local contentWidth = self.Window.ContentHost.AbsoluteSize.X
	if contentWidth <= 0 then
		contentWidth = 520
	end

	-- Specific Section Focused View (Zero Scroll, Full Width)
	if self.ActiveFilter ~= "All" and type(self.ActiveFilter) == "table" then
		self._leftCol.Visible = false
		self._rightCol.Visible = false
		self._singleCol.Visible = true

		for _, sec in ipairs(self.Sections) do
			if sec == self.ActiveFilter then
				sec.Root.Visible = true
				sec.Root.LayoutOrder = 1
				sec.Root.Parent = self._singleCol
			else
				sec.Root.Visible = false
				if not sec.Root.Parent then
					sec.Root.Parent = self._singleCol
				end
			end
		end
		return
	end

	-- "All" View: Single Column if only 1 section OR narrow/Mobile viewport
	if total == 1 or contentWidth < TWO_COL_THRESHOLD then
		self._leftCol.Visible = false
		self._rightCol.Visible = false
		self._singleCol.Visible = true

		for idx, sec in ipairs(self.Sections) do
			sec.Root.Visible = true
			sec.Root.LayoutOrder = idx
			sec.Root.Parent = self._singleCol
		end
		return
	end

	-- "All" View: Adaptive 2-Column Grid
	self._leftCol.Visible = true
	self._rightCol.Visible = true
	self._singleCol.Visible = false

	local leftCount = 0
	local rightCount = 0
	for idx, sec in ipairs(self.Sections) do
		sec.Root.Visible = true
		sec.Root.LayoutOrder = idx

		local side = sec.Side
		if side == "Left" then
			sec.Root.Parent = self._leftCol
			leftCount += 1
		elseif side == "Right" then
			sec.Root.Parent = self._rightCol
			rightCount += 1
		else
			if leftCount <= rightCount then
				sec.Root.Parent = self._leftCol
				leftCount += 1
			else
				sec.Root.Parent = self._rightCol
				rightCount += 1
			end
		end
	end
end

function Tab:AddSection(config)
	config = config or {}
	local sec = Section.new(self, config)
	table.insert(self.Sections, sec)

	self:_CreatePill(sec, sec.Title, sec.Icon, #self.Sections)
	if self.ActiveFilter == "All" then
		self:SelectSectionFilter("All", true)
	else
		self:_Reflow()
	end

	return sec
end

function Tab:_EnsureDirectSection()
	if not self._directSection then
		self._directSection = self:AddSection({
			Title = self.Title,
			Icon = self.Icon,
			Side = "Left",
		})
	end
	return self._directSection
end

-- Forward direct element calls on Tab cleanly
for _, methodName in ipairs({
	"AddToggle",
	"AddButton",
	"AddSlider",
	"AddDropdown",
	"AddInput",
	"AddTextbox",
	"AddKeybind",
	"AddBind",
	"AddColorpicker",
	"AddSegmented",
	"AddSegment",
	"AddParagraph",
	"AddLabel",
	"AddDivider",
}) do
	Tab[methodName] = function(self, ...)
		local sec = self:_EnsureDirectSection()
		return sec[methodName](sec, ...)
	end
end

return Tab
