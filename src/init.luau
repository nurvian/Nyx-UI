local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Signal = __require("Core/Signal")
local Spring = __require("Core/Spring")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")
local Config = __require("Core/Config")

local Section = __require("Layout/Section")
local Window = __require("Layout/Window")

-- Register all interactive components
Section._RegisterComponent("Toggle", __require("Components/Toggle"))
Section._RegisterComponent("Button", __require("Components/Button"))
Section._RegisterComponent("Slider", __require("Components/Slider"))
Section._RegisterComponent("Dropdown", __require("Components/Dropdown"))
Section._RegisterComponent("Input", __require("Components/Input"))
Section._RegisterComponent("Keybind", __require("Components/Keybind"))
Section._RegisterComponent("Colorpicker", __require("Components/Colorpicker"))
Section._RegisterComponent("Segmented", __require("Components/Segmented"))
Section._RegisterComponent("Paragraph", __require("Components/Paragraph"))
Section._RegisterComponent("Label", __require("Components/Label"))
Section._RegisterComponent("Divider", __require("Components/Divider"))

local Notification = __require("Overlays/Notification")
local DialogOverlay = __require("Overlays/Dialog")
local SearchPalette = __require("Overlays/SearchPalette")
local WatermarkOverlay = __require("Overlays/Watermark")
local KeySystemOverlay = __require("Overlays/KeySystem")
local KeybindHUD = __require("Overlays/KeybindHUD")
local ConfigTabBuilder = __require("Overlays/ConfigTab")

local UserInputService = Env.Services.UserInputService

local Nyx = {
	Version = "1.0.0",
	Janitor = Janitor.new(),
	Flags = {},
	Theme = Theme,
	Themes = Theme.Presets,
	Icons = Icons,
	Config = Config,
	KeybindsChanged = Signal.new(),
	_gui = nil,
	_tooltip = nil,
	_notifier = nil,
	_keybindHUD = nil,
	_activeKeySystem = nil,
	_keybinds = {},
	_windows = {},
}

Nyx._notifier = Notification.new(Nyx)

function Nyx:_EnsureGui()
	if self._gui and self._gui.Parent then
		return self._gui
	end
	local gui = Env.MountGui("NyxUI_Root")
	self._gui = gui
	self.Janitor:Add(gui)
	self.Janitor:Add(gui.Destroying:Connect(function()
		self:Destroy()
	end))
	return gui
end

function Nyx:_EnsureTooltip()
	if self._tooltip and self._tooltip.Frame and self._tooltip.Frame.Parent then
		return self._tooltip
	end
	local gui = self:_EnsureGui()
	local frame = Creator.New("Frame", {
		Name = "NyxTooltip",
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 80,
		Parent = gui,
	})
	Theme.Bind(frame, "BackgroundColor3", "WindowBg")
	Creator.Corner(frame, 7)
	Creator.SpecularStroke(frame, 1, 0.5, 0.88, "Border")
	Creator.Padding(frame, 0, 9, 0, 9)

	local textLbl = Creator.Label({
		Text = "",
		TextSize = 11,
		Weight = "Medium",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 81,
		Parent = frame,
	})

	local owner = nil
	local controller = { _epoch = 0, Frame = frame }
	function controller:Show(text, trigger)
		owner = trigger
		textLbl.Text = text
		local loc = UserInputService:GetMouseLocation()
		local guiOrigin = gui.AbsolutePosition
		local vp = Env.GetViewportSize()
		local relX = loc.X - guiOrigin.X
		local relY = loc.Y - guiOrigin.Y
		local posX = math.clamp(relX + 12, 8, math.max(8, vp.X - 180))
		local posY = math.clamp(relY - 30, 8, math.max(8, vp.Y - 34))
		frame.Position = UDim2.fromOffset(posX, posY)
		frame.Visible = true
	end
	function controller:Hide(trigger)
		if trigger == nil or owner == trigger then
			frame.Visible = false
			owner = nil
		end
	end

	self.Janitor:Add(frame)
	self._tooltip = controller
	self._tooltipFrame = frame
	return controller
end

function Nyx:_HideTooltip()
	if self._tooltip then
		self._tooltip._epoch = (self._tooltip._epoch or 0) + 1
		self._tooltip:Hide(nil)
	elseif self._tooltipFrame then
		self._tooltipFrame.Visible = false
	end
end

function Nyx:_AttachTooltip(trigger, text, janitor)
	if type(text) == "string" and #text > 0 then
		Creator.AttachTooltip(trigger, text, self:_EnsureTooltip(), janitor)
	end
end

