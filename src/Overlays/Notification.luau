local Theme = __require("Core/Theme")
local Creator = __require("Core/Creator")

local Notification = {}
Notification.__index = Notification

local TYPE_CONFIG = {
	Info = { Token = "Accent", Icon = "info" },
	Success = { Token = "Success", Icon = "circle-check" },
	Warning = { Token = "Warning", Icon = "triangle-alert" },
	Error = { Token = "Danger", Icon = "circle-x" },
}

function Notification.new(Nyx)
	local self = setmetatable({
		Nyx = Nyx,
		Holder = nil,
	}, Notification)
	return self
end

function Notification:_EnsureHolder()
	if self.Holder and self.Holder.Parent then
		return self.Holder
	end
	local gui = self.Nyx:_EnsureGui()
	local holder = Creator.New("Frame", {
		Name = "NyxNotifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 310, 1, -36),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = gui,
	})
	Creator.List(holder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	self.Nyx.Janitor:Add(holder)
	self.Holder = holder
	return holder
end

function Notification:Push(config)
	config = config or {}
	local title = config.Title or config.Name or "Notification"
	local content = config.Content or config.Desc or ""
	local duration = config.Duration or config.Time or 4
	local kind = TYPE_CONFIG[config.Type or "Info"] or TYPE_CONFIG.Info
	local iconName = config.Icon or config.Image or kind.Icon
	local accentToken = kind.Token

	local holder = self:_EnsureHolder()

	local wrapper = Creator.New("Frame", {
		Name = "ToastWrapper",
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = holder,
	})

	local toastCanvas = Creator.New("CanvasGroup", {
		Name = "ToastCanvas",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 36, 0.5, 0),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 201,
		Parent = wrapper,
	})

	local card = Creator.New("TextButton", {
		Name = "ToastCard",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 201,
		Parent = toastCanvas,
	})
	Theme.Bind(card, "BackgroundColor3", "CardBg")
	Creator.Corner(card, 11)
	Creator.SpecularStroke(card, 1, 0.52, 0.88, "Border")
	Creator.SyncSize(wrapper, card)

	local body = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 202,
		Parent = card,
	})
	Creator.Padding(body, 10, 12, 16, 12)
	Creator.List(body, 4, Enum.FillDirection.Vertical)

	local headerRow = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 202,
		Parent = body,
	})

	local iconBadge = Creator.New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 203,
		Parent = headerRow,
	})
	Theme.Bind(iconBadge, "BackgroundColor3", "ElementBg")
	Creator.Corner(iconBadge, 6)
	Creator.Icon(iconName, {
		Size = 13,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ColorToken = accentToken,
		ZIndex = 204,
		Parent = iconBadge,
	})

	Creator.Label({
		Text = title,
		TextSize = 13,
		Weight = "Bold",
		ColorToken = "Text",
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -27, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 203,
		Parent = headerRow,
	})

	if content ~= "" then
		Creator.Label({
			Text = content,
			TextSize = 12,
			Weight = "Regular",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 203,
			Parent = body,
		})
	end

	-- Bottom timer progress bar (inset with rounded ends inside toast corner radius)
	local progressBg = Creator.New("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -6),
		Size = UDim2.new(1, -20, 0, 3),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 205,
		Parent = card,
	})
	Theme.Bind(progressBg, "BackgroundColor3", "Divider")
	Creator.Corner(progressBg, 2)

	local progressFill = Creator.New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 206,
		Parent = progressBg,
	})
	Theme.Bind(progressFill, "BackgroundColor3", accentToken)
	Creator.Corner(progressFill, 2)

	local dismissed = false
	local function dismiss()
		if dismissed or not card.Parent then
			return
		end
		dismissed = true
		Creator.Spring(toastCanvas, "MacClose", {
			Position = UDim2.new(0.5, 32, 0.5, 0),
		})
		Creator.Spring(toastCanvas, "FadeOut", {
			GroupTransparency = 1,
		}, function()
			if wrapper and wrapper.Parent then
				wrapper:Destroy()
			end
		end)
	end

	card.MouseButton1Click:Connect(dismiss)

	-- Slide in & start progress countdown
	Creator.Spring(toastCanvas, "MacOpen", { Position = UDim2.fromScale(0.5, 0.5) })
	Creator.Spring(toastCanvas, "FadeIn", { GroupTransparency = 0 })
	Creator.Tween(progressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 1, 0),
	})

	task.delay(duration, dismiss)
	return { Dismiss = dismiss }
end

return Notification
