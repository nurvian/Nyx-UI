local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Signal = __require("Core/Signal")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")
local Tab = __require("Layout/Tab")

local UserInputService = Env.Services.UserInputService

local Window = {}
Window.__index = Window

local SIDEBAR_EXPANDED = 172
local SIDEBAR_COLLAPSED = 58

local function normalizeMinimizeMode(mode)
	if type(mode) == "string" then
		local lower = mode:lower()
		if lower == "logo" or lower == "icon" then
			return "Logo"
		end
	end
	return "Pill"
end

local function toScalePos(pos)
	local vp = Env.GetViewportSize()
	local vx = math.max(1, vp.X)
	local vy = math.max(1, vp.Y)
	return UDim2.fromScale((pos.X.Scale * vx + pos.X.Offset) / vx, (pos.Y.Scale * vy + pos.Y.Offset) / vy)
end

local function applyBrandLogo(imgLabel, imgCorner, iconInput, tintOpt)
	Icons.Apply(imgLabel, iconInput)
	local isAsset = Icons.IsAsset(iconInput)
	local shouldTint
	if tintOpt ~= nil then
		shouldTint = tintOpt == true
	else
		shouldTint = not isAsset
	end

	if shouldTint then
		Theme.Bind(imgLabel, "ImageColor3", "Accent")
		imgLabel.Size = UDim2.fromOffset(20, 20)
		imgLabel.ScaleType = Enum.ScaleType.Fit
		imgCorner.CornerRadius = UDim.new(0, 0)
	else
		Theme.Unbind(imgLabel)
		imgLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
		imgLabel.Size = UDim2.fromOffset(26, 26)
		imgLabel.ScaleType = Enum.ScaleType.Crop
		imgCorner.CornerRadius = UDim.new(0, 13)
	end
end

local function applyMiniLogo(imgLabel, imgCorner, tileFrame, iconInput, tintOpt, lucidePx, assetPx, assetRadius)
	Icons.Apply(imgLabel, iconInput)
	local isAsset = Icons.IsAsset(iconInput)
	local shouldTint
	if tintOpt ~= nil then
		shouldTint = tintOpt == true
	else
		shouldTint = not isAsset
	end

	if shouldTint then
		Theme.Bind(imgLabel, "ImageColor3", "Accent")
		imgLabel.Size = UDim2.fromOffset(lucidePx, lucidePx)
		imgLabel.ScaleType = Enum.ScaleType.Fit
		imgCorner.CornerRadius = UDim.new(0, 0)
		tileFrame.BackgroundTransparency = 0.25
	else
		Theme.Unbind(imgLabel)
		imgLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
		imgLabel.Size = UDim2.fromOffset(assetPx, assetPx)
		imgLabel.ScaleType = Enum.ScaleType.Crop
		imgCorner.CornerRadius = UDim.new(0, assetRadius)
		tileFrame.BackgroundTransparency = 1
	end
end

