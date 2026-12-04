--[[ Census — name log of monsters / items / worms / events / shouts
     Phase 1 extraction. Pure data + record helpers; no Heartbeat ownership.
]]
local Census = {}
Census.__index = Census

local DEFAULT_LIMITS = {
	monsters = 400,
	items = 500,
	worms = 500,
	events = 60,
	shouts = 60,
}

function Census.new(limits)
	limits = limits or {}
	local self = setmetatable({
		monsters = {},
		items = {},
		worms = {},
		events = {},
		shouts = {},
		nMonsters = 0,
		nItems = 0,
		nWorms = 0,
		limits = {
			monsters = limits.monsters or DEFAULT_LIMITS.monsters,
			items = limits.items or DEFAULT_LIMITS.items,
			worms = limits.worms or DEFAULT_LIMITS.worms,
			events = limits.events or DEFAULT_LIMITS.events,
			shouts = limits.shouts or DEFAULT_LIMITS.shouts,
		},
		_seen = setmetatable({}, { __mode = "k" }),
	}, Census)
	return self
end

--- Record a humanoid-bearing model name (once per instance).
function Census:recordMonster(inst, isMatched, isBoss)
	if not inst or self._seen[inst] then return end
	if self.nMonsters >= self.limits.monsters then return end
	self._seen[inst] = true
	local key = string.sub(inst.Name, 1, 60)
	local rec = self.monsters[key]
	if not rec then
		rec = { n = 0, matched = false, boss = false }
		self.monsters[key] = rec
		self.nMonsters += 1
	end
	rec.n += 1
	if isMatched then rec.matched = true end
	if isBoss then rec.boss = true end
end

--- Record collectible by numeric id from Collect remote args.
function Census:recordItem(id, name)
	if id == nil then return end
	if self.items[id] then
		self.items[id].n += 1
		return
	end
	if self.nItems >= self.limits.items then return end
	self.items[id] = { name = string.sub(tostring(name or "?"), 1, 60), n = 1 }
	self.nItems += 1
end

function Census:recordWorm(id, name)
	if id == nil or self.worms[id] ~= nil then return end
	if self.nWorms >= self.limits.worms then return end
	self.worms[id] = string.sub(tostring(name or "?"), 1, 60)
	self.nWorms += 1
end

function Census:recordEvent(name, state)
	if #self.events >= self.limits.events then return end
	table.insert(self.events, { name = name, state = state, t = os.time() })
end

function Census:recordShout(msg)
	if #self.shouts >= self.limits.shouts then return end
	table.insert(self.shouts, { msg = string.sub(tostring(msg), 1, 200), t = os.time() })
end

function Census:unmatchedCount()
	local n = 0
	for _, rec in pairs(self.monsters) do
		if not rec.matched then n += 1 end
	end
	return n
end

--- Export payload for NAME LOG (without writing file).
function Census:exportTable(extra)
	local out = {
		monsters = {},
		unmatchedMonsters = {},
		items = {},
		worms = {},
		events = self.events,
		shouts = self.shouts,
	}
	if extra then
		for k, v in pairs(extra) do out[k] = v end
	end
	for name, rec in pairs(self.monsters) do
		out.monsters[name] = { seen = rec.n, matched = rec.matched, boss = rec.boss }
		if not rec.matched then table.insert(out.unmatchedMonsters, name) end
	end
	table.sort(out.unmatchedMonsters)
	for id, rec in pairs(self.items) do
		out.items[tostring(id)] = { name = rec.name, seen = rec.n }
	end
	for id, nm in pairs(self.worms) do
		out.worms[tostring(id)] = nm
	end
	return out
end

return Census
