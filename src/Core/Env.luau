local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local StatsService = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local Env = {
	Services = {
		Players = Players,
		UserInputService = UserInputService,
		TweenService = TweenService,
		RunService = RunService,
		HttpService = HttpService,
		GuiService = GuiService,
		Stats = StatsService,
		Workspace = Workspace,
	},
	IsStudio = RunService:IsStudio(),
}

local function resolveGlobal(name)
	local ok, val = pcall(function()
		local envTable = getfenv and getfenv(0) or _G
		if envTable and envTable[name] ~= nil then
			return envTable[name]
		end
		return _G[name]
	end)
	if ok then
		return val
	end
	return nil
end

function Env.GetLocalPlayer()
	local plr = Players.LocalPlayer
	if not plr and Env.IsStudio then
		plr = Players:GetPlayers()[1]
	end
	return plr
end

function Env.GetGuiParent()
	if Env.IsStudio then
		local player = Env.GetLocalPlayer()
		if player then
			local pGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 5)
			if pGui then
				return pGui
			end
		end
		return game:GetService("StarterGui")
	end

	local gethuiFn = resolveGlobal("gethui")
	if type(gethuiFn) == "function" then
		local ok, target = pcall(gethuiFn)
		if ok and typeof(target) == "Instance" then
			return target
		end
	end

	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		return coreGui
	end

	local player = Env.GetLocalPlayer()
	return player and player:WaitForChild("PlayerGui", 5)
end

function Env.ProtectGui(gui)
	if Env.IsStudio or typeof(gui) ~= "Instance" then
		return
	end
	local synTable = resolveGlobal("syn")
	if type(synTable) == "table" and type(synTable.protect_gui) == "function" then
		pcall(synTable.protect_gui, gui)
	end
end

function Env.MountGui(name)
	local parent = Env.GetGuiParent()
	if parent then
		for _, child in ipairs(parent:GetChildren()) do
			if child:IsA("ScreenGui") and child.Name == name then
				pcall(function()
					child:Destroy()
				end)
			end
		end
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 100
	pcall(function()
		screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)

	Env.ProtectGui(screenGui)
	screenGui.Parent = parent
	return screenGui
end

function Env.IsTouchDevice()
	local ok, preferred = pcall(function()
		return UserInputService.PreferredInput
	end)
	if ok and preferred ~= nil then
		local okEnum, touchEnum = pcall(function()
			return Enum.PreferredInput.Touch
		end)
		if okEnum and preferred == touchEnum then
			return true
		end
		local okKbEnum, kbEnum = pcall(function()
			return Enum.PreferredInput.KeyboardAndMouse
		end)
		if okKbEnum and preferred == kbEnum then
			return false
		end
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function Env.GetViewportSize()
	local cam = Workspace.CurrentCamera
	if cam and cam.ViewportSize.X >= 100 and cam.ViewportSize.Y >= 100 then
		return cam.ViewportSize
	end
	return Vector2.new(1280, 720)
end

function Env.IsCompactViewport()
	local vp = Env.GetViewportSize()
	return Env.IsTouchDevice() or vp.X < 760 or vp.Y < 500
end

function Env.OnInputOrViewportChanged(janitor, callback)
	pcall(function()
		janitor:Add(UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(callback))
	end)

	local camConn
	local function bindCamera()
		if camConn then
			camConn:Disconnect()
			camConn = nil
		end
		local cam = Workspace.CurrentCamera
		if cam then
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(callback)
			janitor:Add(camConn)
		end
	end
	bindCamera()
	janitor:Add(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		bindCamera()
		callback()
	end))
end

local KEY_LABEL_ALIASES = {
	RightControl = "RCtrl",
	LeftControl = "LCtrl",
	RightShift = "RShift",
	LeftShift = "LShift",
	RightAlt = "RAlt",
	LeftAlt = "LAlt",
	MouseButton1 = "MB1",
	MouseButton2 = "MB2",
	MouseButton3 = "MB3",
	Backspace = "Bksp",
	Return = "Enter",
	Escape = "Esc",
	Space = "Space",
	Unknown = "None",
}

