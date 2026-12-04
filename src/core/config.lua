--[[ Config — CFG table + validateConfig for ANT-EVO
     Extracted in Phase 1. Behaviour must stay identical to p0-baseline.
]]
local Config = {}

local function clampNumber(value, minimum, maximum, fallback)
	value = tonumber(value)
	if not value then return fallback end
	return math.clamp(value, minimum, maximum)
end

local function normalizeKeywords(list)
	local out, seen = {}, {}
	for _, value in ipairs(list or {}) do
		local keyword = string.lower(tostring(value))
		if keyword ~= "" and not seen[keyword] then
			seen[keyword] = true
			table.insert(out, keyword)
		end
	end
	return out
end

function Config.validate(cfg)
	cfg = cfg or {}
	cfg.SpeedMin = clampNumber(cfg.SpeedMin, 1, 200, 50)
	cfg.SpeedMax = clampNumber(cfg.SpeedMax, cfg.SpeedMin, 300, 60)
	cfg.AttackRange = clampNumber(cfg.AttackRange, 1, 30, 4)
	cfg.ScanRadius = clampNumber(cfg.ScanRadius, 50, 2000, 600)
	cfg.SafeZoneRadius = clampNumber(cfg.SafeZoneRadius, 10, 300, 85)
	cfg.EdgeCheckDist = clampNumber(cfg.EdgeCheckDist, 1, 50, 10)
	cfg.RoamMinDist = clampNumber(cfg.RoamMinDist, 20, 500, 180)
	cfg.RoamMaxDist = clampNumber(cfg.RoamMaxDist, cfg.RoamMinDist, 800, 250)
	cfg.RoamArriveDist = clampNumber(cfg.RoamArriveDist, 2, 50, 15)
	cfg.RoamPointLife = clampNumber(cfg.RoamPointLife, 5, 120, 25)
	cfg.StuckClearTime = clampNumber(cfg.StuckClearTime, 0.5, 20, 2.5)
	cfg.RespawnTime = clampNumber(cfg.RespawnTime, 1, 30, 4)
	cfg.RespawnCooldown = clampNumber(cfg.RespawnCooldown, 1, 60, 6)
	cfg.IdleRespawnTime = clampNumber(cfg.IdleRespawnTime, 2, 60, 8)
	cfg.SkyWarpDuration = clampNumber(cfg.SkyWarpDuration, 0.5, 15, 3)
	cfg.BiteInterval = clampNumber(cfg.BiteInterval, 0.1, 5, 0.52)
	cfg.MoveInterval = clampNumber(cfg.MoveInterval, 0.5, 30, 5)
	cfg.EvolveInterval = clampNumber(cfg.EvolveInterval, 1, 60, 8)
	cfg.RebirthInterval = clampNumber(cfg.RebirthInterval, 1, 30, 3)
	cfg.EvolveHoldDuringBossOrWorm = clampNumber(cfg.EvolveHoldDuringBossOrWorm, 0, 30, 5)
	cfg.CollectInterval = clampNumber(cfg.CollectInterval, 0.1, 5, 0.5)
	cfg.AbilityInterval = clampNumber(cfg.AbilityInterval, 0.5, 30, 2)
	cfg.FlyInterval = clampNumber(cfg.FlyInterval, 0.5, 30, 3)
	cfg.AimLockInterval = clampNumber(cfg.AimLockInterval, 0.5, 30, 2)
	cfg.ChainLightInterval = clampNumber(cfg.ChainLightInterval, 0.5, 30, 2)
	cfg.SkillRange = clampNumber(cfg.SkillRange, 5, 200, 60)
	cfg.BehindOffset = clampNumber(cfg.BehindOffset, 0, 20, 3)
	cfg.MaxSlopeAngle = clampNumber(cfg.MaxSlopeAngle, 5, 60, 18)
	cfg.JumpObstacleHeight = clampNumber(cfg.JumpObstacleHeight, 1, 20, 4.5)
	cfg.StuckWindow = clampNumber(cfg.StuckWindow, 0.2, 10, 1)
	cfg.StuckMinProgress = clampNumber(cfg.StuckMinProgress, 1, 50, 6)
	cfg.SafeEscapeTimeout = clampNumber(cfg.SafeEscapeTimeout, 1, 30, 4)
	cfg.WormRange = clampNumber(cfg.WormRange, 5, 150, 40)
	cfg.WormCloseRange = clampNumber(cfg.WormCloseRange, 2, 50, 15)
	cfg.WormInterval = clampNumber(cfg.WormInterval, 0.1, 5, 0.4)
	cfg.WormPerTick = clampNumber(cfg.WormPerTick, 1, 20, 3)
	cfg.WormRefire = clampNumber(cfg.WormRefire, 0.5, 30, 4)
	cfg.WormMaxTries = clampNumber(cfg.WormMaxTries, 1, 20, 4)
	cfg.ScanDelay = clampNumber(cfg.ScanDelay, 0.1, 5, 0.5)
	cfg.TargetScanInterval = clampNumber(cfg.TargetScanInterval, 0.2, 10, 1)
	cfg.RejoinDelay = clampNumber(cfg.RejoinDelay, 1, 30, 3)
	cfg.RejoinRetryGap = clampNumber(cfg.RejoinRetryGap, 3, 60, 12)
	cfg.RejoinMaxTries = clampNumber(cfg.RejoinMaxTries, 1, 20, 5)

	cfg.HuntKeywords = normalizeKeywords(cfg.HuntKeywords)
	cfg.BossKeywords = normalizeKeywords(cfg.BossKeywords)
	cfg.SafeKeywords = normalizeKeywords(cfg.SafeKeywords)
	cfg.BuffKeywords = normalizeKeywords(cfg.BuffKeywords)
	cfg.WormKeywords = normalizeKeywords(cfg.WormKeywords or { "worm" })
	cfg.RebirthKeywords = normalizeKeywords(cfg.RebirthKeywords or { "REBIRTH" })

	if cfg.TeleportMode == nil then cfg.TeleportMode = false end
	if cfg.NoclipDefault == nil then cfg.NoclipDefault = true end
	if cfg.NoclipKeepRootCollide == nil then cfg.NoclipKeepRootCollide = true end
	if cfg.AutoLiteOnTouch == nil then cfg.AutoLiteOnTouch = true end
	if cfg.AutoRejoin == nil then cfg.AutoRejoin = true end
	if cfg.DebugScan == nil then cfg.DebugScan = false end
	if type(cfg.UIScale) ~= "number" then cfg.UIScale = 1 end
	if type(cfg.RejoinReloadCode) ~= "string" then cfg.RejoinReloadCode = "" end

	return cfg
end

Config.clampNumber = clampNumber
Config.normalizeKeywords = normalizeKeywords

return Config
