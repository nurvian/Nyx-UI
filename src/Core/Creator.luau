local Env = __require("Core/Env")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Spring = __require("Core/Spring")

local TweenService = Env.Services.TweenService
local UserInputService = Env.Services.UserInputService

local activeTweens = setmetatable({}, { __mode = "k" })

local Creator = {
	Tweens = {
		Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		Smooth = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		Pill = TweenInfo.new(0.26, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		Spring = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		MacOpen = TweenInfo.new(0.32, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		MacClose = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		MacPill = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	},
}

local FONT_WEIGHTS = {
	Regular = Enum.FontWeight.Regular,
	Medium = Enum.FontWeight.Medium,
	SemiBold = Enum.FontWeight.SemiBold,
	Bold = Enum.FontWeight.Bold,
	ExtraBold = Enum.FontWeight.ExtraBold,
}

local FALLBACK_FONTS = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	SemiBold = Enum.Font.GothamSemibold,
	Bold = Enum.Font.GothamBold,
	ExtraBold = Enum.Font.GothamBlack,
}

local cachedFonts = {}

function Creator.Font(weightName)
	local key = weightName or "Regular"
	if cachedFonts[key] then
		return cachedFonts[key]
	end
	local ok, face = pcall(function()
		local base = Font.fromEnum(Enum.Font.BuilderSans)
		base.Weight = FONT_WEIGHTS[key] or Enum.FontWeight.Regular
		return base
	end)
	if ok and face then
		cachedFonts[key] = face
		return face
	end
	local fallback = Font.fromEnum(FALLBACK_FONTS[key] or Enum.Font.Gotham)
	cachedFonts[key] = fallback
	return fallback
end

function Creator.ApplyFont(label, weightName)
	local ok = pcall(function()
		label.FontFace = Creator.Font(weightName)
	end)
	if not ok then
		label.Font = FALLBACK_FONTS[weightName] or Enum.Font.Gotham
	end
	return label
end

function Creator.New(className, props, children)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			if typeof(child) == "Instance" then
				child.Parent = inst
			end
		end
	end
	if props and props.Parent ~= nil then
		inst.Parent = props.Parent
	end
	return inst
end

function Creator.Tween(inst, tweenInfo, goal)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local instTweens = activeTweens[inst]
	if type(goal) == "table" then
		for prop in pairs(goal) do
			Spring.Stop(inst, prop)
			if instTweens and instTweens[prop] then
				pcall(function()
					instTweens[prop]:Cancel()
				end)
				instTweens[prop] = nil
			end
		end
	end
	local tween = TweenService:Create(inst, tweenInfo or Creator.Tweens.Fast, goal)
	if type(goal) == "table" then
		if not instTweens then
			instTweens = {}
			activeTweens[inst] = instTweens
		end
		for prop in pairs(goal) do
			instTweens[prop] = tween
		end
		tween.Completed:Once(function()
			local map = activeTweens[inst]
			if map then
				for prop, t in pairs(map) do
					if t == tween then
						map[prop] = nil
					end
				end
			end
		end)
	end
	tween:Play()
	return tween
end

function Creator.Spring(inst, profileOrName, goal, onComplete)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local instTweens = activeTweens[inst]
	if instTweens and type(goal) == "table" then
		for prop in pairs(goal) do
			if instTweens[prop] then
				pcall(function()
					instTweens[prop]:Cancel()
				end)
				instTweens[prop] = nil
			end
		end
	end
	return Spring.Target(inst, profileOrName, goal, onComplete)
end

function Creator.SpringStop(inst, propName)
	return Spring.Stop(inst, propName)
end

function Creator.SpringSnap(inst, goal)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local instTweens = activeTweens[inst]
	if instTweens and type(goal) == "table" then
		for prop in pairs(goal) do
			if instTweens[prop] then
				pcall(function()
					instTweens[prop]:Cancel()
				end)
				instTweens[prop] = nil
			end
		end
	end
	return Spring.Snap(inst, goal)
end

function Creator.Corner(parent, radius)
	return Creator.New("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
		Parent = parent,
	})
end

function Creator.Padding(parent, top, right, bottom, left)
	local t = top or 8
	local r = right ~= nil and right or t
	local b = bottom ~= nil and bottom or t
	local l = left ~= nil and left or r
	return Creator.New("UIPadding", {
		PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r),
		PaddingBottom = UDim.new(0, b),
		PaddingLeft = UDim.new(0, l),
		Parent = parent,
	})
end

function Creator.List(parent, gap, fillDir, hAlign, vAlign)
	return Creator.New("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap or 6),
		FillDirection = fillDir or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		Parent = parent,
	})
end

function Creator.SpecularStroke(parent, thickness, topAlpha, bottomAlpha, tokenName)
	local stroke = Creator.New("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Transparency = 0,
		Parent = parent,
	})
	Theme.Bind(stroke, "Color", tokenName or "Border")

	local tTop = topAlpha ~= nil and topAlpha or 0.62
	local tMid = math.clamp((tTop + (bottomAlpha or 0.92)) * 0.52, 0, 1)
	local tBot = bottomAlpha ~= nil and bottomAlpha or 0.92

	Creator.New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, tTop),
			NumberSequenceKeypoint.new(0.45, tMid),
			NumberSequenceKeypoint.new(1, tBot),
		}),
		Parent = stroke,
	})

	return stroke
end

function Creator.SyncSize(wrapper, content, janitor)
	local function sync()
		local sz = content.AbsoluteSize
		wrapper.Size = UDim2.fromOffset(sz.X, sz.Y)
	end
	local conn = content:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
	if janitor then
		janitor:Add(conn)
	end
	task.defer(sync)
	return nil
end

function Creator.DropShadow()
	return nil
end