function Env.GetKeyLabel(key)
	if key == nil then
		return "None"
	end
	local name = typeof(key) == "EnumItem" and key.Name or tostring(key)
	if KEY_LABEL_ALIASES[name] then
		return KEY_LABEL_ALIASES[name]
	end
	if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
		local ok, str = pcall(function()
			return UserInputService:GetStringForKeyCode(key)
		end)
		if ok and type(str) == "string" and #str > 0 and #str <= 4 and not str:match("^%s+$") then
			return str:upper()
		end
	end
	return name
end

-- Virtual Filesystem Fallback (for Roblox Studio or sandboxed environments)
local virtualFolders = {}
local virtualFiles = {}

local fsIsFolder = resolveGlobal("isfolder")
local fsMakeFolder = resolveGlobal("makefolder")
local fsIsFile = resolveGlobal("isfile")
local fsReadFile = resolveGlobal("readfile")
local fsWriteFile = resolveGlobal("writefile")
local fsListFiles = resolveGlobal("listfiles")
local fsDelFile = resolveGlobal("delfile")

Env.HasRealFS = not Env.IsStudio
	and type(fsIsFolder) == "function"
	and type(fsMakeFolder) == "function"
	and type(fsIsFile) == "function"
	and type(fsReadFile) == "function"
	and type(fsWriteFile) == "function"
	and type(fsListFiles) == "function"
	and type(fsDelFile) == "function"

local function normPath(p)
	return (tostring(p):gsub("\\", "/"):gsub("/+", "/"):gsub("/$", ""))
end

function Env.IsFolder(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok, res = pcall(fsIsFolder, p)
		if ok then
			return res == true
		end
	end
	return virtualFolders[p] == true
end

function Env.MakeFolder(path)
	local p = normPath(path)
	if Env.HasRealFS then
		pcall(fsMakeFolder, p)
	end
	virtualFolders[p] = true
end

function Env.IsFile(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok, res = pcall(fsIsFile, p)
		if ok then
			return res == true
		end
	end
	return virtualFiles[p] ~= nil
end

function Env.ReadFile(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok, res = pcall(fsReadFile, p)
		if ok and type(res) == "string" then
			return res
		end
	end
	return virtualFiles[p]
end

function Env.WriteFile(path, content)
	local p = normPath(path)
	local str = tostring(content)
	if Env.HasRealFS then
		local ok = pcall(fsWriteFile, p, str)
		if ok then
			return true
		end
	end
	virtualFiles[p] = str
	return true
end

function Env.DeleteFile(path)
	local p = normPath(path)
	if Env.HasRealFS then
		local ok = pcall(fsDelFile, p)
		if ok then
			return true
		end
	end
	virtualFiles[p] = nil
	return true
end

function Env.ListFiles(folder)
	local dir = normPath(folder)
	if Env.HasRealFS then
		local ok, list = pcall(fsListFiles, dir)
		if ok and type(list) == "table" then
			return list
		end
	end
	local out = {}
	local prefix = dir .. "/"
	for path in pairs(virtualFiles) do
		if path:sub(1, #prefix) == prefix then
			table.insert(out, path)
		end
	end
	table.sort(out)
	return out
end

function Env.CopyToClipboard(text)
	local fn = resolveGlobal("setclipboard") or resolveGlobal("toclipboard")
	if type(fn) == "function" then
		local ok = pcall(fn, tostring(text))
		return ok
	end
	return false
end

function Env.HttpGet(url)
	if Env.IsStudio then
		return nil
	end
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" then
		return body
	end
	local req = resolveGlobal("request") or resolveGlobal("http_request")
	if type(req) == "function" then
		local okReq, res = pcall(req, { Url = url, Method = "GET" })
		if okReq and type(res) == "table" and type(res.Body) == "string" then
			return res.Body
		end
	end
	return nil
end

function Env.LoadLuaString(code)
	local loader = resolveGlobal("loadstring")
	if type(loader) ~= "function" then
		return nil
	end
	local ok, fn = pcall(loader, code)
	if ok and type(fn) == "function" then
		return fn
	end
	return nil
end

return Env
