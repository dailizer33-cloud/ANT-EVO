--[[ Pure table tests for Classify — no Roblox required.
     Run with: lua spec/classify_spec.lua   (or any Lua 5.1+/Luau host)
]]
local Classify = require("src.sense.classify") -- adjust path when bundled / run from root

local function assertEq(a, b, msg)
	if a ~= b then
		error((msg or "assertEq") .. ": expected " .. tostring(b) .. " got " .. tostring(a), 2)
	end
end

local cfg = {
	HuntKeywords = { "aphid", "ladybug", "beetle", "spider" },
	BossKeywords = { "mantis", "giant", "anteater", "titan" },
	SafeKeywords = { "safe", "spawn", "shop", "npc" },
	BuffKeywords = { "magnet", "buff", "chest", "gem" },
	WormKeywords = { "worm" },
}

-- matchKeyword
assertEq(Classify.matchKeyword("Giant Mantis", cfg.BossKeywords), true, "boss substring")
assertEq(Classify.matchKeyword("Aphid_01", cfg.HuntKeywords), true, "hunt substring")
assertEq(Classify.matchKeyword("Rock", cfg.HuntKeywords), false, "non-match")
assertEq(Classify.matchKeyword("SAFEZONE", cfg.SafeKeywords), true, "safe case-insensitive")

-- roles with fake instance tables (duck-typed)
local function fake(name, hasHum)
	return {
		Name = name,
		FindFirstChildOfClass = function(_, class)
			if class == "Humanoid" and hasHum then return {} end
			return nil
		end,
		IsA = function(_, class) return class == "Model" end,
		Parent = nil,
	}
end

local r1 = Classify.roles(fake("Golden Aphid", true), cfg)
assertEq(r1.enemy, true, "aphid enemy")
assertEq(r1.boss, false, "aphid not boss")

local r2 = Classify.roles(fake("Giant Mantis", true), cfg)
assertEq(r2.enemy, true, "mantis enemy")
assertEq(r2.boss, true, "mantis boss")

local r3 = Classify.roles(fake("Magnet Powerup", false), cfg)
assertEq(r3.loot, true, "magnet loot")
assertEq(r3.enemy, false, "magnet not enemy")

print("classify_spec: all passed")
