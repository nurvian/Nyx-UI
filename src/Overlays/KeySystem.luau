local Env = __require("Core/Env")
local Janitor = __require("Core/Janitor")
local Theme = __require("Core/Theme")
local Icons = __require("Core/Icons")
local Creator = __require("Core/Creator")

local Lighting = game:GetService("Lighting")
local RunService = Env.Services.RunService
local UserInputService = Env.Services.UserInputService

local renderCounter = 0

local function cloneCharacterSafe(char)
	if typeof(char) ~= "Instance" then
		return nil
	end
	local prevArch = char.Archivable
	local okSet = pcall(function()
		char.Archivable = true
	end)
	if not okSet then
		return nil
	end
	local okClone, cloned = pcall(function()
		return char:Clone()
	end)
	pcall(function()
		char.Archivable = prevArch
	end)
	if not okClone or typeof(cloned) ~= "Instance" then
		return nil
	end

	for _, desc in ipairs(cloned:GetDescendants()) do
		if desc:IsA("LuaSourceContainer")
			or desc:IsA("Sound")
			or desc:IsA("BillboardGui")
			or desc:IsA("SurfaceGui")
			or desc:IsA("Highlight")
			or desc:IsA("ParticleEmitter")
			or desc:IsA("ForceField")
		then
			desc:Destroy()
		elseif desc:IsA("Humanoid") then
			pcall(function()
				desc.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				desc.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			end)
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
		end
	end
	return cloned
end

local function normalizeProviders(keyCfg)
	if type(keyCfg.Providers) == "table" and #keyCfg.Providers > 0 then
		return keyCfg.Providers
	end
	if type(keyCfg.Link) == "string" and #keyCfg.Link > 0 then
		return {
			{
				Title = keyCfg.LinkTitle or "Get Access Key",
				Desc = keyCfg.LinkDesc or "Copy checkpoint URL to clipboard",
				Link = keyCfg.Link,
				Image = keyCfg.LinkImage,
			},
		}
	end
	return {}
end

