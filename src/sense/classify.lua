--[[ Classify — keyword matching and instance role classification
     Pure functions where possible. Used by WorldIndex / Census.
]]
local Classify = {}

function Classify.matchKeyword(name, keywords)
	if not name or not keywords then return false end
	local lower = string.lower(tostring(name))
	for _, key in ipairs(keywords) do
		if string.find(lower, string.lower(tostring(key)), 1, true) then
			return true
		end
	end
	return false
end

function Classify.isWormInstance(inst, name, wormKeywords, matchFn)
	matchFn = matchFn or Classify.matchKeyword
	if not matchFn then return false end
	local parent = inst.Parent
	if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
		return false
	end
	if parent and parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") then
		return false
	end
	if matchFn(name, wormKeywords) then return true end
	if parent and parent ~= workspace and matchFn(string.lower(parent.Name), wormKeywords) then
		return true
	end
	return false
end

function Classify.isBossName(name, bossKeywords, matchFn)
	matchFn = matchFn or Classify.matchKeyword
	return matchFn(name, bossKeywords)
end

function Classify.isHuntName(name, huntKeywords, matchFn)
	matchFn = matchFn or Classify.matchKeyword
	return matchFn(name, huntKeywords)
end

function Classify.isSafeName(name, safeKeywords, matchFn)
	matchFn = matchFn or Classify.matchKeyword
	return matchFn(name, safeKeywords)
end

function Classify.isBuffName(name, buffKeywords, matchFn)
	matchFn = matchFn or Classify.matchKeyword
	return matchFn(name, buffKeywords)
end

--- Classify a single instance into roles (for tests and Census)
-- Returns a table of flags: { enemy=bool, boss=bool, worm=bool, safe=bool, loot=bool }
function Classify.roles(inst, cfg, matchFn)
	matchFn = matchFn or Classify.matchKeyword
	local name = inst and inst.Name or ""
	local lower = string.lower(name)
	local hum = inst:FindFirstChildOfClass("Humanoid")
	local boss = matchFn(name, cfg.BossKeywords or {})
	local hunt = matchFn(name, cfg.HuntKeywords or {})
	local worm = Classify.isWormInstance(inst, lower, cfg.WormKeywords or { "worm" }, matchFn)
	local safe = matchFn(name, cfg.SafeKeywords or {})
	local loot = matchFn(name, cfg.BuffKeywords or {})
	return {
		enemy = hum ~= nil and (hunt or boss),
		boss = boss,
		worm = worm,
		safe = safe,
		loot = loot,
	}
end

return Classify