function Nyx:_PlayIntro(title, iconName, onDone)
	local gui = self:_EnsureGui()
	local overlay = Creator.New("Frame", {
		Name = "NyxIntro",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 250,
		Parent = gui,
	})
	local pillWrapper = Creator.New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(140, 48),
		BackgroundTransparency = 1,
		ZIndex = 251,
		Parent = overlay,
	})
	local pill = Creator.New("Frame", {
		Size = UDim2.fromOffset(0, 48),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 252,
		Parent = pillWrapper,
	})
	Theme.Bind(pill, "BackgroundColor3", "WindowBg")
	Creator.Corner(pill, 24)
	Creator.SpecularStroke(pill, 1, 0.45, 0.85, "Border")
	Creator.SyncSize(pillWrapper, pill)
	Creator.Padding(pill, 0, 20, 0, 16)
	Creator.List(pill, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	local scale = Creator.New("UIScale", { Scale = 0.85, Parent = pillWrapper })
	Creator.Icon(iconName or "sparkles", {
		Size = 20,
		ColorToken = "Accent",
		LayoutOrder = 1,
		ZIndex = 252,
		Parent = pill,
	})
	Creator.Label({
		Text = title or "Nyx UI",
		TextSize = 16,
		Weight = "Bold",
		ColorToken = "Text",
		Size = UDim2.fromOffset(0, 48),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 252,
		Parent = pill,
	})

	Creator.Tween(overlay, Creator.Tweens.Fast, { BackgroundTransparency = 0.5 })
	Creator.Tween(scale, Creator.Tweens.Spring, { Scale = 1 })

	task.delay(0.55, function()
		if overlay.Parent then
			Creator.Tween(overlay, Creator.Tweens.Fast, { BackgroundTransparency = 1 })
			local out = Creator.Tween(scale, Creator.Tweens.Fast, { Scale = 0.9 })
			out.Completed:Once(function()
				if overlay.Parent then
					overlay:Destroy()
				end
				onDone()
			end)
		else
			onDone()
		end
	end)
end

function Nyx:_OpenSearchPalette(window)
	SearchPalette(self, window)
end

function Nyx:_BuildSettingsTab(window, cfg)
	return ConfigTabBuilder(self, window, cfg)
end

function Nyx:ShowKeySystem(keyCfg, onUnlocked, onClosed)
	if self._activeKeySystem and self._activeKeySystem.Destroy then
		self._activeKeySystem.Destroy()
		self._activeKeySystem = nil
	end
	local cfg = type(keyCfg) == "table" and table.clone(keyCfg) or {}
	local handle
	handle = KeySystemOverlay(self, cfg, function()
		if self._activeKeySystem == handle then
			self._activeKeySystem = nil
		end
		if type(onUnlocked) == "function" then
			onUnlocked()
		end
	end, function()
		if self._activeKeySystem == handle then
			self._activeKeySystem = nil
		end
		if type(onClosed) == "function" then
			onClosed()
		end
	end)
	self._activeKeySystem = handle
	return handle
end

function Nyx:CreateWindow(config)
	config = config or {}
	local win = Window.new(self, config)
	table.insert(self._windows, win)

	if type(config.KeySystem) == "table" and config.KeySystem.Enabled then
		win.Root.Visible = false
		local ksCfg = table.clone(config.KeySystem)
		if ksCfg.Icon == nil then
			ksCfg.Icon = win.Icon
		end
		self:ShowKeySystem(ksCfg, function()
			if win.Destroyed then
				return
			end
			if config.Intro == true then
				self:_PlayIntro(win.Title, win.Icon, function()
					if not win.Destroyed then
						win:_ShowWithEntrance()
					end
				end)
			else
				win:_ShowWithEntrance()
			end
		end, function()
			if not win.Destroyed then
				win:Destroy(true)
			end
		end)
	end

	return win
end
Nyx.MakeWindow = Nyx.CreateWindow

function Nyx:Notify(config)
	return self._notifier:Push(config)
end
Nyx.MakeNotification = Nyx.Notify

function Nyx:Dialog(config)
	return DialogOverlay(self, config)
end

function Nyx:_NotifyKeybindChanged()
	self.KeybindsChanged:Fire()
end

function Nyx:_RegisterKeybind(entry)
	table.insert(self._keybinds, entry)
	self:_NotifyKeybindChanged()
	return function()
		local idx = table.find(self._keybinds, entry)
		if idx then
			table.remove(self._keybinds, idx)
			self:_NotifyKeybindChanged()
		end
	end
end

function Nyx:CreateKeybindHUD(config)
	if self._keybindHUD then
		self._keybindHUD:Destroy()
		self._keybindHUD = nil
	end
	local hud = KeybindHUD(self, config)
	self._keybindHUD = hud
	return hud
end

function Nyx:GetKeybindHUD()
	if not self._keybindHUD then
		self._keybindHUD = KeybindHUD(self, { Visible = false })
	end
	return self._keybindHUD
end

function Nyx:CreateWatermark(config)
	return WatermarkOverlay(self, config)
end

function Nyx:Init()
	return Config.LoadAutoLoad(self.Flags)
end

function Nyx:Destroy()
	if self._activeKeySystem and self._activeKeySystem.Destroy then
		self._activeKeySystem.Destroy()
		self._activeKeySystem = nil
	end
	Spring.DestroyAll()
	self.Janitor:Destroy()
	table.clear(self._windows)
	table.clear(self._keybinds)
	table.clear(self.Flags)
	self._gui = nil
	self._tooltip = nil
	self._keybindHUD = nil
end

return Nyx