return function(Nyx, keyCfg, onUnlocked, onClosed)
	keyCfg = keyCfg or {}
	local folder = keyCfg.Folder or "NyxUI_Keys"
	local saveFile = folder .. "/_key.txt"
	local saveKeyEnabled = keyCfg.SaveKey ~= false
	local use3D = (keyCfg.Style or "3D") ~= "2D"
	local useBlur = keyCfg.Blur ~= false
	local targetBlurSize = math.clamp(tonumber(keyCfg.BlurSize) or 4, 2, 16)
	local providers = normalizeProviders(keyCfg)
	local hasProviders = #providers > 0
	local showGetKey = hasProviders or type(keyCfg.OnGetKey) == "function"

	local function runVerify(candidate)
		local trimmed = tostring(candidate or ""):gsub("^%s*(.-)%s*$", "%1")
		if #trimmed == 0 then
			return false, "Please enter a key first."
		end
		local fn = keyCfg.OnVerify or keyCfg.Verify
		if type(fn) == "function" then
			local ok, valid, msg = pcall(fn, trimmed)
			if not ok then
				return false, "Verification error: " .. tostring(valid)
			end
			if valid == true then
				return true, type(msg) == "string" and msg or "Access granted."
			end
			return false, type(msg) == "string" and msg or "Invalid key. Please try again."
		end
		if type(keyCfg.Keys) == "table" then
			if table.find(keyCfg.Keys, trimmed) ~= nil then
				return true, "Access granted."
			end
			return false, "Invalid key. Please try again."
		end
		return false, "No key verifier configured."
	end

	local function persistKey(k)
		pcall(function()
			if not Env.IsFolder(folder) then
				Env.MakeFolder(folder)
			end
			Env.WriteFile(saveFile, k)
		end)
	end

	local function clearSavedKey()
		pcall(function()
			if Env.IsFile(saveFile) then
				Env.DeleteFile(saveFile)
			end
		end)
	end

	local jan = Janitor.new()
	Nyx.Janitor:Add(jan)

	local blurEffect
	local renderStepName
	local destroyed = false
	local closing = false

	local function cleanupAll()
		if destroyed then
			return
		end
		destroyed = true
		if renderStepName then
			pcall(function()
				RunService:UnbindFromRenderStep(renderStepName)
			end)
			renderStepName = nil
		end
		if blurEffect and blurEffect.Parent then
			blurEffect:Destroy()
			blurEffect = nil
		end
		jan:Destroy()
	end

	local function finishAndShow(callbackAfter)
		if closing then
			return
		end
		closing = true
		task.spawn(function()
			if blurEffect and blurEffect.Parent then
				Creator.Spring(blurEffect, "FadeOut", { Size = 0 })
			end
			task.wait(0.26)
			cleanupAll()
			if type(callbackAfter) == "function" then
				callbackAfter()
			end
		end)
	end

	local function mountUI()
		if destroyed then
			return
		end
		local guiParent = Env.GetGuiParent()
		local player = Env.GetLocalPlayer()
		local isCompact = Env.IsCompactViewport()
		if isCompact then
			use3D = false
		end

		if useBlur then
			blurEffect = Creator.New("BlurEffect", {
				Name = "_NyxKeyBlur",
				Size = 0,
				Parent = Lighting,
			})
			jan:Add(blurEffect)
			Creator.Spring(blurEffect, "FadeIn", { Size = targetBlurSize })
		end

		local leftParent, rightParent, leftCard, rightCard, leftCanvas, rightCanvas
		local leftScale, rightScale, backdrop2D
		local partLeft, partRight
		local leftContainer, rightContainer

		if use3D then
			local rigFolder = Creator.New("Folder", {
				Name = "_NyxKey3D_Rig",
				Parent = workspace,
			})
			jan:Add(rigFolder)

			partLeft = Creator.New("Part", {
				Name = "_NyxKeyPanelLeft",
				Anchored = true,
				CanCollide = false,
				CanQuery = true,
				CanTouch = false,
				CastShadow = false,
				Transparency = 1,
				Size = Vector3.new(3.6, 3.6, 0.05),
				Parent = rigFolder,
			})
			partRight = Creator.New("Part", {
				Name = "_NyxKeyPanelRight",
				Anchored = true,
				CanCollide = false,
				CanQuery = true,
				CanTouch = false,
				CastShadow = false,
				Transparency = 1,
				Size = Vector3.new(2.9, 3.6, 0.05),
				Parent = rigFolder,
			})
			jan:Add(partLeft)
			jan:Add(partRight)

			local guiLeft = Creator.New("SurfaceGui", {
				Name = "NyxKey3D_Left",
				Adornee = partLeft,
				Face = Enum.NormalId.Front,
				LightInfluence = 0,
				AlwaysOnTop = false,
				Active = true,
				ResetOnSpawn = false,
				SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
				CanvasSize = Vector2.new(440, 440),
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Parent = guiParent,
			})
			local guiRight = Creator.New("SurfaceGui", {
				Name = "NyxKey3D_Right",
				Adornee = partRight,
				Face = Enum.NormalId.Front,
				LightInfluence = 0,
				AlwaysOnTop = false,
				Active = true,
				ResetOnSpawn = false,
				SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
				CanvasSize = Vector2.new(360, 440),
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Parent = guiParent,
			})
			Env.ProtectGui(guiLeft)
			Env.ProtectGui(guiRight)
			jan:Add(guiLeft)
			jan:Add(guiRight)

			leftContainer = Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(424, 424),
				BackgroundTransparency = 1,
				Parent = guiLeft,
			})
			rightContainer = Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(344, 424),
				BackgroundTransparency = 1,
				Parent = guiRight,
			})
			leftParent = leftContainer
			rightParent = rightContainer
		else
			local flatGui = Env.MountGui("NyxKeyBackdrop")
			jan:Add(flatGui)
			backdrop2D = Creator.New("Frame", {
				Name = "Backdrop2D",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = true,
				ZIndex = 160,
				Parent = flatGui,
			})
			Creator.Spring(backdrop2D, "FadeIn", { BackgroundTransparency = 0.42 })

			local holder = Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(isCompact and 360 or 710, isCompact and 360 or 380),
				BackgroundTransparency = 1,
				ZIndex = 161,
				Parent = backdrop2D,
			})
			Creator.List(holder, 14, isCompact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

			leftContainer = Creator.New("Frame", {
				Size = UDim2.fromOffset(isCompact and 350 or 380, isCompact and 320 or 370),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				ZIndex = 162,
				Parent = holder,
			})
			rightContainer = Creator.New("Frame", {
				Size = UDim2.fromOffset(isCompact and 350 or 310, isCompact and 220 or 370),
				BackgroundTransparency = 1,
				Visible = not isCompact or #providers > 0,
				LayoutOrder = 2,
				ZIndex = 162,
				Parent = holder,
			})
			leftParent = leftContainer
			rightParent = rightContainer
		end

		leftScale = Creator.New("UIScale", { Scale = 0.86, Parent = leftParent })
		rightScale = Creator.New("UIScale", { Scale = 0.86, Parent = rightParent })

		leftCanvas = Creator.New("Frame", {
			Name = "LeftCanvas",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 6, 1, 6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = leftParent,
		})
		leftCard = Creator.New("Frame", {
			Name = "KeyAuthCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -6, 1, -6),
			BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 10,
			Parent = leftCanvas,
		})
		Theme.Bind(leftCard, "BackgroundColor3", "WindowBg")
		Creator.Corner(leftCard, 15)
		Creator.SpecularStroke(leftCard, 1, 0.44, 0.88, "Border")
		Creator.AmbientGlow(leftCard, "Accent")

		rightCanvas = Creator.New("Frame", {
			Name = "RightCanvas",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 6, 1, 6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = rightParent,
		})
		rightCard = Creator.New("Frame", {
			Name = "KeySideCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -6, 1, -6),
			BackgroundTransparency = Theme.GetSurfaceAlpha("Window"),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 10,
			Parent = rightCanvas,
		})
		Theme.Bind(rightCard, "BackgroundColor3", "WindowBg")
		Creator.Corner(rightCard, 15)
		Creator.SpecularStroke(rightCard, 1, 0.44, 0.88, "Border")
		Creator.AmbientGlow(rightCard, "Accent")

		-- ==================== PANEL 1: KEY AUTH UI ====================
		local leftInner = Creator.New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 12,
			Parent = leftCard,
		})
		Creator.Padding(leftInner, 22, 22, 20, 22)

		local closeBtn = Creator.New("TextButton", {
			Name = "KeyCloseBtn",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(30, 30),
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = leftInner,
		})
		Theme.Bind(closeBtn, "BackgroundColor3", "ElementBg")
		Creator.Corner(closeBtn, 8)
		Creator.SpecularStroke(closeBtn, 1, 0.68, 0.92, "Border")
		local closeIco = Creator.Icon("x", {
			Size = 14,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "TextMuted",
			ZIndex = 21,
			Parent = closeBtn,
		})
		jan:Add(closeBtn.MouseEnter:Connect(function()
			Creator.Spring(closeBtn, "Snappy", { BackgroundColor3 = Theme.Get("Danger"), BackgroundTransparency = 0.72 })
			Creator.Tween(closeIco, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("Danger") })
		end))
		jan:Add(closeBtn.MouseLeave:Connect(function()
			Creator.Spring(closeBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementBg"), BackgroundTransparency = 0.28 })
			Creator.Tween(closeIco, Creator.Tweens.Fast, { ImageColor3 = Theme.Get("TextMuted") })
		end))

		-- Header with Frameless Brand Logo
		local headerRow = Creator.New("Frame", {
			Size = UDim2.new(1, -38, 0, 44),
			BackgroundTransparency = 1,
			ZIndex = 13,
			Parent = leftInner,
		})
		Creator.List(headerRow, 12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

		local brandIconInput = keyCfg.Icon or "key-round"
		local isAssetLogo = Icons.IsAsset(brandIconInput)
		local logoImg = Creator.Icon(brandIconInput, {
			Size = isAssetLogo and 32 or 22,
			ImageColor3 = (not isAssetLogo) and nil or Color3.fromRGB(255, 255, 255),
			ColorToken = (not isAssetLogo) and "Accent" or nil,
			LayoutOrder = 1,
			ZIndex = 14,
			Parent = headerRow,
		})
		if isAssetLogo then
			logoImg.ScaleType = Enum.ScaleType.Crop
			Creator.Corner(logoImg, 16)
		end

		local titleCol = Creator.New("Frame", {
			Size = UDim2.new(1, -46, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ZIndex = 13,
			Parent = headerRow,
		})
		Creator.List(titleCol, 2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

		Creator.Label({
			Text = keyCfg.Title or "Nyx Access",
			TextSize = 18,
			Weight = "Bold",
			ColorToken = "Text",
			Size = UDim2.new(1, 0, 0, 22),
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			ZIndex = 14,
			Parent = titleCol,
		})
		Creator.Label({
			Text = keyCfg.Subtitle or "Enter your access key to continue.",
			TextSize = 12,
			Weight = "Medium",
			ColorToken = "TextMuted",
			Size = UDim2.new(1, 0, 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 2,
			ZIndex = 14,
			Parent = titleCol,
		})

		local headDivider = Creator.New("Frame", {
			Position = UDim2.fromOffset(0, 56),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			ZIndex = 13,
			Parent = leftInner,
		})
		Theme.Bind(headDivider, "BackgroundColor3", "Divider")

		local formArea = Creator.New("Frame", {
			Position = UDim2.fromOffset(0, 72),
			Size = UDim2.new(1, 0, 1, -72),
			BackgroundTransparency = 1,
			ZIndex = 13,
			Parent = leftInner,
		})

		Creator.Label({
			Text = "ACCESS KEY",
			TextSize = 10,
			Weight = "Bold",
			ColorToken = "TextDim",
			Position = UDim2.fromOffset(2, 0),
			Size = UDim2.new(1, 0, 0, 14),
			ZIndex = 14,
			Parent = formArea,
		})

		local boxWrap = Creator.New("Frame", {
			Name = "KeyInputBox",
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ZIndex = 14,
			Parent = formArea,
		})
		Theme.Bind(boxWrap, "BackgroundColor3", "InputBg")
		Creator.Corner(boxWrap, 9)
		Creator.Padding(boxWrap, 0, 12, 0, 12)
		local boxStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = 0.62,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = boxWrap,
		})
		Theme.Bind(boxStroke, "Color", "Border")

		Creator.Icon("key-round", {
			Size = 15,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			ColorToken = "TextDim",
			ZIndex = 15,
			Parent = boxWrap,
		})

		local keyInput = Creator.New("TextBox", {
			Name = "KeyInput",
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -24, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = keyCfg.Placeholder or "Paste your key here...",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			ZIndex = 15,
			Parent = boxWrap,
		})
		Creator.ApplyFont(keyInput, "Medium")
		Theme.Bind(keyInput, "TextColor3", "Text")
		Theme.Bind(keyInput, "PlaceholderColor3", "TextDim")

		jan:Add(keyInput.Focused:Connect(function()
			Theme.Bind(boxStroke, "Color", "Accent", true)
			Creator.Spring(boxStroke, "Snappy", { Color = Theme.Get("Accent"), Transparency = 0.15 })
		end))
		jan:Add(keyInput.FocusLost:Connect(function()
			Theme.Bind(boxStroke, "Color", "Border", true)
			Creator.Spring(boxStroke, "Snappy", { Color = Theme.Get("Border"), Transparency = 0.62 })
		end))

		-- Remember Key Checkbox (auto-verify only)
		local saveRow = Creator.New("TextButton", {
			Name = "SaveKeyToggle",
			Text = "",
			AutoButtonColor = false,
			Position = UDim2.fromOffset(0, 74),
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = formArea,
		})
		local checkBox = Creator.New("Frame", {
			Name = "Checkbox",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = saveKeyEnabled and 0 or 0.1,
			BorderSizePixel = 0,
			ZIndex = 15,
			Parent = saveRow,
		})
		Theme.Bind(checkBox, "BackgroundColor3", saveKeyEnabled and "Accent" or "InputBg")
		Creator.Corner(checkBox, 5)
		local checkStroke = Creator.New("UIStroke", {
			Thickness = 1,
			Transparency = saveKeyEnabled and 0.15 or 0.62,
			Parent = checkBox,
		})
		Theme.Bind(checkStroke, "Color", saveKeyEnabled and "Accent" or "Border")
		local checkMark = Creator.Icon("check", {
			Size = 12,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ColorToken = "AccentText",
			ImageTransparency = saveKeyEnabled and 0 or 1,
			ZIndex = 16,
			Parent = checkBox,
		})
		Creator.Label({
			Text = "Remember key for auto-verify",
			TextSize = 12,
			Weight = "Medium",
			ColorToken = "TextMuted",
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -26, 1, 0),
			ZIndex = 15,
			Parent = saveRow,
		})

		local function refreshCheckbox()
			Theme.Bind(checkBox, "BackgroundColor3", saveKeyEnabled and "Accent" or "InputBg", true)
			Theme.Bind(checkStroke, "Color", saveKeyEnabled and "Accent" or "Border", true)
			Creator.Spring(checkBox, "Snappy", {
				BackgroundColor3 = Theme.Get(saveKeyEnabled and "Accent" or "InputBg"),
				BackgroundTransparency = saveKeyEnabled and 0 or 0.1,
			})
			Creator.Spring(checkStroke, "Snappy", {
				Color = Theme.Get(saveKeyEnabled and "Accent" or "Border"),
				Transparency = saveKeyEnabled and 0.15 or 0.62,
			})
			Creator.Spring(checkMark, "Snappy", { ImageTransparency = saveKeyEnabled and 0 or 1 })
		end

		jan:Add(saveRow.MouseButton1Click:Connect(function()
			saveKeyEnabled = not saveKeyEnabled
			refreshCheckbox()
		end))

		-- Status Notice
		local statusLbl = Creator.Label({
			Name = "StatusLabel",
			Text = "",
			TextSize = 12,
			Weight = "SemiBold",
			ColorToken = "TextMuted",
			Position = UDim2.fromOffset(2, 112),
			Size = UDim2.new(1, -4, 0, 32),
			TextWrapped = true,
			Visible = false,
			ZIndex = 14,
			Parent = formArea,
		})

		local function setStatus(msg, token)
			if not msg or msg == "" then
				statusLbl.Visible = false
				return
			end
			Theme.Bind(statusLbl, "TextColor3", token or "TextMuted", true)
			statusLbl.TextColor3 = Theme.Get(token or "TextMuted")
			statusLbl.Text = msg
			statusLbl.Visible = true
		end

		-- Bottom Action Buttons
		local actionsWrap = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, showGetKey and 86 or 42),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = formArea,
		})
		Creator.List(actionsWrap, 8, Enum.FillDirection.Vertical)

		local verifyBtn = Creator.New("TextButton", {
			Name = "VerifyBtn",
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 15,
			Parent = actionsWrap,
		})
		Theme.Bind(verifyBtn, "BackgroundColor3", "Accent")
		Creator.Corner(verifyBtn, 9)
		Creator.List(verifyBtn, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local verifyScale = Creator.New("UIScale", { Scale = 1, Parent = verifyBtn })
		local verifyIcon = Creator.Icon("shield-check", {
			Size = 15,
			ColorToken = "AccentText",
			LayoutOrder = 1,
			ZIndex = 16,
			Parent = verifyBtn,
		})
		local verifyLabel = Creator.Label({
			Text = "Verify Key",
			TextSize = 13,
			Weight = "Bold",
			ColorToken = "AccentText",
			Size = UDim2.fromOffset(0, 40),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 16,
			Parent = verifyBtn,
		})

		jan:Add(verifyBtn.MouseEnter:Connect(function()
			Creator.Spring(verifyBtn, "Snappy", { BackgroundColor3 = Theme.Get("AccentHover") })
		end))
		jan:Add(verifyBtn.MouseLeave:Connect(function()
			Creator.Spring(verifyBtn, "Snappy", { BackgroundColor3 = Theme.Get("Accent") })
			Creator.Spring(verifyScale, "Snappy", { Scale = 1 })
		end))
		jan:Add(verifyBtn.MouseButton1Down:Connect(function()
			Creator.Spring(verifyScale, "Snappy", { Scale = 0.98 })
		end))
		jan:Add(verifyBtn.MouseButton1Up:Connect(function()
			Creator.Spring(verifyScale, "DockPop", { Scale = 1 })
		end))

		local getKeyBtn = Creator.New("TextButton", {
			Name = "GetKeyBtn",
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 0.16,
			BorderSizePixel = 0,
			Visible = showGetKey,
			LayoutOrder = 2,
			ZIndex = 15,
			Parent = actionsWrap,
		})
		Theme.Bind(getKeyBtn, "BackgroundColor3", "ElementBg")
		Creator.Corner(getKeyBtn, 9)
		Creator.SpecularStroke(getKeyBtn, 1, 0.65, 0.92, "Border")
		Creator.List(getKeyBtn, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local getKeyScale = Creator.New("UIScale", { Scale = 1, Parent = getKeyBtn })
		Creator.Icon("link", {
			Size = 14,
			ColorToken = "TextMuted",
			LayoutOrder = 1,
			ZIndex = 16,
			Parent = getKeyBtn,
		})
		Creator.Label({
			Text = #providers > 0 and "Get Key Providers" or "Get Key",
			TextSize = 12,
			Weight = "SemiBold",
			ColorToken = "Text",
			Size = UDim2.fromOffset(0, 36),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 16,
			Parent = getKeyBtn,
		})

		jan:Add(getKeyBtn.MouseEnter:Connect(function()
			Creator.Spring(getKeyBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementHover") })
		end))
		jan:Add(getKeyBtn.MouseLeave:Connect(function()
			Creator.Spring(getKeyBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementBg") })
			Creator.Spring(getKeyScale, "Snappy", { Scale = 1 })
		end))
		jan:Add(getKeyBtn.MouseButton1Down:Connect(function()
			Creator.Spring(getKeyScale, "Snappy", { Scale = 0.98 })
		end))
		jan:Add(getKeyBtn.MouseButton1Up:Connect(function()
			Creator.Spring(getKeyScale, "DockPop", { Scale = 1 })
		end))

		-- ==================== PANEL 2: CHARACTER HERO + PROVIDER CARDS ====================
		local rightInner = Creator.New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 12,
			Parent = rightCard,
		})
		Creator.Padding(rightInner, 18, 18, 18, 18)

		local activeSideTab = "Profile"

		local segTrack, segPill, tabProfileLbl, tabGetKeyLbl
		if hasProviders then
			segTrack = Creator.New("Frame", {
				Name = "SideTabTrack",
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				ZIndex = 14,
				Parent = rightInner,
			})
			Theme.Bind(segTrack, "BackgroundColor3", "InputBg")
			Creator.Corner(segTrack, 8)
			local stStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.75, Parent = segTrack })
			Theme.Bind(stStroke, "Color", "Border")
			Creator.Padding(segTrack, 3, 3, 3, 3)

			local segInner = Creator.New("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 15,
				Parent = segTrack,
			})

			segPill = Creator.New("Frame", {
				Name = "ActiveTabPill",
				Size = UDim2.fromScale(0.5, 1),
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 15,
				Parent = segInner,
			})
			Theme.Bind(segPill, "BackgroundColor3", "AccentSoft")
			Creator.Corner(segPill, 6)
			local spStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = segPill })
			Theme.Bind(spStroke, "Color", "Accent")

			local tabProfileBtn = Creator.New("TextButton", {
				Name = "TabProfile",
				Text = "",
				AutoButtonColor = false,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(0.5, 1),
				BackgroundTransparency = 1,
				ZIndex = 16,
				Parent = segInner,
			})
			tabProfileLbl = Creator.Label({
				Text = "Profile",
				TextSize = 11,
				Weight = "Bold",
				ColorToken = "Text",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 17,
				Parent = tabProfileBtn,
			})

			local tabGetKeyBtn = Creator.New("TextButton", {
				Name = "TabGetKey",
				Text = "",
				AutoButtonColor = false,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(0.5, 1),
				BackgroundTransparency = 1,
				ZIndex = 16,
				Parent = segInner,
			})
			tabGetKeyLbl = Creator.Label({
				Text = "Get Key",
				TextSize = 11,
				Weight = "Medium",
				ColorToken = "TextMuted",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 17,
				Parent = tabGetKeyBtn,
			})
		else
			local topHead = Creator.New("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				ZIndex = 14,
				Parent = rightInner,
			})
			Creator.List(topHead, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
			Creator.Icon("user", { Size = 14, ColorToken = "Accent", LayoutOrder = 1, ZIndex = 15, Parent = topHead })
			Creator.Label({
				Text = "Verified User",
				TextSize = 13,
				Weight = "Bold",
				ColorToken = "Text",
				Size = UDim2.new(1, -24, 1, 0),
				LayoutOrder = 2,
				ZIndex = 15,
				Parent = topHead,
			})
		end

		local pageTopOffset = hasProviders and 44 or 34

		-- Page A: User Character 3D Hero
		local profilePage = Creator.New("Frame", {
			Name = "ProfilePage",
			Position = UDim2.fromOffset(0, pageTopOffset),
			Size = UDim2.new(1, 0, 1, -pageTopOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = true,
			ZIndex = 13,
			Parent = rightInner,
		})

		local charStage = Creator.New("Frame", {
			Name = "CharacterStage",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 1, -64),
			BackgroundTransparency = 0.14,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 14,
			Parent = profilePage,
		})
		Theme.Bind(charStage, "BackgroundColor3", "InputBg")
		Creator.Corner(charStage, 12)
		Creator.SpecularStroke(charStage, 1, 0.58, 0.90, "Border")
		Creator.AmbientGlow(charStage, "Accent")

		local avatarFallback = Creator.New("ImageLabel", {
			Name = "AvatarFallback",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.88, 0.88),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = player and ("rbxthumb://type=Avatar&id=" .. tostring(player.UserId) .. "&w=420&h=420") or "",
			ZIndex = 15,
			Parent = charStage,
		})

		local charViewport = Creator.New("ViewportFrame", {
			Name = "CharacterViewport",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(225, 232, 246),
			LightColor = Color3.fromRGB(255, 250, 245),
			LightDirection = Vector3.new(-0.5, -0.7, -0.6),
			Visible = false,
			ZIndex = 16,
			Parent = charStage,
		})
		local vpWorld = Creator.New("WorldModel", {
			Parent = charViewport,
		})
		local vpCam = Creator.New("Camera", {
			FieldOfView = 32,
			Parent = charViewport,
		})
		charViewport.CurrentCamera = vpCam

		local baseCamCF = CFrame.new()
		local lookFocus = Vector3.zero
		local camRadius = 4.2
		local camHeightDelta = 0.25

		local function loadCharacterRig(char)
			if destroyed then
				return
			end
			for _, old in ipairs(vpWorld:GetChildren()) do
				old:Destroy()
			end
			local cloned = cloneCharacterSafe(char)
			if not cloned then
				charViewport.Visible = false
				avatarFallback.Visible = true
				return
			end
			cloned.Parent = vpWorld
			local okBox, boxCF, boxSize = pcall(function()
				return cloned:GetBoundingBox()
			end)
			if not okBox or not boxCF or boxSize.Y <= 0.1 then
				cloned:Destroy()
				charViewport.Visible = false
				avatarFallback.Visible = true
				return
			end
			local hrp = cloned:FindFirstChild("HumanoidRootPart") or cloned.PrimaryPart
			local frontVec = hrp and hrp.CFrame.LookVector or Vector3.new(0, 0, -1)
			local flatFront = Vector3.new(frontVec.X, 0, frontVec.Z)
			if flatFront.Magnitude < 0.05 then
				flatFront = Vector3.new(0, 0, -1)
			else
				flatFront = flatFront.Unit
			end
			local halfFov = math.rad(vpCam.FieldOfView * 0.5)
			local tanHalf = math.tan(halfFov)
			local distY = (boxSize.Y * 0.58) / tanHalf
			local distX = (boxSize.X * 0.68) / (tanHalf * 1.05)
			camRadius = math.max(distY, distX, 4.5)
			lookFocus = Vector3.new(boxCF.Position.X, boxCF.Position.Y + boxSize.Y * 0.05, boxCF.Position.Z)
			camHeightDelta = boxSize.Y * 0.04
			local heroDir = (CFrame.Angles(0, math.rad(10), 0) * flatFront).Unit
			baseCamCF = CFrame.lookAt(lookFocus + heroDir * camRadius + Vector3.new(0, camHeightDelta, 0), lookFocus)
			vpCam.CFrame = baseCamCF
			charViewport.Visible = true
			avatarFallback.Visible = false
		end

		if player then
			if player.Character then
				loadCharacterRig(player.Character)
			end
			jan:Add(player.CharacterAdded:Connect(function(newChar)
				task.wait(0.35)
				loadCharacterRig(newChar)
			end))
		end

		-- User Identity Footer under Character
		local idFooter = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
			ZIndex = 14,
			Parent = profilePage,
		})
		Theme.Bind(idFooter, "BackgroundColor3", "ElementBg")
		Creator.Corner(idFooter, 10)
		Creator.Padding(idFooter, 8, 12, 8, 12)
		local idStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.80, Parent = idFooter })
		Theme.Bind(idStroke, "Color", "Border")

		Creator.Label({
			Text = player and player.DisplayName or "Player",
			TextSize = 14,
			Weight = "Bold",
			ColorToken = "Text",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, -78, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = idFooter,
		})
		Creator.Label({
			Text = player and ("@" .. player.Name) or "@guest",
			TextSize = 11,
			Weight = "Medium",
			ColorToken = "TextMuted",
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, -78, 0, 15),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = idFooter,
		})

		local stateBadge = Creator.New("Frame", {
			Name = "StateBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 15,
			Parent = idFooter,
		})
		Theme.Bind(stateBadge, "BackgroundColor3", "InputBg")
		Creator.Corner(stateBadge, 6)
		Creator.Padding(stateBadge, 0, 8, 0, 8)
		Creator.List(stateBadge, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local stateDot = Creator.New("Frame", {
			Size = UDim2.fromOffset(6, 6),
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 16,
			Parent = stateBadge,
		})
		Theme.Bind(stateDot, "BackgroundColor3", "Warning")
		Creator.Corner(stateDot, 3)
		local stateLbl = Creator.Label({
			Text = "Locked",
			TextSize = 10,
			Weight = "Bold",
			ColorToken = "TextMuted",
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 16,
			Parent = stateBadge,
		})

		-- Page B: Get Key Provider Cards
		local providersPage = Creator.New("Frame", {
			Name = "ProvidersPage",
			Position = UDim2.fromOffset(0, pageTopOffset),
			Size = UDim2.new(1, 0, 1, -pageTopOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 13,
			Parent = rightInner,
		})

		local provScroll = Creator.New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ZIndex = 14,
			Parent = providersPage,
		})
		Theme.Bind(provScroll, "ScrollBarImageColor3", "Divider")
		Creator.Padding(provScroll, 2, 4, 4, 2)
		Creator.List(provScroll, 8, Enum.FillDirection.Vertical)

		for idx, prov in ipairs(providers) do
			local pTitle = tostring(prov.Title or prov.Name or ("Provider " .. idx))
			local pDesc = tostring(prov.Desc or prov.Subtitle or prov.Link or "")
			local pImg = prov.Image or prov.Icon
			local hasImg = type(pImg) == "string" and pImg ~= ""

			local cardBtn = Creator.New("TextButton", {
				Name = "ProviderCard_" .. tostring(idx),
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(1, 0, 0, 62),
				BackgroundTransparency = 0.22,
				BorderSizePixel = 0,
				LayoutOrder = idx,
				ZIndex = 15,
				Parent = provScroll,
			})
			Theme.Bind(cardBtn, "BackgroundColor3", "ElementBg")
			Creator.Corner(cardBtn, 10)
			Creator.Padding(cardBtn, 10, 12, 10, 10)
			local cStroke = Creator.New("UIStroke", { Thickness = 1, Transparency = 0.78, Parent = cardBtn })
			Theme.Bind(cStroke, "Color", "Border")

			local textLeftX = 0
			if hasImg then
				local isAsset = Icons.IsAsset(pImg)
				local imgHolder = Creator.New("Frame", {
					Name = "ProviderMedia",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.fromOffset(42, 42),
					BackgroundTransparency = isAsset and 0.1 or 0.2,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 16,
					Parent = cardBtn,
				})
				Theme.Bind(imgHolder, "BackgroundColor3", isAsset and "InputBg" or "AccentSoft")
				Creator.Corner(imgHolder, 8)
				local imgView = Creator.Icon(pImg, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = isAsset and UDim2.fromScale(1, 1) or UDim2.fromOffset(20, 20),
					ImageColor3 = isAsset and Color3.fromRGB(255, 255, 255) or nil,
					ColorToken = (not isAsset) and "Accent" or nil,
					ZIndex = 17,
					Parent = imgHolder,
				})
				if isAsset then
					imgView.ScaleType = Enum.ScaleType.Crop
					Creator.Corner(imgView, 8)
				end
				textLeftX = 52
			end

			local textWrap = Creator.New("Frame", {
				Position = UDim2.fromOffset(textLeftX, 0),
				Size = UDim2.new(1, -(textLeftX + 62), 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 16,
				Parent = cardBtn,
			})
			Creator.List(textWrap, 2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
			Creator.Label({
				Text = pTitle,
				TextSize = 13,
				Weight = "Bold",
				ColorToken = "Text",
				Size = UDim2.new(1, 0, 0, 17),
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 1,
				ZIndex = 17,
				Parent = textWrap,
			})
			Creator.Label({
				Text = pDesc,
				TextSize = 11,
				Weight = "Medium",
				ColorToken = "TextMuted",
				Size = UDim2.new(1, 0, 0, 14),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Visible = pDesc ~= "",
				LayoutOrder = 2,
				ZIndex = 17,
				Parent = textWrap,
			})

			local actionBadge = Creator.New("Frame", {
				Name = "ActionBadge",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(52, 24),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 16,
				Parent = cardBtn,
			})
			Theme.Bind(actionBadge, "BackgroundColor3", "AccentSoft")
			Creator.Corner(actionBadge, 6)
			local badgeLbl = Creator.Label({
				Text = "Copy",
				TextSize = 11,
				Weight = "SemiBold",
				ColorToken = "Accent",
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 17,
				Parent = actionBadge,
			})

			jan:Add(cardBtn.MouseEnter:Connect(function()
				Creator.Spring(cardBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementHover") })
				Creator.Spring(cStroke, "Snappy", { Transparency = 0.52 })
			end))
			jan:Add(cardBtn.MouseLeave:Connect(function()
				Creator.Spring(cardBtn, "Snappy", { BackgroundColor3 = Theme.Get("ElementBg") })
				Creator.Spring(cStroke, "Snappy", { Transparency = 0.78 })
			end))
			jan:Add(cardBtn.MouseButton1Click:Connect(function()
				if type(prov.Callback) == "function" then
					task.spawn(prov.Callback, prov)
				end
				if type(prov.Link) == "string" and #prov.Link > 0 then
					Env.CopyToClipboard(prov.Link)
					setStatus("Copied link for " .. pTitle .. " to clipboard.", "Success")
					Nyx:Notify({
						Title = pTitle,
						Content = "Key link copied to clipboard.",
						Type = "Info",
						Duration = 3,
					})
				end
				badgeLbl.Text = "Copied"
				Theme.Bind(badgeLbl, "TextColor3", "Success", true)
				badgeLbl.TextColor3 = Theme.Get("Success")
				task.delay(1.8, function()
					if not destroyed and badgeLbl.Parent then
						badgeLbl.Text = "Copy"
						Theme.Bind(badgeLbl, "TextColor3", "Accent", true)
						badgeLbl.TextColor3 = Theme.Get("Accent")
					end
				end)
			end))
		end

		local tabPulse = 0
		local function switchSideTab(targetTab)
			if not hasProviders then
				return
			end
			activeSideTab = targetTab
			tabPulse = 1
			local toProviders = (targetTab == "Providers")
			if segPill then
				Creator.Spring(segPill, "Pill", { Position = UDim2.fromScale(toProviders and 0.5 or 0, 0) })
			end
			if tabProfileLbl and tabGetKeyLbl then
				Theme.Bind(tabProfileLbl, "TextColor3", toProviders and "TextMuted" or "Text", true)
				Theme.Bind(tabGetKeyLbl, "TextColor3", toProviders and "Text" or "TextMuted", true)
				Creator.ApplyFont(tabProfileLbl, toProviders and "Medium" or "Bold")
				Creator.ApplyFont(tabGetKeyLbl, toProviders and "Bold" or "Medium")
				Creator.Spring(tabProfileLbl, "Snappy", { TextColor3 = Theme.Get(toProviders and "TextMuted" or "Text") })
				Creator.Spring(tabGetKeyLbl, "Snappy", { TextColor3 = Theme.Get(toProviders and "Text" or "TextMuted") })
			end
			if toProviders then
				profilePage.Visible = false
				Creator.SpringSnap(providersPage, { Position = UDim2.fromOffset(18, pageTopOffset) })
				providersPage.Visible = true
				Creator.Spring(providersPage, "MacOpen", { Position = UDim2.fromOffset(0, pageTopOffset) })
			else
				providersPage.Visible = false
				Creator.SpringSnap(profilePage, { Position = UDim2.fromOffset(-18, pageTopOffset) })
				profilePage.Visible = true
				Creator.Spring(profilePage, "MacOpen", { Position = UDim2.fromOffset(0, pageTopOffset) })
			end
		end

		if hasProviders and segTrack then
			local segButtons = segTrack:GetDescendants()
			for _, obj in ipairs(segButtons) do
				if obj:IsA("TextButton") and obj.Name == "TabProfile" then
					jan:Add(obj.MouseButton1Click:Connect(function()
						switchSideTab("Profile")
					end))
				elseif obj:IsA("TextButton") and obj.Name == "TabGetKey" then
					jan:Add(obj.MouseButton1Click:Connect(function()
						switchSideTab("Providers")
					end))
				end
			end
		end

		-- ==================== ANIMATION & 3D PARALLAX ====================
		Creator.Spring(leftScale, "MacOpen", { Scale = 1 })
		task.delay(0.12, function()
			if not destroyed and not closing then
				Creator.Spring(rightScale, "MacOpen", { Scale = 1 })
			end
		end)

		local enterProgress = 0
		local p2Progress = 0
		local p2Open = false
		local shakeStrength = 0
		local mx, my = 0, 0
		local unlockSlide = 0

		task.delay(0.12, function()
			if not destroyed then
				p2Open = true
			end
		end)

		if use3D then
			renderCounter += 1
			renderStepName = "NyxKey3D_" .. tostring(renderCounter)
			RunService:BindToRenderStep(renderStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
				local cam = workspace.CurrentCamera
				if destroyed or not cam or not partLeft.Parent then
					return
				end
				local clampedDt = math.clamp(dt, 0.0001, 0.05)
				local vp = Env.GetViewportSize()
				local loc = UserInputService:GetMouseLocation()
				local targetMx = math.clamp((loc.X / math.max(1, vp.X) - 0.5) * 2, -1, 1)
				local targetMy = math.clamp((loc.Y / math.max(1, vp.Y) - 0.5) * 2, -1, 1)
				local lerpAlpha = 1 - math.exp(-10 * clampedDt)
				mx += (targetMx - mx) * lerpAlpha
				my += (targetMy - my) * lerpAlpha

				enterProgress += (1 - enterProgress) * (1 - math.exp(-9 * clampedDt))
				local p2Target = closing and 0 or (p2Open and 1 or 0)
				local p2Speed = closing and 12 or 8.5
				p2Progress += (p2Target - p2Progress) * (1 - math.exp(-p2Speed * clampedDt))

				if closing then
					unlockSlide += (1 - unlockSlide) * (1 - math.exp(-9 * clampedDt))
				end
				shakeStrength = shakeStrength * math.exp(-14 * clampedDt)
				tabPulse = tabPulse * math.exp(-11 * clampedDt)

				local baseDepth = 5.2
				local depth = baseDepth + (1 - enterProgress) * 1.4 + unlockSlide * 2.2
				local visH = 2 * depth * math.tan(math.rad(cam.FieldOfView * 0.5))
				local aspect = vp.X / math.max(1, vp.Y)
				local visW = visH * aspect
				local hStuds = math.min(visH * 0.64, visW * 0.43)
				local wLeft = hStuds
				local wRight = hStuds * (360 / 440)
				local gap = hStuds * 0.09

				partLeft.Size = Vector3.new(wLeft, hStuds, 0.05)
				partRight.Size = Vector3.new(wRight, hStuds, 0.05)

				local shakeX = math.sin(os.clock() * 44) * shakeStrength * 0.14
				local camCF = cam.CFrame
				local faceCam = camCF.Rotation * CFrame.Angles(0, math.pi, 0)
				local pitchOffset = (1 - enterProgress) * math.rad(-4)

				local baseLeftX = -(wRight * 0.5 + gap * 0.5)
				local leftOffsetX = baseLeftX * p2Progress + shakeX
				local leftPos = (camCF * CFrame.new(leftOffsetX, 0, -depth)).Position
				local leftRot = faceCam * CFrame.Angles(math.rad(-my * 2.8) + pitchOffset, math.rad(12 + mx * 3.8), 0)
				partLeft.CFrame = CFrame.new(leftPos) * leftRot

				local rightTargetX = (wLeft * 0.5 + gap * 0.5)
				local rightStartX = leftOffsetX + 0.1
				local rightOffsetX = rightStartX + (rightTargetX - rightStartX) * p2Progress
				local rightDepth = depth + (1 - p2Progress) * 0.45 - tabPulse * 0.12
				local rightPos = (camCF * CFrame.new(rightOffsetX, 0, -rightDepth)).Position
				local rightRot = faceCam * CFrame.Angles(math.rad(-my * 2.8) + pitchOffset, math.rad(-14 + mx * 3.8 + (1 - p2Progress) * 14), 0)
				partRight.CFrame = CFrame.new(rightPos) * rightRot

				if charViewport.Visible and activeSideTab == "Profile" then
					local rotAngle = math.rad(-mx * 11)
					local yawMat = CFrame.new(lookFocus) * CFrame.Angles(0, rotAngle, 0) * CFrame.new(-lookFocus)
					vpCam.CFrame = yawMat * baseCamCF
				end
			end)
		end

		-- ==================== BUTTON HANDLERS ====================
		local unlocked = false
		local verifying = false

		local function triggerExit(afterFn)
			Creator.Spring(leftScale, "MacClose", { Scale = 0.01 })
			Creator.Spring(rightScale, "MacClose", { Scale = 0.01 })
			if backdrop2D then
				Creator.Spring(backdrop2D, "FadeOut", { BackgroundTransparency = 1 })
			end
			finishAndShow(afterFn)
		end

		jan:Add(closeBtn.MouseButton1Click:Connect(function()
			if unlocked or verifying then
				return
			end
			triggerExit(function()
				if type(keyCfg.OnClose) == "function" then
					task.spawn(keyCfg.OnClose)
				end
				if type(onClosed) == "function" then
					onClosed()
				end
			end)
		end))

		jan:Add(getKeyBtn.MouseButton1Click:Connect(function()
			if type(keyCfg.OnGetKey) == "function" then
				task.spawn(keyCfg.OnGetKey)
			end
			if hasProviders then
				switchSideTab("Providers")
				if #providers == 1 and type(providers[1].Link) == "string" and #providers[1].Link > 0 then
					Env.CopyToClipboard(providers[1].Link)
					setStatus("Copied key link to clipboard.", "Success")
					Nyx:Notify({ Title = "Key Link", Content = "Link copied to clipboard.", Type = "Info", Duration = 3 })
				end
			else
				setStatus("No provider links configured.", "Warning")
			end
		end))

		local function handleVerify()
			if unlocked or verifying or closing then
				return
			end
			verifying = true
			verifyLabel.Text = "Verifying..."
			verifyIcon.Visible = false
			setStatus("Checking access key...", "Accent")

			local candidate = keyInput.Text
			task.spawn(function()
				local ok, msg = runVerify(candidate)
				verifying = false
				if destroyed or closing then
					return
				end
				if ok then
					unlocked = true
					local trimmed = tostring(candidate or ""):gsub("^%s*(.-)%s*$", "%1")
					if saveKeyEnabled then
						persistKey(trimmed)
					else
						clearSavedKey()
					end
					verifyLabel.Text = "Unlocked"
					verifyIcon.Visible = true
					Theme.Bind(verifyBtn, "BackgroundColor3", "Success", true)
					Creator.Spring(verifyBtn, "Snappy", { BackgroundColor3 = Theme.Get("Success") })
					Theme.Bind(stateDot, "BackgroundColor3", "Success", true)
					stateDot.BackgroundColor3 = Theme.Get("Success")
					stateLbl.Text = "Verified"
					Theme.Bind(stateLbl, "TextColor3", "Success", true)
					stateLbl.TextColor3 = Theme.Get("Success")
					setStatus(msg or "Access granted.", "Success")
					task.wait(0.24)
					triggerExit(onUnlocked)
				else
					verifyLabel.Text = "Verify Key"
					verifyIcon.Visible = true
					shakeStrength = 1
					Theme.Bind(boxStroke, "Color", "Danger", true)
					Creator.Spring(boxStroke, "Snappy", { Color = Theme.Get("Danger"), Transparency = 0.15 })
					setStatus(msg or "Invalid key. Please try again.", "Danger")
				end
			end)
		end

		jan:Add(verifyBtn.MouseButton1Click:Connect(handleVerify))
		jan:Add(keyInput.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				handleVerify()
			end
		end))
	end

	-- Auto-verify saved key strictly when SaveKey is enabled and file exists
	if keyCfg.SaveKey == true and Env.IsFile(saveFile) then
		local saved = Env.ReadFile(saveFile)
		task.spawn(function()
			local ok = runVerify(saved)
			if ok then
				cleanupAll()
				if type(onUnlocked) == "function" then
					onUnlocked()
				end
			else
				clearSavedKey()
				mountUI()
			end
		end)
	else
		mountUI()
	end

	return {
		Destroy = cleanupAll,
	}
end