function Creator.BindShadowToContent(wrapper, content, _, _, janitor)
	return Creator.SyncSize(wrapper, content, janitor)
end

function Creator.AmbientGlow(parent, tokenName)
	local glow = Creator.New("ImageLabel", {
		Name = "AmbientGlow",
		Position = UDim2.new(0, -80, 0, -90),
		Size = UDim2.new(0, 320, 0, 220),
		BackgroundTransparency = 1,
		Image = "rbxassetid://6014261993",
		ImageTransparency = 0.93,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
		Parent = parent,
	})
	Theme.Bind(glow, "ImageColor3", tokenName or "Accent")
	return glow
end

function Creator.Label(props)
	props = props or {}
	local weight = props.Weight or "Regular"
	local token = props.ColorToken or "Text"
	local lbl = Creator.New("TextLabel", {
		Name = props.Name or "Label",
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.new(1, 0, 0, 18),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.None,
		Text = props.Text or "",
		TextSize = props.TextSize or 13,
		TextTransparency = props.TextTransparency or 0,
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left,
		TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center,
		TextWrapped = props.TextWrapped == true,
		TextTruncate = props.TextTruncate or Enum.TextTruncate.None,
		RichText = props.RichText ~= false,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or 1,
	})
	Creator.ApplyFont(lbl, weight)
	if props.TextColor3 then
		lbl.TextColor3 = props.TextColor3
	else
		Theme.Bind(lbl, "TextColor3", token)
	end
	if props.Parent then
		lbl.Parent = props.Parent
	end
	return lbl
end

function Creator.Icon(iconInput, props)
	props = props or {}
	local size = props.Size or 16
	local img = Creator.New("ImageLabel", {
		Name = props.Name or "Icon",
		BackgroundTransparency = 1,
		Size = typeof(size) == "UDim2" and size or UDim2.fromOffset(size, size),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		ImageTransparency = props.ImageTransparency or 0,
		ScaleType = Enum.ScaleType.Fit,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or 1,
	})
	if props.ImageColor3 then
		img.ImageColor3 = props.ImageColor3
	else
		Theme.Bind(img, "ImageColor3", props.ColorToken or "TextMuted")
	end
	if iconInput and iconInput ~= "" then
		Icons.Apply(img, iconInput)
	end
	if props.Parent then
		img.Parent = props.Parent
	end
	return img
end

function Creator.MakeDraggable(handle, target, janitor, onClickWithoutDrag, options)
	options = options or {}
	local smooth = options.Smooth ~= false
	local clamp = options.Clamp ~= false
	local dragging = false
	local startMouse = Vector2.zero
	local startPos = UDim2.new()
	local maxDelta = 0
	local activeType = nil
	local lastClampedPos = target.Position

	local function clampPosition(rawPos)
		if not clamp then
			return rawPos
		end
		local vp = Env.GetViewportSize()
		local sz = target.AbsoluteSize
		local anc = target.AnchorPoint
		local margin = 8
		if vp.X <= 0 or vp.Y <= 0 or sz.X <= 0 or sz.Y <= 0 then
			return rawPos
		end
		local curX = rawPos.X.Scale * vp.X + rawPos.X.Offset
		local curY = rawPos.Y.Scale * vp.Y + rawPos.Y.Offset
		local minX = margin + anc.X * sz.X
		local maxX = math.max(minX, vp.X - margin - (1 - anc.X) * sz.X)
		local minY = margin + anc.Y * sz.Y
		local maxY = math.max(minY, vp.Y - margin - (1 - anc.Y) * sz.Y)
		local clampedX = math.clamp(curX, minX, maxX)
		local clampedY = math.clamp(curY, minY, maxY)
		return UDim2.fromOffset(math.round(clampedX), math.round(clampedY))
	end

	janitor:Add(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeType = input.UserInputType
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
			lastClampedPos = target.Position
			maxDelta = 0
		end
	end))

	janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMouse
			local dist = delta.Magnitude
			if dist > maxDelta then
				maxDelta = dist
			end
			if dist >= 2 then
				local nextPos = clampPosition(UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				))
				lastClampedPos = nextPos
				if smooth then
					Creator.Spring(target, "Drag", { Position = nextPos })
				else
					target.Position = nextPos
				end
			end
		end
	end))

	janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if activeType == input.UserInputType or input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
				if onClickWithoutDrag and maxDelta < 6 then
					onClickWithoutDrag()
				elseif options.OnDragEnd and maxDelta >= 2 then
					options.OnDragEnd(lastClampedPos)
				end
			end
		end
	end))
end

local function isAncestryVisible(inst)
	local cur = inst
	while cur do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		elseif cur:IsA("ScreenGui") then
			return cur.Enabled
		end
		cur = cur.Parent
	end
	return false
end

function Creator.AttachTooltip(trigger, text, tooltipController, janitor)
	if not tooltipController or type(text) ~= "string" or #text == 0 then
		return
	end
	local hovered = false
	local delayThread = nil

	local function cancelHover()
		hovered = false
		if delayThread then
			pcall(task.cancel, delayThread)
			delayThread = nil
		end
		tooltipController:Hide(trigger)
	end

	janitor:Add(trigger.MouseEnter:Connect(function()
		hovered = true
		local epochAtEnter = tooltipController._epoch or 0
		if delayThread then
			pcall(task.cancel, delayThread)
		end
		delayThread = task.delay(0.35, function()
			if hovered and (tooltipController._epoch or 0) == epochAtEnter and isAncestryVisible(trigger) then
				tooltipController:Show(text, trigger)
			end
		end)
	end))

	janitor:Add(trigger.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			cancelHover()
		end
	end))

	janitor:Add(trigger.MouseLeave:Connect(cancelHover))
end

return Creator
