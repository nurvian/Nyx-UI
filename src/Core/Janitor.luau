local Janitor = {}
Janitor.__index = Janitor

local function cleanupItem(item, methodName)
	local itemType = typeof(item)
	if methodName then
		if itemType == "table" or itemType == "Instance" then
			local fn = item[methodName]
			if type(fn) == "function" then
				pcall(fn, item)
			end
		end
		return
	end

	if itemType == "RBXScriptConnection" then
		if item.Connected then
			pcall(function()
				item:Disconnect()
			end)
		end
	elseif itemType == "Instance" then
		pcall(function()
			item:Destroy()
		end)
	elseif itemType == "thread" then
		pcall(task.cancel, item)
	elseif itemType == "function" then
		pcall(item)
	elseif itemType == "table" then
		if type(item.Destroy) == "function" then
			pcall(item.Destroy, item)
		elseif type(item.Disconnect) == "function" then
			pcall(item.Disconnect, item)
		elseif type(item.Clean) == "function" then
			pcall(item.Clean, item)
		end
	end
end

function Janitor.new()
	return setmetatable({
		_items = {},
		_cleaning = false,
	}, Janitor)
end

function Janitor:Add(item, methodName)
	if item == nil then
		return item
	end
	table.insert(self._items, {
		Item = item,
		Method = methodName,
	})
	return item
end

function Janitor:Remove(item)
	for i = #self._items, 1, -1 do
		if self._items[i].Item == item then
			table.remove(self._items, i)
		end
	end
end

function Janitor:Clean()
	if self._cleaning then
		return
	end
	self._cleaning = true
	for i = #self._items, 1, -1 do
		local entry = self._items[i]
		self._items[i] = nil
		cleanupItem(entry.Item, entry.Method)
	end
	self._cleaning = false
end

function Janitor:Destroy()
	self:Clean()
end

return Janitor
