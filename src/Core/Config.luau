local Env = __require("Core/Env")

local HttpService = Env.Services.HttpService

local Config = {
	Folder = "NyxUI_Configs",
}

function Config.SetFolder(folderName)
	if type(folderName) == "string" and #folderName > 0 then
		Config.Folder = folderName
	end
end

local function ensureFolder()
	if not Env.IsFolder(Config.Folder) then
		Env.MakeFolder(Config.Folder)
	end
end

local function encodeValue(val)
	local t = typeof(val)
	if t == "Color3" then
		return {
			__type = "Color3",
			r = math.round(val.R * 255),
			g = math.round(val.G * 255),
			b = math.round(val.B * 255),
		}
	elseif t == "EnumItem" then
		if val.EnumType == Enum.KeyCode then
			return { __type = "KeyCode", name = val.Name }
		elseif val.EnumType == Enum.UserInputType then
			return { __type = "UserInputType", name = val.Name }
		end
		return tostring(val)
	elseif t == "table" then
		local out = {}
		for k, v in pairs(val) do
			out[k] = encodeValue(v)
		end
		return out
	elseif t == "boolean" or t == "number" or t == "string" then
		return val
	end
	return nil
end

local function decodeValue(val)
	if type(val) == "table" then
		if val.__type == "Color3" then
			return Color3.fromRGB(val.r or 255, val.g or 255, val.b or 255)
		elseif val.__type == "KeyCode" then
			local ok, enumItem = pcall(function()
				return Enum.KeyCode[val.name]
			end)
			if ok and enumItem then
				return enumItem
			end
			return Enum.KeyCode.Unknown
		elseif val.__type == "UserInputType" then
			local ok, enumItem = pcall(function()
				return Enum.UserInputType[val.name]
			end)
			if ok and enumItem then
				return enumItem
			end
		else
			local out = {}
			for k, v in pairs(val) do
				out[k] = decodeValue(v)
			end
			return out
		end
	end
	return val
end

function Config.Serialize(flags)
	local data = {}
	for flagName, element in pairs(flags) do
		if type(element) == "table" and element.Save ~= false and type(element.Get) == "function" then
			local val = element:Get()
			if val ~= nil then
				data[flagName] = encodeValue(val)
			end
		end
	end
	return HttpService:JSONEncode(data)
end

function Config.Deserialize(jsonStr, flags)
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(jsonStr)
	end)
	if not ok or type(decoded) ~= "table" then
		return false, "Invalid JSON format"
	end

	local applied = 0
	for flagName, rawVal in pairs(decoded) do
		local element = flags[flagName]
		if element and type(element.Set) == "function" then
			local value = decodeValue(rawVal)
			pcall(function()
				element:Set(value)
			end)
			applied += 1
		end
	end
	return true, applied
end

function Config.Save(name, flags)
	if type(name) ~= "string" or #name == 0 then
		return false, "Config name is empty"
	end
	ensureFolder()
	local json = Config.Serialize(flags)
	local ok = Env.WriteFile(Config.Folder .. "/" .. name .. ".json", json)
	return ok, json
end

function Config.Load(name, flags)
	if type(name) ~= "string" or #name == 0 then
		return false, "Config name is empty"
	end
	local path = Config.Folder .. "/" .. name .. ".json"
	if not Env.IsFile(path) then
		return false, "Config file not found"
	end
	local content = Env.ReadFile(path)
	if not content then
		return false, "Failed to read config"
	end
	return Config.Deserialize(content, flags)
end

function Config.Delete(name)
	if type(name) ~= "string" or #name == 0 then
		return false
	end
	local path = Config.Folder .. "/" .. name .. ".json"
	if Env.IsFile(path) then
		return Env.DeleteFile(path)
	end
	return false
end

local B64_ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_DEC = {}
for i = 1, #B64_ALPHA do
	B64_DEC[B64_ALPHA:sub(i, i)] = i - 1
end

local function encodeBase64(data)
	local out = {}
	local n = #data
	for i = 1, n, 3 do
		local a = data:byte(i)
		local b = (i + 1 <= n) and data:byte(i + 1) or 0
		local c = (i + 2 <= n) and data:byte(i + 2) or 0
		local v = bit32.bor(bit32.lshift(a, 16), bit32.lshift(b, 8), c)
		local p1 = bit32.band(bit32.rshift(v, 18), 63) + 1
		local p2 = bit32.band(bit32.rshift(v, 12), 63) + 1
		local p3 = bit32.band(bit32.rshift(v, 6), 63) + 1
		local p4 = bit32.band(v, 63) + 1
		table.insert(out, B64_ALPHA:sub(p1, p1))
		table.insert(out, B64_ALPHA:sub(p2, p2))
		table.insert(out, (i + 1 <= n) and B64_ALPHA:sub(p3, p3) or "=")
		table.insert(out, (i + 2 <= n) and B64_ALPHA:sub(p4, p4) or "=")
	end
	return table.concat(out)
end

