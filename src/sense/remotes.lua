--[[ Remotes — resolve + fire helpers for Ant Evolution client remotes
     Phase 1 extraction. Cache lives on an external table (S.remotes).
]]
local Remotes = {}

--- Resolve a path of FindFirstChild segments, with cache.
-- @param segments string[] e.g. { "ReplicatedStorage", "AntRemotes", "Bite" }
-- @param cache table  mutable cache map (key = joined path)
-- @param root Instance? default game
function Remotes.resolve(segments, cache, root)
	cache = cache or {}
	root = root or game
	local key = table.concat(segments, ".")
	local cached = cache[key]
	if cached and cached.Parent then
		return cached
	end
	local node = root
	for _, seg in ipairs(segments) do
		node = node:FindFirstChild(seg)
		if not node then
			return nil
		end
	end
	cache[key] = node
	return node
end

--- Fire or Invoke a remote. Returns ok, resultOrReason.
function Remotes.fire(remote, args)
	if not remote then
		return false, "nil remote"
	end
	args = args or {}
	if remote:IsA("RemoteFunction") then
		return true, remote:InvokeServer(unpack(args))
	end
	remote:FireServer(unpack(args))
	return true, "sent"
end

--- Convenience: resolve AntRemotes.<name>
function Remotes.ant(name, cache)
	return Remotes.resolve({ "ReplicatedStorage", "AntRemotes", name }, cache)
end

--- World position of Model / BasePart
function Remotes.getPosition(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	if inst:IsA("Model") then
		local part = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
		if part then return part.Position end
		local ok, pivot = pcall(function() return inst:GetPivot() end)
		if ok and pivot then return pivot.Position end
	end
	return nil
end

return Remotes