function Window.new(Nyx, config)
	config = config or {}

	local self = setmetatable({
		Nyx = Nyx,
		Janitor = Janitor.new(),
		Tabs = {},
		ActiveTab = nil,
		SearchItems = {},
		Title = config.Title or "Nyx UI",
		Subtitle = config.Subtitle or "Modern Glass Interface",
		Version = config.Version or "v1.0",
		Icon = config.Logo or config.Icon or "sparkles",
		IconTint = config.IconTint,
		_customMiniIcon = config.MinimizeIcon or config.MiniIcon,
		_customMiniIconTint = config.MinimizeIconTint,
		MinimizeMode = config.MinimizeMode ~= nil and normalizeMinimizeMode(config.MinimizeMode) or (Env.IsTouchDevice() and "Logo" or "Pill"),
		ToggleKey = config.ToggleKey ~= nil and config.ToggleKey or Enum.KeyCode.RightControl,
		ConfirmClose = config.ConfirmClose ~= false,
		Minimized = false,
		SidebarCollapsed = config.CompactSidebar == true,
		Destroyed = false,
		OnContentWidthChanged = Signal.new(),
		_pillUpdateQueued = false,
		_animId = 0,
	}, Window)

	Nyx.Janitor:Add(self.Janitor)
	self.Janitor:Add(self.OnContentWidthChanged)

	if config.Theme and Theme.Presets[config.Theme] then
		Theme.CurrentName = config.Theme
	end
	if config.Acrylic ~= nil then
		Theme.Acrylic = config.Acrylic == true
	end
	if type(config.Opacity) == "number" then
		Theme.Opacity = math.clamp(config.Opacity, 0, 0.5)
	end
	if config.ConfigFolder then
		Nyx.Config.SetFolder(config.ConfigFolder)
	end

	local vp = Env.GetViewportSize()
	local isCompact = Env.IsCompactViewport()
	local minW = (config.MinSize and config.MinSize.X) or 440
	local minH = (config.MinSize and config.MinSize.Y) or 300
	local maxW = (config.MaxSize and config.MaxSize.X) or 980
	local maxH = (config.MaxSize and config.MaxSize.Y) or 720

	local defaultSize = config.Size or (isCompact and UDim2.fromOffset(math.clamp(vp.X - 36, 340, 560), math.clamp(vp.Y - 48, 280, 380)) or UDim2.fromOffset(760, 490))
	local initW = math.clamp(defaultSize.X.Offset, 320, math.max(320, vp.X - 24))
	local initH = math.clamp(defaultSize.Y.Offset, 260, math.max(260, vp.Y - 24))
	self.LastSize = UDim2.fromOffset(initW, initH)
	self.LastPos = UDim2.fromScale(0.5, 0.5)

	if (isCompact or vp.X < 620) and config.CompactSidebar == nil then
		self.SidebarCollapsed = true
	end

	local rootGui = Nyx:_EnsureGui()

	local windowRoot = Creator.New("Frame", {
		Name = "NyxWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = self.LastSize,
		Position = self.LastPos,
		BackgroundTransparency = 1,
		Visible = true,
		ZIndex = 2,
		Parent = rootGui,
	})
	self.Root = windowRoot
	self.Janitor:Add(windowRoot)

	local windowScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = windowRoot,
	})
	self._windowScale = windowScale

	local windowCanvas = Creator.New("CanvasGroup", {
		Name = "WindowCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = windowRoot,
	})
	self._windowCanvas = windowCanvas

	local shell = Creator.New("Frame", {
		Name = "GlassShell",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 1, -6),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		ZIndex = 2,
		Parent = windowCanvas,
	})
	Theme.Bind(shell, "BackgroundColor3", "WindowBg")
	Creator.Corner(shell, 14)
	Creator.SpecularStroke(shell, 1, 0.52, 0.88, "Border")
	Creator.AmbientGlow(shell, "Accent")
	self.Shell = shell

	if config.BackgroundImage and config.BackgroundImage ~= "" then
		local bgImg = Creator.New("ImageLabel", {
			Name = "BackdropImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = config.BackgroundImageTransparency or 0.82,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1,
			Parent = shell,
		})
		Icons.Apply(bgImg, config.BackgroundImage)
		Creator.Corner(bgImg, 14)
	end

	-- TopBar (52px)
	local topBar = Creator.New("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = shell,
	})

	local topDivider = Creator.New("Frame", {
		Name = "TopDivider",
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = topBar,
	})
	Theme.Bind(topDivider, "BackgroundColor3", "Divider")

	-- Left Brand Cluster (frameless logo, no box/card wrapper)
	local dragArea = Creator.New("Frame", {
		Name = "DragArea",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 2,
		Parent = topBar,
	})
	Creator.MakeDraggable(dragArea, windowRoot, self.Janitor, nil, {
		Smooth = true,
		Clamp = true,
		OnDragEnd = function(pos)
			self.LastPos = pos
		end,
	})

	local brandCluster = Creator.New("Frame", {
		Name = "BrandCluster",
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -288, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = topBar,
	})
	Creator.List(brandCluster, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local brandIcon = Creator.Icon(self.Icon, {
		Size = 26,
		ColorToken = "Accent",
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = brandCluster,
	})
	local brandIconCorner = Creator.Corner(brandIcon, 0)
	self._brandIcon = brandIcon
	self._brandIconCorner = brandIconCorner
	applyBrandLogo(brandIcon, brandIconCorner, self.Icon, self.IconTint)

	local titleStack = Creator.New("Frame", {
		Name = "TitleStack",
		Size = UDim2.new(1, -38, 0, 34),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 2,
		Parent = brandCluster,
	})
	Creator.List(titleStack, 1, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local titleRow = Creator.New("Frame", {
		Name = "TitleRow",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Parent = titleStack,
	})
	Creator.List(titleRow, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local titleLabel = Creator.Label({
		Name = "Title",
		Text = self.Title,
		TextSize = 14,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
		Parent = titleRow,
	})
	self._titleLabel = titleLabel

	local versionLabel = Creator.Label({
		Name = "VersionText",
		Text = self.Version,
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextDim",
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = self.Version ~= "",
		LayoutOrder = 2,
		Parent = titleRow,
	})
	self._versionLabel = versionLabel

	local subLabel = Creator.Label({
		Name = "Subtitle",
		Text = self.Subtitle,
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextMuted",
		Size = UDim2.new(1, 0, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = self.Subtitle ~= "",
		LayoutOrder = 2,
		Parent = titleStack,
	})
	self._subLabel = subLabel

	-- Right TopBar Cluster
	local rightCluster = Creator.New("Frame", {
		Name = "RightCluster",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = topBar,
	})
	Creator.List(rightCluster, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	-- Search Trigger Pill
	local searchBtn = Creator.New("TextButton", {
		Name = "SearchButton",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(146, 28),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = rightCluster,
	})
	Theme.Bind(searchBtn, "BackgroundColor3", "ElementBg")
	Creator.Corner(searchBtn, 8)
	Creator.SpecularStroke(searchBtn, 1, 0.65, 0.9, "Border")
	Creator.Padding(searchBtn, 0, 8, 0, 8)

	local searchInner = Creator.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = searchBtn,
	})
	Creator.Icon("search", {
		Size = 13,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ColorToken = "TextMuted",
		Parent = searchInner,
	})
	local searchPlaceholder = Creator.Label({
		Text = "Search...",
		TextSize = 12,
		Weight = "Medium",
		ColorToken = "TextDim",
		Position = UDim2.fromOffset(19, 0),
		Size = UDim2.new(1, -54, 1, 0),
		Parent = searchInner,
	})
	local searchHint = Creator.New("Frame", {
		Name = "KeyHint",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(38, 18),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Parent = searchInner,
	})
	Theme.Bind(searchHint, "BackgroundColor3", "InputBg")
	Creator.Corner(searchHint, 5)
	Creator.Label({
		Text = "Ctrl+K",
		TextSize = 9,
		Weight = "SemiBold",
		ColorToken = "TextDim",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = searchHint,
	})

	self.Janitor:Add(searchBtn.MouseEnter:Connect(function()
		Creator.Tween(searchBtn, Creator.Tweens.Fast, { BackgroundColor3 = Theme.Get("ElementHover") })
	end))
	self.Janitor:Add(searchBtn.MouseLeave:Connect(function()
		Creator.Tween(searchBtn, Creator.Tweens.Fast, { BackgroundColor3 = Theme.Get("ElementBg") })
	end))
	self.Janitor:Add(searchBtn.MouseButton1Click:Connect(function()
		self:OpenSearch()
	end))

	local function makeTopIconButton(name, iconName, order, isDanger, onClick)
		local btn = Creator.New("TextButton", {
			Name = name,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			LayoutOrder = order,
			ZIndex = 6,
			Parent = rightCluster,
		})
		Theme.Bind(btn, "BackgroundColor3", "ElementBg")
		Creator.Corner(btn, 8)
		Creator.SpecularStroke(btn, 1, 0.72, 0.94, "Border")

		local ico = Creator.Icon(iconName, {
			Size = 14,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "TextMuted",
			Parent = btn,
		})

		self.Janitor:Add(btn.MouseEnter:Connect(function()
			local bgTarget = isDanger and Theme.Get("Danger") or Theme.Get("ElementHover")
			Creator.Tween(btn, Creator.Tweens.Fast, {
				BackgroundColor3 = bgTarget,
				BackgroundTransparency = isDanger and 0.72 or 0.12,
			})
			Creator.Tween(ico, Creator.Tweens.Fast, {
				ImageColor3 = isDanger and Theme.Get("Danger") or Theme.Get("Text"),
			})
		end))
		self.Janitor:Add(btn.MouseLeave:Connect(function()
			Creator.Tween(btn, Creator.Tweens.Fast, {
				BackgroundColor3 = Theme.Get("ElementBg"),
				BackgroundTransparency = 0.35,
			})
			Creator.Tween(ico, Creator.Tweens.Fast, {
				ImageColor3 = Theme.Get("TextMuted"),
			})
		end))
		self.Janitor:Add(btn.MouseButton1Click:Connect(onClick))
		return btn, ico
	end

	local sidebarToggleBtn, sidebarToggleIco = makeTopIconButton(
		"SidebarToggleBtn",
		self.SidebarCollapsed and "panel-left-open" or "panel-left-close",
		2,
		false,
		function()
			self:SetSidebarCollapsed(not self.SidebarCollapsed)
		end
	)
	self._sidebarToggleIco = sidebarToggleIco
	Nyx:_AttachTooltip(sidebarToggleBtn, "Toggle Sidebar", self.Janitor)

	local minBtn = makeTopIconButton("MinimizeBtn", "minus", 3, false, function()
		self:Minimize()
	end)
	Nyx:_AttachTooltip(minBtn, "Minimize", self.Janitor)

	local closeBtn = makeTopIconButton("CloseBtn", "x", 4, true, function()
		if self.ConfirmClose then
			Nyx:Dialog({
				Title = "Close " .. self.Title .. "?",
				Content = "This will unload the interface cleanly from your screen.",
				Icon = "log-out",
				Buttons = {
					{ Title = "Stay", Variant = "Ghost" },
					{
						Title = "Close UI",
						Variant = "Danger",
						Callback = function()
							self:Destroy(false)
						end,
					},
				},
			})
		else
			self:Destroy(false)
		end
	end)
	Nyx:_AttachTooltip(closeBtn, "Close", self.Janitor)

	-- Body Container (below TopBar)
	local body = Creator.New("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 1, -52),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = shell,
	})

	-- Flush Integrated Sidebar
	local sidebarWidth = self.SidebarCollapsed and SIDEBAR_COLLAPSED or SIDEBAR_EXPANDED
	local sidebar = Creator.New("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		BackgroundTransparency = Theme.GetSurfaceAlpha("Sidebar"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = body,
	})
	Theme.Bind(sidebar, "BackgroundColor3", "SidebarBg")
	pcall(function()
		local sc = Creator.Corner(sidebar, 0)
		sc.BottomLeftRadius = UDim.new(0, 14)
	end)
	self.Sidebar = sidebar

	local sidebarDivider = Creator.New("Frame", {
		Name = "SidebarDivider",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = sidebar,
	})
	Theme.Bind(sidebarDivider, "BackgroundColor3", "Divider")

	local tabScroll = Creator.New("ScrollingFrame", {
		Name = "TabScroll",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -1, 1, -62),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = sidebar,
	})
	Theme.Bind(tabScroll, "ScrollBarImageColor3", "Divider")
	self._tabScroll = tabScroll

	local tabInner = Creator.New("Frame", {
		Name = "TabInner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = tabScroll,
	})
	Creator.Padding(tabInner, 10, 8, 8, 8)

	local tabActivePill = Creator.New("Frame", {
		Name = "ActiveTabPill",
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 4,
		Parent = tabInner,
	})
	Theme.Bind(tabActivePill, "BackgroundColor3", "AccentSoft")
	Creator.Corner(tabActivePill, 8)
	local pillStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = tabActivePill,
	})
	Theme.Bind(pillStroke, "Color", "Accent")
	self._tabActivePill = tabActivePill

	local tabListContainer = Creator.New("Frame", {
		Name = "TabList",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = tabInner,
	})
	Creator.List(tabListContainer, 4, Enum.FillDirection.Vertical)
	self._tabList = tabListContainer

	-- Sidebar Footer User Card
	local userCard = Creator.New("Frame", {
		Name = "UserCard",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -8),
		Size = UDim2.new(1, -16, 0, 46),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = sidebar,
	})
	Theme.Bind(userCard, "BackgroundColor3", "ElementBg")
	Creator.Corner(userCard, 9)
	local userStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.84,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = userCard,
	})
	Theme.Bind(userStroke, "Color", "Border")

	local player = Env.GetLocalPlayer()
	local avatarImg = Creator.New("ImageLabel", {
		Name = "Avatar",
		AnchorPoint = self.SidebarCollapsed and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
		Position = self.SidebarCollapsed and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Image = player and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150") or "",
		Parent = userCard,
	})
	self._avatarImg = avatarImg
	Theme.Bind(avatarImg, "BackgroundColor3", "InputBg")
	Creator.Corner(avatarImg, 15)
	local avatarStroke = Creator.New("UIStroke", {
		Thickness = 1,
		Transparency = 0.45,
		Parent = avatarImg,
	})
	Theme.Bind(avatarStroke, "Color", "Accent")

	local onlineDot = Creator.New("Frame", {
		Name = "OnlineDot",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.fromOffset(8, 8),
		BorderSizePixel = 0,
		Parent = avatarImg,
	})
	Theme.Bind(onlineDot, "BackgroundColor3", "Success")
	Creator.Corner(onlineDot, 4)
	local dotStroke = Creator.New("UIStroke", {
		Thickness = 1.5,
		Parent = onlineDot,
	})
	Theme.Bind(dotStroke, "Color", "ElementBg")

	local userTextWrap = Creator.New("Frame", {
		Name = "UserInfo",
		Position = UDim2.fromOffset(45, 0),
		Size = UDim2.new(1, -50, 1, 0),
		BackgroundTransparency = 1,
		Visible = not self.SidebarCollapsed,
		Parent = userCard,
	})
	local userName = player and player.DisplayName or "Developer"
	local userHandle = player and ("@" .. player.Name) or "@studio"
	Creator.Label({
		Text = userName,
		TextSize = 12,
		Weight = "Bold",
		ColorToken = "Text",
		Position = UDim2.fromOffset(0, 7),
		Size = UDim2.new(1, 0, 0, 15),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userTextWrap,
	})
	Creator.Label({
		Text = userHandle,
		TextSize = 10,
		Weight = "Medium",
		ColorToken = "TextDim",
		Position = UDim2.fromOffset(0, 23),
		Size = UDim2.new(1, 0, 0, 13),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userTextWrap,
	})
	self._userTextWrap = userTextWrap

	-- Content Host
	local contentHost = Creator.New("Frame", {
		Name = "ContentHost",
		Position = UDim2.fromOffset(sidebarWidth + 12, 10),
		Size = UDim2.new(1, -(sidebarWidth + 24), 1, -20),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = body,
	})
	self.ContentHost = contentHost

	local function updateResponsiveChrome()
		local w = windowRoot.AbsoluteSize.X
		local h = windowRoot.AbsoluteSize.Y
		local compactSearch = w < 540
		searchPlaceholder.Visible = not compactSearch
		searchHint.Visible = not compactSearch
		searchBtn.Size = compactSearch and UDim2.fromOffset(28, 28) or UDim2.fromOffset(146, 28)
		local rightW = compactSearch and 130 or 248
		brandCluster.Size = UDim2.new(1, -(rightW + 40), 1, 0)
		subLabel.Visible = (h >= 340) and (#self.Subtitle > 0)
		self.OnContentWidthChanged:Fire(contentHost.AbsoluteSize.X)
	end

	self.Janitor:Add(contentHost:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		self.OnContentWidthChanged:Fire(contentHost.AbsoluteSize.X)
	end))
	self.Janitor:Add(windowRoot:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateResponsiveChrome))

	-- Resize Handle (Bottom-Right 2-Line Diagonal Corner Grip)
	local resizeTouchSize = Env.IsTouchDevice() and 28 or 20
	local resizeHandle = Creator.New("TextButton", {
		Name = "ResizeHandle",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(resizeTouchSize, resizeTouchSize),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = shell,
	})
	local resizeGrip = Creator.New("Frame", {
		Name = "ResizeGrip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -2, 1, -2),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 16,
		Parent = resizeHandle,
	})
	local gripScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = resizeGrip,
	})
	local gripOuter = Creator.New("Frame", {
		Name = "GripLineOuter",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -7, 1, -7),
		Size = UDim2.fromOffset(10, 2),
		Rotation = -45,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = resizeGrip,
	})
	Theme.Bind(gripOuter, "BackgroundColor3", "TextDim")
	Creator.Corner(gripOuter, 1)

	local gripInner = Creator.New("Frame", {
		Name = "GripLineInner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(5, 2),
		Rotation = -45,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = resizeGrip,
	})
	Theme.Bind(gripInner, "BackgroundColor3", "TextDim")
	Creator.Corner(gripInner, 1)

	Nyx:_AttachTooltip(resizeHandle, "Drag to resize", self.Janitor)

	local resizing = false
	local resizeStart = Vector2.zero
	local resizeInitW = 0
	local resizeInitH = 0
	local resizeInitPos = UDim2.new()

	local function setGripHighlight(active)
		local col = active and Theme.Get("Accent") or Theme.Get("TextDim")
		local alpha = active and 0.05 or 0.42
		Creator.Spring(gripOuter, "Snappy", { BackgroundColor3 = col, BackgroundTransparency = alpha })
		Creator.Spring(gripInner, "Snappy", { BackgroundColor3 = col, BackgroundTransparency = alpha })
		Creator.Spring(gripScale, "Snappy", { Scale = active and 1.1 or 1 })
	end

	self.Janitor:Add(resizeHandle.MouseEnter:Connect(function()
		if not resizing then
			setGripHighlight(true)
		end
	end))
	self.Janitor:Add(resizeHandle.MouseLeave:Connect(function()
		if not resizing then
			setGripHighlight(false)
		end
	end))

	self.Janitor:Add(resizeHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStart = Vector2.new(input.Position.X, input.Position.Y)
			resizeInitW = windowRoot.AbsoluteSize.X
			resizeInitH = windowRoot.AbsoluteSize.Y
			resizeInitPos = windowRoot.Position
			setGripHighlight(true)
		end
	end))
	self.Janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if not resizing then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local curVp = Env.GetViewportSize()
			local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStart
			local newW = math.clamp(resizeInitW + delta.X, minW, math.min(maxW, curVp.X - 20))
			local newH = math.clamp(resizeInitH + delta.Y, minH, math.min(maxH, curVp.Y - 20))
			local dw = newW - resizeInitW
			local dh = newH - resizeInitH
			local newSize = UDim2.fromOffset(newW, newH)
			local newPos = UDim2.new(
				resizeInitPos.X.Scale,
				resizeInitPos.X.Offset + math.floor(dw * 0.5),
				resizeInitPos.Y.Scale,
				resizeInitPos.Y.Offset + math.floor(dh * 0.5)
			)
			Creator.Spring(windowRoot, "Drag", {
				Size = newSize,
				Position = newPos,
			})
			self.LastSize = newSize
			self.LastPos = newPos
		end
	end))
	self.Janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			resizing = false
			setGripHighlight(false)
		end
	end))

	-- Floating Minimized Glass Pill
	local miniWrapper = Creator.New("Frame", {
		Name = "NyxMinimizedWrapper",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(140, 38),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
		Parent = rootGui,
	})

	local miniScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = miniWrapper,
	})
	self._miniScale = miniScale

	local miniCanvas = Creator.New("CanvasGroup", {
		Name = "MiniCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = miniWrapper,
	})
	self._miniCanvas = miniCanvas

	local miniPill = Creator.New("Frame", {
		Name = "NyxMinimizedPill",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 38),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 51,
		Parent = miniCanvas,
	})
	Theme.Bind(miniPill, "BackgroundColor3", "WindowBg")
	local miniCorner = Creator.Corner(miniPill, 19)
	Creator.SpecularStroke(miniPill, 1, 0.48, 0.86, "Border")
	Creator.SyncSize(miniWrapper, miniPill, self.Janitor)
	local miniPad = Creator.Padding(miniPill, 0, 12, 0, 10)
	local miniList = Creator.List(miniPill, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	local miniIconWrap = Creator.New("Frame", {
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 1,
		ZIndex = 52,
		Parent = miniPill,
	})
	Theme.Bind(miniIconWrap, "BackgroundColor3", "AccentSoft")
	local miniIconWrapCorner = Creator.Corner(miniIconWrap, 12)
	local miniIcon = Creator.Icon(self.Icon, {
		Size = 13,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ColorToken = "Accent",
		ZIndex = 53,
		Parent = miniIconWrap,
	})
	local miniIconCorner = Creator.Corner(miniIcon, 0)
	self._miniCorner = miniCorner
	self._miniPad = miniPad
	self._miniList = miniList
	self._miniIconWrap = miniIconWrap
	self._miniIconWrapCorner = miniIconWrapCorner
	self._miniIcon = miniIcon
	self._miniIconCorner = miniIconCorner

	local miniLabel = Creator.Label({
		Text = self.Title,
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 52,
		Parent = miniPill,
	})
	self._miniLabel = miniLabel

	local miniChevron = Creator.Icon("chevron-down", {
		Size = 14,
		ColorToken = "TextMuted",
		LayoutOrder = 3,
		ZIndex = 52,
		Parent = miniPill,
	})
	miniChevron.Rotation = 180
	self._miniChevron = miniChevron

	local miniHitbox = Creator.New("TextButton", {
		Name = "MiniHitbox",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 55,
		Parent = miniWrapper,
	})
	self._miniPill = miniWrapper
	self._miniPillBg = miniPill
	self:_RefreshMinimizeVisuals()

	self.Janitor:Add(miniHitbox.MouseEnter:Connect(function()
		Creator.Spring(self._miniScale, "DockPop", { Scale = 1.06 })
	end))
	self.Janitor:Add(miniHitbox.MouseLeave:Connect(function()
		Creator.Spring(self._miniScale, "Snappy", { Scale = 1 })
	end))

	Creator.MakeDraggable(miniHitbox, miniWrapper, self.Janitor, function()
		self:Restore()
	end, { Smooth = true, Clamp = true })

	-- Acrylic live sync
	self.Janitor:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(shell, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
		Creator.Tween(sidebar, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Sidebar") })
		Creator.Tween(miniPill, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
	end))

	-- Viewport / PreferredInput Auto-Reflow
	Env.OnInputOrViewportChanged(self.Janitor, function()
		if self.Destroyed then
			return
		end
		local nowVp = Env.GetViewportSize()
		if windowRoot.AbsoluteSize.X > nowVp.X - 16 or windowRoot.AbsoluteSize.Y > nowVp.Y - 16 then
			local fitW = math.clamp(windowRoot.AbsoluteSize.X, 320, math.max(320, nowVp.X - 24))
			local fitH = math.clamp(windowRoot.AbsoluteSize.Y, 240, math.max(240, nowVp.Y - 24))
			windowRoot.Size = UDim2.fromOffset(fitW, fitH)
			windowRoot.Position = UDim2.fromScale(0.5, 0.5)
			self.LastSize = windowRoot.Size
			self.LastPos = windowRoot.Position
		end
		updateResponsiveChrome()
	end)

	-- Global Shortcuts: ToggleKey & Ctrl+K Search
	self.Janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or UserInputService:GetFocusedTextBox() then
			return
		end
		if self.ToggleKey and self.ToggleKey ~= Enum.KeyCode.Unknown and input.KeyCode == self.ToggleKey then
			self:Toggle()
			return
		end
		if input.KeyCode == Enum.KeyCode.K then
			local ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			if ctrlHeld then
				self:OpenSearch()
			end
		end
	end))

	-- Optional Quick Intro Animation (deferred if KeySystem gates entry)
	local hasKeyGate = type(config.KeySystem) == "table" and config.KeySystem.Enabled
	if hasKeyGate then
		windowRoot.Visible = false
	elseif config.Intro == true then
		windowRoot.Visible = false
		Nyx:_PlayIntro(self.Title, self.Icon, function()
			if not self.Destroyed then
				self:_ShowWithEntrance()
			end
		end)
	else
		self:_ShowWithEntrance()
	end

	task.defer(updateResponsiveChrome)
	return self
