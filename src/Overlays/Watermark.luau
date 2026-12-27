local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")

local StatsService = Env.Services.Stats

return function(Nyx, config)
	config = config or {}
	local title = config.Title or "Nyx UI"
	local icon = config.Icon or "sparkles"
	local showFps = config.ShowFPS ~= false
	local showPing = config.ShowPing ~= false

	local jan = Janitor.new()
	Nyx.Janitor:Add(jan)

	local gui = Nyx:_EnsureGui()

	local wrapper = Creator.New("Frame", {
		Name = "NyxWatermark",
		AnchorPoint = config.AnchorPoint or Vector2.new(1, 0),
		Position = config.Position or UDim2.new(1, -18, 0, 14),
		Size = UDim2.fromOffset(120, 32),
		BackgroundTransparency = 1,
		Visible = config.Visible ~= false,
		Active = true,
		ZIndex = 60,
		Parent = gui,
	})
	jan:Add(wrapper)

	local pill = Creator.New("Frame", {
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
		BorderSizePixel = 0,
		ZIndex = 61,
		Parent = wrapper,
	})
	Theme.Bind(pill, "BackgroundColor3", "WindowBg")
	Creator.Corner(pill, 16)
	Creator.SpecularStroke(pill, 1, 0.48, 0.88, "Border")
	Creator.SyncSize(wrapper, pill, jan)
	Creator.Padding(pill, 0, 12, 0, 10)
	Creator.List(pill, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

	local isAssetIcon = Icons.IsAsset(icon)
	local useTint = (config.IconTint ~= nil) and (config.IconTint == true) or (not isAssetIcon)
	local wmIcon = Creator.Icon(icon, {
		Size = isAssetIcon and 18 or 13,
		ImageColor3 = (not useTint) and Color3.fromRGB(255, 255, 255) or nil,
		ColorToken = useTint and "Accent" or nil,
		LayoutOrder = 1,
		ZIndex = 62,
		Parent = pill,
	})
	if isAssetIcon and not useTint then
		wmIcon.ScaleType = Enum.ScaleType.Crop
		Creator.Corner(wmIcon, 9)
	end

	local titleLbl = Creator.Label({
		Text = title,
		TextSize = 12,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 62,
		Parent = pill,
	})

	local metricsLbl = Creator.Label({
		Text = "",
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "TextMuted",
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = showFps or showPing,
		LayoutOrder = 3,
		ZIndex = 62,
		Parent = pill,
	})

	local hitbox = Creator.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 65,
		Parent = wrapper,
	})
	Creator.MakeDraggable(hitbox, wrapper, jan)

	jan:Add(Theme.AcrylicChanged:Connect(function()
		Creator.Tween(pill, Creator.Tweens.Smooth, { BackgroundTransparency = Theme.GetSurfaceAlpha("Window") })
	end))

	if showFps or showPing then
		local thread = task.spawn(function()
			while wrapper.Parent do
				local parts = {}
				if showFps then
					local fps = math.floor(1 / math.max(Env.Services.RunService.RenderStepped:Wait(), 0.001))
					table.insert(parts, tostring(math.clamp(fps, 1, 999)) .. " FPS")
				end
				if showPing then
					local pingMs = 0
					pcall(function()
						pingMs = math.round(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue())
					end)
					table.insert(parts, tostring(pingMs) .. " ms")
				end
				metricsLbl.Text = "|  " .. table.concat(parts, "  |  ")
				task.wait(0.6)
			end
		end)
		jan:Add(thread)
	end

	local handle = {}
	function handle:SetTitle(newTitle)
		titleLbl.Text = tostring(newTitle or "")
	end
	function handle:SetVisible(visible)
		wrapper.Visible = visible == true
	end
	function handle:Destroy()
		jan:Destroy()
	end
	return handle
end