local function decodeBase64(input)
	local cleaned = (tostring(input):gsub("%s+", ""))
	if #cleaned == 0 or (#cleaned % 4) ~= 0 then
		return nil
	end
	local out = {}
	for i = 1, #cleaned, 4 do
		local c1 = B64_DEC[cleaned:sub(i, i)]
		local c2 = B64_DEC[cleaned:sub(i + 1, i + 1)]
		local s3 = cleaned:sub(i + 2, i + 2)
		local s4 = cleaned:sub(i + 3, i + 3)
		local c3 = (s3 == "=") and 0 or B64_DEC[s3]
		local c4 = (s4 == "=") and 0 or B64_DEC[s4]
		if c1 == nil or c2 == nil or c3 == nil or c4 == nil then
			return nil
		end
		local v = bit32.bor(bit32.lshift(c1, 18), bit32.lshift(c2, 12), bit32.lshift(c3, 6), c4)
		table.insert(out, string.char(bit32.band(bit32.rshift(v, 16), 255)))
		if s3 ~= "=" then
			table.insert(out, string.char(bit32.band(bit32.rshift(v, 8), 255)))
		end
		if s4 ~= "=" then
			table.insert(out, string.char(bit32.band(v, 255)))
		end
	end
	return table.concat(out)
end

function Config.List()
	ensureFolder()
	local list = {}
	for _, filePath in ipairs(Env.ListFiles(Config.Folder)) do
		local name = tostring(filePath):match("([^\\/]+)%.json$")
		if name and not name:match("^_autoload") and not name:match("^_key") then
			table.insert(list, name)
		end
	end
	table.sort(list)
	return list
end

function Config.Export(name)
	local path = Config.Folder .. "/" .. name .. ".json"
	if not Env.IsFile(path) then
		return nil
	end
	return Env.ReadFile(path)
end

function Config.ExportCode(nameOrFlags)
	local raw
	if type(nameOrFlags) == "table" then
		raw = Config.Serialize(nameOrFlags)
	elseif type(nameOrFlags) == "string" and #nameOrFlags > 0 then
		raw = Config.Export(nameOrFlags)
	end
	if type(raw) ~= "string" or #raw == 0 then
		return nil
	end
	return "NYX1:" .. encodeBase64(raw)
end

function Config.DecodePayload(payload)
	if type(payload) ~= "string" then
		return false, "Empty payload"
	end
	local trimmed = payload:match("^%s*(.-)%s*$") or ""
	if #trimmed == 0 then
		return false, "Empty payload"
	end
	if trimmed:match("^https?://") then
		trimmed = Env.HttpGet(trimmed) or ""
		if #trimmed == 0 then
			return false, "Failed to fetch URL payload"
		end
	end
	if trimmed:sub(1, 5) == "NYX1:" then
		local decoded = decodeBase64(trimmed:sub(6))
		if not decoded then
			return false, "Corrupted share code"
		end
		trimmed = decoded
	end
	local ok = pcall(function()
		return HttpService:JSONDecode(trimmed)
	end)
	if not ok then
		return false, "Payload is not valid JSON"
	end
	return true, trimmed
end

function Config.Import(name, jsonOrCodeOrUrl)
	if type(name) ~= "string" or #name == 0 then
		return false, "Invalid config name"
	end
	local ok, jsonPayload = Config.DecodePayload(jsonOrCodeOrUrl)
	if not ok then
		return false, jsonPayload
	end
	ensureFolder()
	Env.WriteFile(Config.Folder .. "/" .. name .. ".json", jsonPayload)
	return true
end

function Config.ApplyPayload(payload, flags)
	local ok, jsonPayload = Config.DecodePayload(payload)
	if not ok then
		return false, jsonPayload
	end
	return Config.Deserialize(jsonPayload, flags)
end

local function placeAutoLoadFile(placeId)
	local pid = tonumber(placeId) or game.PlaceId
	return Config.Folder .. "/_autoload_" .. tostring(pid) .. ".txt"
end

function Config.SetAutoLoad(name)
	if type(name) ~= "string" or #name == 0 then
		return false
	end
	ensureFolder()
	return Env.WriteFile(Config.Folder .. "/_autoload.txt", name)
end

function Config.GetAutoLoad()
	local path = Config.Folder .. "/_autoload.txt"
	if Env.IsFile(path) then
		return Env.ReadFile(path)
	end
	return nil
end

function Config.ClearAutoLoad()
	local path = Config.Folder .. "/_autoload.txt"
	if Env.IsFile(path) then
		return Env.DeleteFile(path)
	end
	return false
end

function Config.SetPlaceAutoLoad(name, placeId)
	if type(name) ~= "string" or #name == 0 then
		return false
	end
	ensureFolder()
	return Env.WriteFile(placeAutoLoadFile(placeId), name)
end

function Config.GetPlaceAutoLoad(placeId)
	local path = placeAutoLoadFile(placeId)
	if Env.IsFile(path) then
		return Env.ReadFile(path)
	end
	return nil
end

function Config.ClearPlaceAutoLoad(placeId)
	local path = placeAutoLoadFile(placeId)
	if Env.IsFile(path) then
		return Env.DeleteFile(path)
	end
	return false
end

function Config.LoadAutoLoad(flags)
	local placeTarget = Config.GetPlaceAutoLoad()
	if placeTarget and #placeTarget > 0 then
		local ok, res = Config.Load(placeTarget, flags)
		return ok, res, "Place"
	end
	local target = Config.GetAutoLoad()
	if target and #target > 0 then
		local ok, res = Config.Load(target, flags)
		return ok, res, "Global"
	end
	return false, "No autoload configured"
end

return Config