end

function Window:_ShowWithEntrance()
	self._animId += 1
	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	local vp = Env.GetViewportSize()
	local targetPos = toScalePos(self.LastPos)
	local startPos = UDim2.fromScale(targetPos.X.Scale, targetPos.Y.Scale + 18 / math.max(1, vp.Y))
	Creator.SpringSnap(self._windowScale, { Scale = 0.92 })
	Creator.SpringSnap(self.Root, { Position = startPos })
	Creator.SpringSnap(self._windowCanvas, { GroupTransparency = 1 })
	self.Shell.BackgroundTransparency = Theme.GetSurfaceAlpha("Window")
	self.Root.Visible = true
	Creator.Spring(self._windowScale, "MacOpen", { Scale = 1 })
	Creator.Spring(self.Root, "MacOpen", { Position = targetPos })
	Creator.Spring(self._windowCanvas, "FadeIn", { GroupTransparency = 0 })
end

function Window:SetSidebarCollapsed(collapsed)
	self.SidebarCollapsed = collapsed == true
	local targetW = self.SidebarCollapsed and SIDEBAR_COLLAPSED or SIDEBAR_EXPANDED
	Icons.Apply(self._sidebarToggleIco, self.SidebarCollapsed and "panel-left-open" or "panel-left-close")
	self._userTextWrap.Visible = not self.SidebarCollapsed

	self._avatarImg.AnchorPoint = self.SidebarCollapsed and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
	Creator.Spring(self._avatarImg, "Smooth", {
		Position = self.SidebarCollapsed and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 8, 0.5, 0),
	})

	for _, tab in ipairs(self.Tabs) do
		tab:_SetSidebarCompact(self.SidebarCollapsed)
	end

	Creator.Spring(self.Sidebar, "Smooth", {
		Size = UDim2.new(0, targetW, 1, 0),
	})
	Creator.Spring(self.ContentHost, "Smooth", {
		Position = UDim2.fromOffset(targetW + 12, 10),
		Size = UDim2.new(1, -(targetW + 24), 1, -20),
	}, function()
		if not self.Destroyed then
			self.OnContentWidthChanged:Fire(self.ContentHost.AbsoluteSize.X)
			if self.ActiveTab then
				self:_MoveTabPill(self.ActiveTab)
			end
		end
	end)
