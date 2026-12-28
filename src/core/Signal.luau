local Signal = {}
Signal.__index = Signal

function Signal.new(name)
	return setmetatable({
		_Name = name,
		_Handlers = {},
		_NextId = 0,
	}, Signal)
end

function Signal:Connect(callback)
	assert(typeof(callback) == "function", "Signal callback must be a function")
	self._NextId += 1
	local id = self._NextId
	local connection = {
		Connected = true,
	}
	function connection:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		self._Signal._Handlers[self._Id] = nil
	end
	connection._Signal = self
	connection._Id = id
	connection._Callback = callback
	self._Handlers[id] = connection
	return connection
end

function Signal:Once(callback)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

function Signal:Fire(...)
	local firstKey, firstConn = next(self._Handlers)
	if firstKey == nil then
		return
	end
	if next(self._Handlers, firstKey) == nil then
		if firstConn.Connected then
			local ok, err = pcall(firstConn._Callback, ...)
			if not ok then
				warn(
					"[FlintUI] Signal '" .. tostring(self._Name or "anonymous") .. "' handler failed: " .. tostring(err)
				)
			end
		end
		return
	end
	local snapshot = {}
	for _, connection in self._Handlers do
		if connection.Connected then
			snapshot[#snapshot + 1] = connection
		end
	end
	for _, connection in snapshot do
		if connection.Connected then
			local ok, err = pcall(connection._Callback, ...)
			if not ok then
				warn(
					"[FlintUI] Signal '" .. tostring(self._Name or "anonymous") .. "' handler failed: " .. tostring(err)
				)
			end
		end
	end
end

function Signal:Wait()
	local thread = coroutine.running()
	local connection
	connection = self:Connect(function(...)
		if connection then
			connection:Disconnect()
		end
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	for _, connection in self._Handlers do
		connection.Connected = false
	end
	table.clear(self._Handlers)
end

return Signal
