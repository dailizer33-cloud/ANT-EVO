--[[ WorldIndex — incremental classification of workspace instances
     Phase 1 extraction. Depends on Classify (or injected matchKeyword).
]]
local WorldIndex = {}
WorldIndex.__index = WorldIndex

local function defaultMatch(name, keywords)
	if not name or not keywords then return false end
	local lower = string.lower(tostring(name))
	for _, key in ipairs(keywords) do
		if string.find(lower, string.lower(tostring(key)), 1, true) then
			return true
		end
	end
	return false
end

--- @param opts {
--    cfg: table (needs Hunt/Boss/Safe/Buff/Worm Keywords),
--    players: Players service,
--    getCharacter: () -> Model?,
--    matchKeyword: (name, kws) -> boolean?,
--    census: Census instance?,
--  }
function WorldIndex.new(opts)
	opts = opts or {}
	local self = setmetatable({
		enemies = {},
		safeZones = {},
		collectibles = {},
		worms = {},
		cfg = opts.cfg or {},
		players = opts.players,
		getCharacter = opts.getCharacter,
		matchKeyword = opts.matchKeyword or defaultMatch,
		census = opts.census,
		_bossCache = setmetatable({}, { __mode = "k" }),
	}, WorldIndex)
	return self
end

function WorldIndex:remove(inst)
	self.enemies[inst] = nil
	self.safeZones[inst] = nil
	self.collectibles[inst] = nil
	self.worms[inst] = nil
end

function WorldIndex:isWormInstance(inst, name)
	local match = self.matchKeyword
	if not match then return false end
	local wormKeys = self.cfg.WormKeywords or { "worm" }
	local parent = inst.Parent
	if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
		return false
	end
	if parent and parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") then
		return false
	end
	if match(name, wormKeys) then return true end
	if parent and parent ~= workspace and match(string.lower(parent.Name), wormKeys) then
		return true
	end
	return false
end

function WorldIndex:candidate(inst)
	if not inst or not inst.Parent then return end
	local char = self.getCharacter and self.getCharacter() or nil
	if char and inst:IsDescendantOf(char) then return end
	local match = self.matchKeyword
	local cfg = self.cfg

	if inst:IsA("Model") then
		if self.players and self.players:GetPlayerFromCharacter(inst) then return end
		local name = string.lower(inst.Name)
		local hum = inst:FindFirstChildOfClass("Humanoid")
		if match(name, cfg.SafeKeywords or {}) then
			self.safeZones[inst] = true
		end
		-- Bosses indexed independently of hunt keywords (MODE: BOSS).
		local isHunt = match(name, cfg.HuntKeywords or {})
		local isBoss = match(name, cfg.BossKeywords or {})
		if hum and (isHunt or isBoss) then
			self.enemies[inst] = true
		end
		if match(name, cfg.BuffKeywords or {}) then
			self.collectibles[inst] = true
		end
		if self:isWormInstance(inst, name) then
			self.worms[inst] = true
		end
		if hum and self.census then
			self.census:recordMonster(inst, isHunt or isBoss, isBoss)
		end
	elseif inst:IsA("BasePart") then
		local name = string.lower(inst.Name)
		if match(name, cfg.SafeKeywords or {}) then
			self.safeZones[inst] = true
		end
		if match(name, cfg.BuffKeywords or {}) then
			self.collectibles[inst] = true
		end
		if self:isWormInstance(inst, name) then
			self.worms[inst] = true
		end
	end
end

function WorldIndex:isBoss(inst)
	if not inst then return false end
	local cached = self._bossCache[inst]
	if cached ~= nil then return cached end
	local v = self.matchKeyword(inst.Name, self.cfg.BossKeywords or {})
	self._bossCache[inst] = v
	return v
end

--- Hook workspace DescendantAdded / Removing + staggered initial scan.
-- @param connect (signal, cb) -> connection  (should register with Maid)
-- @param isRunning () -> boolean
function WorldIndex:bindWorkspace(connect, isRunning)
	connect(workspace.DescendantAdded, function(inst)
		self:candidate(inst)
		if inst.Parent and inst.Parent:IsA("Model") then
			self:candidate(inst.Parent)
		end
	end)
	connect(workspace.DescendantRemoving, function(inst)
		self:remove(inst)
		if inst.Parent and inst.Parent:IsA("Model") then
			self:candidate(inst.Parent)
		end
	end)
	task.spawn(function()
		local n = 0
		for _, inst in ipairs(workspace:GetDescendants()) do
			if isRunning and not isRunning() then return end
			self:candidate(inst)
			n += 1
			if n % 400 == 0 then task.wait() end
		end
	end)
end

return WorldIndex