end

function Window:_MoveTabPill(tab)
	if not tab or not tab._navButton then
		return
	end
	if self._pillUpdateQueued then
		return
	end
	self._pillUpdateQueued = true
	task.defer(function()
		self._pillUpdateQueued = false
		if self.Destroyed or not tab._navButton or not tab._navButton.Parent then
			return
		end
		local relY = tab._navButton.AbsolutePosition.Y - self._tabList.AbsolutePosition.Y
		local btnH = tab._navButton.AbsoluteSize.Y
		if btnH <= 0 then
			btnH = 34
		end
		if not self._tabActivePill.Visible then
			Creator.SpringSnap(self._tabActivePill, {
				Position = UDim2.fromOffset(0, relY),
				Size = UDim2.new(1, 0, 0, btnH),
			})
			self._tabActivePill.Visible = true
		else
			Creator.Spring(self._tabActivePill, "Pill", {
				Position = UDim2.fromOffset(0, relY),
				Size = UDim2.new(1, 0, 0, btnH),
			})
		end
	end)
end

function Window:AddTab(tabConfig)
	local newTab = Tab.new(self, tabConfig)
	table.insert(self.Tabs, newTab)
	newTab:_SetSidebarCompact(self.SidebarCollapsed)

	if not self.ActiveTab then
		self:SelectTab(newTab, true)
	end
	return newTab
