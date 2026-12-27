local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_listeners = {},
	}, Signal)
end

function Signal:Connect(callback)
	assert(type(callback) == "function", "[NyxUI.Signal] Callback must be a function")
	local entry = {
		Callback = callback,
		Connected = true,
	}
	table.insert(self._listeners, entry)

	local connection = { Connected = true }
	function connection.Disconnect()
		if not connection.Connected then
			return
		end
		connection.Connected = false
		entry.Connected = false
		local idx = table.find(self._listeners, entry)
		if idx then
			table.remove(self._listeners, idx)
		end
	end
	connection.Destroy = connection.Disconnect

	return connection
end

function Signal:Once(callback)
	local conn
	conn = self:Connect(function(...)
		if conn then
			conn:Disconnect()
		end
		callback(...)
	end)
	return conn
end

function Signal:Fire(...)
	if #self._listeners == 0 then
		return
	end
	local snapshot = table.clone(self._listeners)
	for _, entry in ipairs(snapshot) do
		if entry.Connected then
			task.spawn(entry.Callback, ...)
		end
	end
end

function Signal:Destroy()
	for _, entry in ipairs(self._listeners) do
		entry.Connected = false
	end
	table.clear(self._listeners)
end

return Signal
