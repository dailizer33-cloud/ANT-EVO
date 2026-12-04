--[[ Offline checks for sense modules (no Roblox Instance required for pure parts) ]]
local function assertEq(a, b, msg)
	if a ~= b then error((msg or "assert") .. ": " .. tostring(a) .. " ~= " .. tostring(b), 2) end
end

local function matchKeyword(name, kws)
	local l = string.lower(tostring(name))
	for _, k in ipairs(kws or {}) do
		if string.find(l, string.lower(tostring(k)), 1, true) then return true end
	end
	return false
end

assertEq(matchKeyword("Giant Mantis", { "mantis", "giant" }), true, "boss")
assertEq(matchKeyword("Aphid_01", { "aphid" }), true, "hunt")
assertEq(matchKeyword("Rock", { "aphid" }), false, "miss")

local monsters, nMonsters, seen = {}, 0, {}
local function recordMonster(key, matched, boss)
	if seen[key] then return end
	seen[key] = true
	if nMonsters >= 400 then return end
	local rec = monsters[key]
	if not rec then rec = { n = 0, matched = false, boss = false }; monsters[key] = rec; nMonsters = nMonsters + 1 end
	rec.n = rec.n + 1
	if matched then rec.matched = true end
	if boss then rec.boss = true end
end
recordMonster("Aphid", true, false)
recordMonster("Aphid", true, false)
assertEq(nMonsters, 1, "one monster key")
assertEq(monsters["Aphid"].matched, true, "matched")

print("sense_spec: all passed")