end

function Window:SelectTab(targetTab, instant)
	if not targetTab or self.ActiveTab == targetTab then
		return
	end
	for _, tab in ipairs(self.Tabs) do
		local isTarget = (tab == targetTab)
		tab:_SetActive(isTarget, instant)
	end
	self.ActiveTab = targetTab
	self:_MoveTabPill(targetTab)
end

function Window:_RefreshMinimizeVisuals()
	local targetIcon = self._customMiniIcon or self.Icon
	local targetTint = (self._customMiniIcon ~= nil) and self._customMiniIconTint or self.IconTint
	local touch = Env.IsTouchDevice()

	if self.MinimizeMode == "Logo" then
		local boxPx = touch and 50 or 46
		local cornerPx = touch and 15 or 14
		local innerPx = touch and 38 or 36
		local assetRad = touch and 11 or 10
		self._miniPillBg.AutomaticSize = Enum.AutomaticSize.None
		self._miniPillBg.Size = UDim2.fromOffset(boxPx, boxPx)
		self._miniCorner.CornerRadius = UDim.new(0, cornerPx)
		self._miniPad.PaddingTop = UDim.new(0, 0)
		self._miniPad.PaddingRight = UDim.new(0, 0)
		self._miniPad.PaddingBottom = UDim.new(0, 0)
		self._miniPad.PaddingLeft = UDim.new(0, 0)
		self._miniList.Padding = UDim.new(0, 0)
		self._miniIconWrap.Size = UDim2.fromOffset(innerPx, innerPx)
		self._miniIconWrapCorner.CornerRadius = UDim.new(0, assetRad)
		self._miniLabel.Visible = false
		self._miniChevron.Visible = false
		applyMiniLogo(self._miniIcon, self._miniIconCorner, self._miniIconWrap, targetIcon, targetTint, 20, innerPx, assetRad)
		self._miniPill.Size = UDim2.fromOffset(boxPx, boxPx)
	else
		local pillH = touch and 42 or 38
		local pillRad = touch and 21 or 19
		self._miniPillBg.AutomaticSize = Enum.AutomaticSize.X
		self._miniPillBg.Size = UDim2.fromOffset(0, pillH)
		self._miniCorner.CornerRadius = UDim.new(0, pillRad)
		self._miniPad.PaddingTop = UDim.new(0, 0)
		self._miniPad.PaddingRight = UDim.new(0, 12)
		self._miniPad.PaddingBottom = UDim.new(0, 0)
		self._miniPad.PaddingLeft = UDim.new(0, 10)
		self._miniList.Padding = UDim.new(0, 8)
		self._miniIconWrap.Size = UDim2.fromOffset(24, 24)
		self._miniIconWrapCorner.CornerRadius = UDim.new(0, 12)
		self._miniLabel.Visible = true
		self._miniChevron.Visible = true
		applyMiniLogo(self._miniIcon, self._miniIconCorner, self._miniIconWrap, targetIcon, targetTint, 13, 22, 11)
		task.defer(function()
			if not self.Destroyed and self._miniPillBg and self._miniPill then
				local sz = self._miniPillBg.AbsoluteSize
				if sz.X > 0 and sz.Y > 0 then
					self._miniPill.Size = UDim2.fromOffset(sz.X, sz.Y)
				end
			end
		end)
	end
