--[[ Maid — connection and deferred-work cleanup for ANT-EVO Phase 1
     Give connections, functions, threads, or nested Maids.
     DoCleaning / Destroy is idempotent and safe to call multiple times.
]]
local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ _tasks = {}, _cleaning = false }, Maid)
end

function Maid:Give(task)
	if task == nil then return task end
	if self._cleaning then
		-- Already cleaning: dispose immediately
		self:_dispose(task)
		return task
	end
	table.insert(self._tasks, task)
	return task
end

function Maid:GiveConnect(signal, callback)
	local conn = signal:Connect(callback)
	self:Give(conn)
	return conn
end

function Maid:_dispose(task)
	local t = typeof(task)
	if t == "RBXScriptConnection" then
		pcall(function() task:Disconnect() end)
	elseif t == "thread" then
		pcall(function() task.cancel(task) end)
	elseif t == "Instance" then
		pcall(function() task:Destroy() end)
	elseif t == "table" and type(task.Destroy) == "function" then
		pcall(function() task:Destroy() end)
	elseif t == "table" and type(task.DoCleaning) == "function" then
		pcall(function() task:DoCleaning() end)
	elseif type(task) == "function" then
		pcall(task)
	end
end

function Maid:DoCleaning()
	if self._cleaning then return end
	self._cleaning = true
	local tasks = self._tasks
	self._tasks = {}
	for i = #tasks, 1, -1 do
		self:_dispose(tasks[i])
		tasks[i] = nil
	end
	self._cleaning = false
end

Maid.Destroy = Maid.DoCleaning

function Maid:IsCleaning()
	return self._cleaning
end

return Maid