end

function Window:_GetPillCenterPos()
	local vp = Env.GetViewportSize()
	local pos = self._miniPill.Position
	local touch = Env.IsTouchDevice()
	local halfH = self.MinimizeMode == "Logo" and (touch and 25 or 23) or (touch and 21 or 19)
	return UDim2.fromOffset(
		math.floor(pos.X.Scale * vp.X + pos.X.Offset),
		math.floor(pos.Y.Scale * vp.Y + pos.Y.Offset + halfH)
	)
end

function Window:Minimize()
	if self.Minimized or self.Destroyed then
		return
	end
	self.Minimized = true
	self._animId += 1
	local myAnim = self._animId
	self.Nyx:_HideTooltip()

	if self._windowScale.Scale > 0.92 then
		self.LastPos = toScalePos(self.Root.Position)
		self.LastSize = self.Root.Size
	end

	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	Creator.SpringStop(self._miniScale)
	Creator.SpringStop(self._miniCanvas)

	local basePos = toScalePos(self.LastPos)
	local pillPos = toScalePos(self:_GetPillCenterPos())
	local glidePos = UDim2.fromScale(
		basePos.X.Scale + (pillPos.X.Scale - basePos.X.Scale) * 0.22,
		basePos.Y.Scale + (pillPos.Y.Scale - basePos.Y.Scale) * 0.22
	)

	Creator.Spring(self.Root, "MacClose", { Position = glidePos })
	Creator.Spring(self._windowScale, "MacClose", { Scale = 0.88 })
	Creator.Spring(self._windowCanvas, "FadeOut", { GroupTransparency = 1 }, function()
		if not self.Destroyed and self.Minimized and self._animId == myAnim then
			self.Root.Visible = false
			Creator.SpringSnap(self.Root, { Position = self.LastPos })
		end
	end)

	task.delay(0.08, function()
		if not self.Destroyed and self.Minimized and self._animId == myAnim then
			Creator.SpringSnap(self._miniScale, { Scale = 0.84 })
			Creator.SpringSnap(self._miniCanvas, { GroupTransparency = 1 })
			self._miniPill.Visible = true
			Creator.Spring(self._miniScale, "DockPop", { Scale = 1 })
			Creator.Spring(self._miniCanvas, "FadeIn", { GroupTransparency = 0 })
		end
	end)
end

function Window:Restore()
	if not self.Minimized or self.Destroyed then
		return
	end
	self.Minimized = false
	self._animId += 1
	local myAnim = self._animId
	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	Creator.SpringStop(self._miniScale)
	Creator.SpringStop(self._miniCanvas)

	if self._miniPill.Visible then
		Creator.Spring(self._miniScale, "MacClose", { Scale = 0.84 })
		Creator.Spring(self._miniCanvas, "FadeOut", { GroupTransparency = 1 }, function()
			if not self.Destroyed and not self.Minimized and self._animId == myAnim then
				self._miniPill.Visible = false
			end
		end)
	end

	local basePos = toScalePos(self.LastPos)
	local pillPos = toScalePos(self:_GetPillCenterPos())
	local startPos = UDim2.fromScale(
		basePos.X.Scale + (pillPos.X.Scale - basePos.X.Scale) * 0.20,
		basePos.Y.Scale + (pillPos.Y.Scale - basePos.Y.Scale) * 0.20
	)

	Creator.SpringSnap(self.Root, {
		Position = startPos,
		Size = self.LastSize,
	})
	Creator.SpringSnap(self._windowScale, { Scale = 0.90 })
	Creator.SpringSnap(self._windowCanvas, { GroupTransparency = 1 })
	self.Shell.BackgroundTransparency = Theme.GetSurfaceAlpha("Window")
	self.Root.Visible = true
	Creator.Spring(self._windowScale, "MacOpen", { Scale = 1 })
	Creator.Spring(self.Root, "MacOpen", { Position = basePos })
	Creator.Spring(self._windowCanvas, "FadeIn", { GroupTransparency = 0 })
end

function Window:Toggle()
	if self.Minimized then
		self:Restore()
	else
		self:Minimize()
	end
end

function Window:SetTitle(newTitle, newSubtitle)
	if type(newTitle) == "string" then
		self.Title = newTitle
		self._titleLabel.Text = newTitle
		self._miniLabel.Text = newTitle
	end
	if type(newSubtitle) == "string" then
		self.Subtitle = newSubtitle
		self._subLabel.Text = newSubtitle
		self._subLabel.Visible = #newSubtitle > 0
	end
end

function Window:SetIcon(iconInput, tint)
	if iconInput ~= nil then
		self.Icon = iconInput
	end
	if tint ~= nil then
		self.IconTint = tint
	end
	applyBrandLogo(self._brandIcon, self._brandIconCorner, self.Icon, self.IconTint)
	self:_RefreshMinimizeVisuals()
end

function Window:SetMinimizeIcon(iconInput, tint)
	self._customMiniIcon = iconInput
	self._customMiniIconTint = tint
	self:_RefreshMinimizeVisuals()
end

function Window:SetMinimizeMode(mode)
	self.MinimizeMode = normalizeMinimizeMode(mode)
	self:_RefreshMinimizeVisuals()
end

function Window:SetOpacity(alpha)
	Theme.SetAcrylic(Theme.Acrylic, alpha)
end

function Window:_RegisterSearchItem(item)
	table.insert(self.SearchItems, item)
end

function Window:OpenSearch()
	if self.Nyx._OpenSearchPalette then
		self.Nyx:_OpenSearchPalette(self)
	end
end

function Window:AddSettingsTab(cfg)
	if self.Nyx._BuildSettingsTab then
		return self.Nyx:_BuildSettingsTab(self, cfg)
	end
	return nil
end

function Window:Destroy(instant)
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	self._animId += 1
	self.Nyx:_HideTooltip()

	if instant == true or not self.Root.Visible then
		self.Janitor:Destroy()
		return
	end

	local curPos = toScalePos(self.Root.Position)
	local vp = Env.GetViewportSize()
	local endPos = UDim2.fromScale(curPos.X.Scale, curPos.Y.Scale + 14 / math.max(1, vp.Y))
	Creator.SpringStop(self.Root)
	Creator.SpringStop(self._windowScale)
	Creator.SpringStop(self._windowCanvas)
	Creator.Spring(self.Root, "MacClose", { Position = endPos })
	Creator.Spring(self._windowScale, "MacClose", { Scale = 0.92 })
	Creator.Spring(self._windowCanvas, "FadeOut", { GroupTransparency = 1 }, function()
		self.Janitor:Destroy()
	end)
end

return Window
