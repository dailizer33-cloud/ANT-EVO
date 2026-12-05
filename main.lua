--[[ | [👹] TAYJAY Evolution
Grouped tabs + Lite/Ultra performance + Collapsible window + Modern dark theme
(ตรรกะล่า/เดิน/สกิลจาก v5.6 ยังเหมือนเดิม - เปลี่ยนเฉพาะ UI, ประสิทธิภาพ และธีม)
================================================================================
]]
local CFG = {
    -- ความเร็วเดินปรับอัตโนมัติ (ไม่มีตัวเลือก): ไกลเป้า = เร็ว, ใกล้เป้า = ช้าลง, หนีเซฟโซน = เร็วสุด (อยู่ในช่วงนี้เสมอ)
    SpeedMin = 50, SpeedMax = 60,
    AttackRange = 4, ScanRadius = 600, TeleportMode = false,
    PathRefresh = 1.0, LookAhead = 10,
    NoclipDefault = true, NoclipKeepRootCollide = true,
    SafeZoneRadius = 85, EdgeCheckDist = 10,
    RoamMinDist = 180, RoamMaxDist = 250, RoamArriveDist = 15, RoamPointLife = 25,
    StuckClearTime = 2.5, RespawnTime = 4.0, RespawnCooldown = 6.0,
    IdleRespawnTime = 8.0,
    SkyWarpDuration = 3.0, -- ระยะเวลาคลูดาว (วินาที)
    BiteInterval = 0.52, MoveInterval = 5.0, EvolveInterval = 8.0, RebirthInterval = 3.0,
    -- P0.5 SURVIVE: เดินหนีเมื่อเลือดต่ำ / เกิดใหม่หลังตาย / เคลมรางวัล
    FleeEnabled = true, FleeHpFraction = 0.35, FleeDropFraction = 0.4, FleeDropWindow = 3, FleeWindow = 120,
    FleeThreatRadius = 70, FleeDistance = 110, FleeMinTime = 2, FleeMaxTime = 8, FleeAvoidTime = 15,
    DeathRespawnDelay = 5.0, DeathRespawnRetry = 1.0, DeathRespawnTries = 4, -- เมนูเกิดใหม่ใช้ได้หลังตาย ~5 วินาที
    ClaimEnabled = true, ClaimInterval = 300, ClaimDailyInterval = 1800, ClaimGap = 0.4,
    ClaimQuestIds = { 3 }, -- เห็นใน spy log เฉพาะเลข 3 (ใส่ 1, 2 เพิ่มเองได้ถ้ามีเควสต์ช่องอื่น)
    ClaimRecordKeys = { "mutate", "grow", "bugs", "food", "roll", "evolve", "rebirth", "eggs", "feast", "play" },
    ClaimRecordMaxTiers = 12,
    EvolveHoldDuringBossOrWorm = 5, -- F2: เว้น Evolve กลางสู้ + ช่วง (วินาที) หลังฝนหนอน/บอสลง
    CollectInterval = 0.5, AbilityInterval = 2.0, FlyInterval = 3.0, AimLockInterval = 2.0,
    ChainLightInterval = 2.0, -- เรียก Ability / Skill ทุก 2 วินาที
    SkillRange = 60, BehindOffset = 3,
    MaxSlopeAngle = 18, -- องศาสูงสุดที่ถือว่าพื้นราบ
    JumpObstacleHeight = 4.5, -- ความสูงสูงสุดที่พยายามกระโดดข้าม (หลุม / ขอนไม้)

    -- v6.0
    AutoLiteOnTouch = true, -- อุปกรณ์จอสัมผัสล้วน (แท็บเล็ต/มือถือ) เริ่มที่โหมด LITE อัตโนมัติ (ปรับกลับได้ในแท็บ SYSTEM)
    UIScale = 1,            -- ขนาดหน้าต่าง (0.85 = S, 1 = M, 1.15 = L)

    -- v6.1: ตรวจ Stuck จาก "ความคืบหน้าจริง" + ออกจากเซฟโซนไม่ได้
    StuckWindow = 1.0,       -- ช่วงเวลา (วินาที) ที่ใช้วัดความคืบหน้า
    StuckMinProgress = 6,    -- ต้องเคลื่อนที่สุทธิอย่างน้อยกี่ studs ต่อ 1 ช่วง ไม่งั้นนับว่าติด
    SafeEscapeTimeout = 4.0, -- อยู่ในเซฟโซนนานเกินนี้ (วินาที) จะวาร์ปออกไปจุดที่ปลอดภัยทันที

    -- v6.4: Worm / Event / Shout (ตามรายงาน LOG: CollectWorm, EventFx, Shout)
    WormKeywords = { "worm" },
    WormRange = 40,         -- ยิง CollectWorm เฉพาะหนอนที่อยู่ในระยะนี้ (studs)
    WormCloseRange = 15,    -- ใกล้ขนาดนี้ถึงนับว่า "ลองเก็บแล้ว" (ไกลกว่านี้ไม่นับครั้ง)
    WormInterval = 0.4,     -- ช่วงเรียกตอนมีประกาศฝนหนอน (ปกติช้าลง 2.5 เท่า)
    WormPerTick = 3,        -- ยิงได้สูงสุดกี่ตัวต่อรอบ
    WormRefire = 4,         -- ID เดิมยิงซ้ำได้หลังกี่วินาที
    WormMaxTries = 4,       -- เก็บไม่หายหลังลองใกล้ ๆ เกินกี่ครั้งจะเลิกไล่ตัวนั้น
    WormSeek = true,        -- ช่วงฝนหนอน: เดินไปหาหนอนก่อนมอนธรรมดา (ยกเว้นบอส)
    WormSeekRange = 200,
    WormRainDuration = 180, -- ถือว่าฝนหนอนอยู่กี่วินาทีหลังประกาศ (เกมไม่บอกเวลาจบ)

    -- v6.2: Robux guard
    EvolvePauseAfterPrompt = 300, -- เจอหน้าต่างซื้อ Robux หลังกด Evolve -> หยุด Auto evolve กี่วินาที

    -- v6.2: กลับห้องเดิมเมื่อหลุด
    AutoRejoin = true,        -- หลุด/โดนเตะ แล้วกลับเซิร์ฟเวอร์เดิมอัตโนมัติ (เปิด/ปิดได้ในแท็บ AUTO)
    RejoinDelay = 3,          -- รอกี่วินาทีหลังหลุดก่อนเริ่มกลับ
    RejoinRetryGap = 12,      -- ระยะห่างระหว่างความพยายามแต่ละครั้ง (วินาที)
    RejoinMaxTries = 5,       -- จำนวนครั้งสูงสุดต่อการหลุดหนึ่งครั้ง
    RejoinReloadCode = "",    -- โค้ดโหลดสคริปต์นี้ซ้ำหลังเข้าห้องใหม่ (ว่างได้ถ้าใช้ autoexec) เช่น loadstring(readfile("MainANT.lua"))()

    -- อัปเดตจาก GitHub + Ant Evolution domain
    HuntKeywords = {
        "aphid", "ladybug", "CollectWorm", "beetle", "spider", "wasp", "bee",
        "caterpillar", "scorpion", "mosquito", "termite", "locust", "cicada",
        "cricket", "grasshopper", "dragonfly", "tarantula", "leech", "firefly",
        "stinkbug", "centipede", "millipede", "roach", "cockroach",
        "gold", "TREASURE_HUNT", "ACORN", "stampede", "nest"
    },
    BossKeywords = {
        "HORNET", "TITAN", "GOLDEN_MANTIS", "ORCHID_MANTIS", "MEGA", "STANKING",
        "GIANT", "KING", "QUEEN", "ELDER", "ALPHA", "COLOSSAL", "OVERLORD",
        "ANCIENT", "APEX", "ANTEATER", "VOID", "MANTIS"
    },
    SafeKeywords = {
        "safe", "spawn", "shield", "lobby", "base", "shop", "npc", "villager",
        "merchant", "quest", "home", "trainer", "guide", "citizen"
    },
    -- Buff only: do not add generic orb names here because the character's
    -- built-in magnet handles orbs while roaming.
    BuffKeywords = {
        "buff", "boost", "powerup", "power_up", "power-up", "gem", "chest",
        "crate", "pickup", "token", "energy", "rage", "speed", "damage",
        "attack", "defense", "shield", "health", "heal", "luck", "critical",
        "haste", "exp", "xp", "honey", "nectar", "fruit", "drop", "magnet",
        "frenzy", "jaws"
    },
    RebirthKeywords = { "REBIRTH" },
    ScanDelay = 0.5, TargetScanInterval = 1.0, DebugScan = false,
}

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

local function validateConfig(cfg)
    cfg.SpeedMin = clampNumber(cfg.SpeedMin, 16, 200, 50)
    cfg.SpeedMax = math.max(clampNumber(cfg.SpeedMax, 16, 200, 80), cfg.SpeedMin)
    cfg.AttackRange = clampNumber(cfg.AttackRange, 1, 20, 4)
    cfg.ScanRadius = clampNumber(cfg.ScanRadius, 50, 3000, 600)
    cfg.PathRefresh = clampNumber(cfg.PathRefresh, 0.2, 10, 1)
    cfg.LookAhead = clampNumber(cfg.LookAhead, 2, 50, 10)
    cfg.TargetScanInterval = clampNumber(cfg.TargetScanInterval, 0.1, 10, 1)
    cfg.ScanDelay = clampNumber(cfg.ScanDelay, 0.1, 10, 0.5)
    cfg.StuckClearTime = clampNumber(cfg.StuckClearTime, 0.5, 20, 2.5)
    cfg.RespawnTime = math.max(clampNumber(cfg.RespawnTime, 1, 60, 4), cfg.StuckClearTime + 0.1)
    cfg.SkyWarpDuration = clampNumber(cfg.SkyWarpDuration, 0.5, 15, 3)
    cfg.RespawnCooldown = math.max(clampNumber(cfg.RespawnCooldown, 1, 120, 6), cfg.SkyWarpDuration)
    cfg.UIScale = clampNumber(cfg.UIScale, 0.7, 1.4, 1)
    cfg.StuckWindow = clampNumber(cfg.StuckWindow, 0.3, 5, 1)
    cfg.StuckMinProgress = clampNumber(cfg.StuckMinProgress, 1, 40, 6)
    cfg.SafeEscapeTimeout = clampNumber(cfg.SafeEscapeTimeout, 1, 30, 4)
    cfg.EvolvePauseAfterPrompt = clampNumber(cfg.EvolvePauseAfterPrompt, 10, 3600, 300)
    cfg.EvolveHoldDuringBossOrWorm = clampNumber(cfg.EvolveHoldDuringBossOrWorm, 0, 60, 5)
    cfg.AutoRejoin = cfg.AutoRejoin ~= false
    cfg.WormKeywords = normalizeKeywords(cfg.WormKeywords)
    cfg.WormRange = clampNumber(cfg.WormRange, 5, 300, 40)
    cfg.WormCloseRange = clampNumber(cfg.WormCloseRange, 3, 100, 15)
    cfg.WormInterval = clampNumber(cfg.WormInterval, 0.1, 10, 0.4)
    cfg.WormPerTick = math.floor(clampNumber(cfg.WormPerTick, 1, 20, 3))
    cfg.WormRefire = clampNumber(cfg.WormRefire, 0.5, 60, 4)
    cfg.WormMaxTries = math.floor(clampNumber(cfg.WormMaxTries, 1, 50, 4))
    cfg.WormSeek = cfg.WormSeek ~= false
    cfg.WormSeekRange = clampNumber(cfg.WormSeekRange, 10, 600, 200)
    cfg.WormRainDuration = clampNumber(cfg.WormRainDuration, 10, 1800, 180)
    cfg.RejoinDelay = clampNumber(cfg.RejoinDelay, 0, 60, 3)
    cfg.RejoinRetryGap = clampNumber(cfg.RejoinRetryGap, 3, 120, 12)
    cfg.RejoinMaxTries = math.floor(clampNumber(cfg.RejoinMaxTries, 1, 20, 5))
    cfg.HuntKeywords = normalizeKeywords(cfg.HuntKeywords)
    cfg.BossKeywords = normalizeKeywords(cfg.BossKeywords)
    cfg.SafeKeywords = normalizeKeywords(cfg.SafeKeywords)
    cfg.BuffKeywords = normalizeKeywords(cfg.BuffKeywords)
    cfg.RebirthKeywords = normalizeKeywords(cfg.RebirthKeywords)
    return cfg
end

CFG = validateConfig(CFG)
local ENV = (getgenv and getgenv()) or _G
local relaunched = type(ENV.NEWTJ_FARM_STOP) == "function"
if relaunched then pcall(ENV.NEWTJ_FARM_STOP) end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

local parent
pcall(function() if type(gethui) == "function" then parent = gethui() end end)
parent = parent or (player and player:FindFirstChild("PlayerGui")) or game:GetService("CoreGui")
local old = parent:FindFirstChild("NEWTJ_FullAuto")
if old then pcall(function() old:Destroy() end) end

-- ============================================================
-- PERFORMANCE PROFILES (ลดภาระฝั่งสคริปต์: ความถี่ลูป / จำนวน raycast / การสแกน)
--   tick   = ช่วงเวลาขั้นต่ำระหว่างรอบ huntTick (0 = ทุกเฟรม)
--   scan   = ช่วงสแกนเป้าหมายขั้นต่ำ      ui = ช่วงอัปเดต UI ขั้นต่ำ
--   rb     = ช่วงสแกนปุ่ม Rebirth         angles = มุมที่ลองหลบสิ่งกีดขวาง
--   los    = เช็ค line-of-sight ตอนเลือกเป้าหมายหรือไม่
-- ============================================================
local ANGLES_FULL = { 0, 20, -20, 40, -40, 60, -60, 90, -90, 120, -120 }
local ANGLES_LITE = { 0, 30, -30, 60, -60, 100, -100 }
local ANGLES_MIN = { 0, 40, -40, 90, -90 }
local PERF = {
    Off = { tick = 0, scan = 0, ui = 0, rb = 1.0, angles = ANGLES_FULL, los = true },
    Lite = { tick = 1 / 20, scan = 1.5, ui = 1.0, rb = 2.5, angles = ANGLES_LITE, los = false },
    Ultra = { tick = 1 / 12, scan = 2.5, ui = 2.0, rb = 4.0, angles = ANGLES_MIN, los = false },
}
local TOUCH_ONLY = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local START_MODE = (CFG.AutoLiteOnTouch and TOUCH_ONLY) and "Lite" or "Off"
local DEFAULT_FPS = UserInputService.TouchEnabled and 60 or 0
local HAS_FPSCAP = type(setfpscap) == "function"

local S = {
    running = true, stopped = false, fullAuto = false, huntOn = false, biteOn = true, skillOn = true, autoRb = false, bossOnly = false,
    locked = false, teleport = CFG.TeleportMode, noclip = CFG.NoclipDefault, roamOn = true,
    autoCollect = false, autoAbility = false, autoFly = false, autoAimLock = false,
    lastFire = {}, lastPos = Vector3.zero, stuckTime = 0, lastJump = 0, noActTime = 0,
    recovering = false, recoverStart = 0, -- ตัวแปรสำหรับ Stuck Recovery
    respawnCount = 0, lastRespawn = 0, okReb = 0, failReb = 0, remotes = {},
    targets = {}, safeZones = {}, lastScan = 0, target = nil, inSafeZone = false,
    pathPoints = nil, pathIndex = 1, pathTime = 0, pathGoal = nil,
    roamPoint = nil, roamExpire = 0, moveDir = nil,
    targetLockUntil = 0, targetFailUntil = {}, pathFailCount = 0,
    pathBlocked = false, pathGeneration = 0, waypointStarted = 0,
    -- v6.1: stuck / safe-zone escape
    stuckAnchor = nil, stuckAnchorT = 0, safeTime = 0, safeWarps = 0, escapePoint = nil, escapeExpire = 0,
    safeName = "", errCount = 0, lastErr = nil,
    autoEvolve = true, robuxGuard = true, robuxClosed = 0, guardState = "ON", guardLast = 0,
    guardWasOpen = false, guardPausedUntil = 0, guardHits = {}, evolvePausedUntil = 0,
    autoRejoin = CFG.AutoRejoin, rejoining = false, rejoinTry = 0, rejoinMsg = "", hookCount = 0,
    -- v6.3
    speed = (CFG.SpeedMin + CFG.SpeedMax) / 2, profSlot = 1,
    -- v6.4
    autoWorm = false, wormRainUntil = 0, wormGoal = nil, wormGoalAt = 0, wormSeen = 0, wormSent = 0, wormNoId = 0,
    events = {}, listeners = {}, bossDownMsg = nil, bossDownAt = 0,
    moveSkill = nil, abilitySkill = nil, selfId = nil, skillRange = 60, abilityRange = 138,
    pendingMoveDir = nil, pendingMoveAt = 0,
    -- v6.0
    perfMode = START_MODE, render3d = true, fpsCap = 0,
    tab = "home", collapsed = false, uiOpen = true, uiScale = CFG.UIScale,
}

-- ============================================================
-- P0 BASELINE: scorecard ของ v6.5 — "นับอย่างเดียว ไม่เปลี่ยนพฤติกรรมการฟาร์ม"
--   * ตัวนับรวมอยู่ใน S.base, รีเซ็ตด้วยปุ่ม RESET BASELINE (แท็บ SYSTEM)
--   * XP: อ่านจาก leaderstats/attribute ที่ชื่อตรง (ไม่เดารีโมต) ไม่เจอ = xpSource "NOT FOUND"
--   * จบเซสชันกด SAVE BASELINE SESSION -> ต่อท้าย NEWTJ_MainANT_baseline.json (1 แถว/เซสชัน)
-- ============================================================
S.base = {
    t0 = os.clock(), farmSec = 0,
    xpGained = 0, xpResets = 0, xpPrev = nil, xpFirst = nil, xpLast = nil, xpSource = "",
    deaths = 0, stuckEvents = 0, warpSafe = 0, warpMob = 0,
    idleRespawns = 0, stuckRespawns = 0,
    biteNil = 0, targetSwitch = 0, collectFired = 0, collectGone = 0, wormNoId = 0,
}
S.baseFiredInst = setmetatable({}, { __mode = "k" }) -- inst -> id ที่เคยยิง Collect (ตรวจว่าหายจริงไหม)
S.baseWormNoId = setmetatable({}, { __mode = "k" })  -- หนอน no-id ที่นับแล้ว (นับตัวละครั้ง)

local XP_NAMES = { "xp", "exp", "experience" }
local function findXpStat()
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        for _, v in ipairs(ls:GetChildren()) do
            if v:IsA("IntValue") or v:IsA("NumberValue") then
                local n = string.lower(v.Name)
                for _, k in ipairs(XP_NAMES) do
                    if n == k or string.find(n, k, 1, true) then return v, "leaderstats." .. v.Name end
                end
            end
        end
    end
    for _, k in ipairs({ "XP", "Exp", "Experience", "xp", "exp" }) do
        local a = player:GetAttribute(k)
        if type(a) == "number" then return nil, "attribute." .. k, a end
    end
    return nil, nil
end
local function sampleXp()
    local obj, src, attrVal = findXpStat()
    local cur = obj and obj.Value or attrVal
    if type(cur) ~= "number" then
        if S.base.xpSource == "" then S.base.xpSource = "NOT FOUND" end
        return
    end
    S.base.xpSource = src
    if S.base.xpFirst == nil then S.base.xpFirst = cur end
    local prev = S.base.xpPrev
    if prev ~= nil then
        if cur > prev then S.base.xpGained += cur - prev
        elseif cur < prev then S.base.xpResets += 1 end -- Evolve/Rebirth รีเซ็ตค่า: นับเฉพาะส่วนที่เพิ่ม
    end
    S.base.xpPrev = cur; S.base.xpLast = cur
end
local function resetBaseline()
    for k, v in pairs(S.base) do
        if type(v) == "number" then S.base[k] = 0 end
    end
    S.base.t0 = os.clock()
    S.base.xpPrev = nil; S.base.xpFirst = nil; S.base.xpLast = nil; S.base.xpSource = ""
    table.clear(S.baseFiredInst); table.clear(S.baseWormNoId)
end

local function perf() return PERF[S.perfMode] or PERF.Off end
local function scanInterval() return math.max(CFG.TargetScanInterval, perf().scan) end

-- NOCLIP (cache รายการ part แทนการ GetDescendants ทุกเฟรม)
local noclipParts, noclipList, noclipRefresh = {}, {}, 0
local function applyNoclip()
    local char = player.Character; if not char then return end
    local now = os.clock()
    if now - noclipRefresh > 1 then
        noclipRefresh = now; noclipList = {}
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and not (CFG.NoclipKeepRootCollide and d.Name == "HumanoidRootPart") then
                table.insert(noclipList, d)
            end
        end
    end
    for _, d in ipairs(noclipList) do
        if d.Parent then
            if noclipParts[d] == nil then noclipParts[d] = d.CanCollide end
            if d.CanCollide then d.CanCollide = false end
        end
    end
end
local function restoreNoclip()
    for part, orig in pairs(noclipParts) do
        if part and part.Parent then pcall(function() part.CanCollide = orig end) end
    end
    noclipParts = {}; noclipList = {}; noclipRefresh = 0
end


-- ============================================================
-- Maid (Phase 1) — replaces plain conns table; stop() remains idempotent
-- ============================================================
local Maid = {}
Maid.__index = Maid
function Maid.new()
    return setmetatable({ _tasks = {}, _cleaning = false }, Maid)
end
function Maid:Give(task)
    if task == nil then return task end
    if self._cleaning then
        local t = typeof(task)
        if t == "RBXScriptConnection" then pcall(function() task:Disconnect() end)
        elseif type(task) == "function" then pcall(task)
        elseif t == "table" and type(task.DoCleaning) == "function" then pcall(function() task:DoCleaning() end)
        end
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
function Maid:DoCleaning()
    if self._cleaning then return end
    self._cleaning = true
    local tasks = self._tasks
    self._tasks = {}
    for i = #tasks, 1, -1 do
        local task = tasks[i]
        local t = typeof(task)
        if t == "RBXScriptConnection" then pcall(function() task:Disconnect() end)
        elseif type(task) == "function" then pcall(task)
        elseif t == "table" and type(task.DoCleaning) == "function" then pcall(function() task:DoCleaning() end)
        end
        tasks[i] = nil
    end
    self._cleaning = false
end
Maid.Destroy = Maid.DoCleaning

local rootMaid = Maid.new()
local conns = {} -- kept for compatibility during transition; prefer rootMaid

local function connect(sig, cb)
    local c = sig:Connect(cb)
    table.insert(conns, c)
    rootMaid:Give(c)
    return c
end


-- ============================================================
-- LITE / ULTRA GRAPHICS (ลดภาระกราฟิกในเกม - คืนค่าเดิมได้ทุกอย่าง)
--   LITE  : คุณภาพต่ำ, ปิดเงา, ปิด Particle/Trail/Beam/Fire/Smoke + Post-effects
--   ULTRA : LITE + ปิดแสง, ซ่อน Decal/Texture, ปิดเงาของทุกชิ้นส่วน, ลดรายละเอียดโมเดล/น้ำ/หญ้า
-- ============================================================
local G = {
    saved = setmetatable({}, { __mode = "k" }), base = nil,
    wanted = START_MODE, applied = "Off", busy = false, dirty = false,
}
local EFFECT_CLASSES = { "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles" }

local function remember(inst, prop)
    local rec = G.saved[inst]
    if not rec then rec = {}; G.saved[inst] = rec end
    if rec[prop] == nil then rec[prop] = inst[prop] end
end

local function lowerInstance(inst, mode)
    for _, cls in ipairs(EFFECT_CLASSES) do
        if inst:IsA(cls) then
            if inst.Enabled then remember(inst, "Enabled"); inst.Enabled = false end
            return
        end
    end
    if inst:IsA("PostEffect") then
        if inst.Enabled then remember(inst, "Enabled"); inst.Enabled = false end
        return
    end
    if mode ~= "Ultra" then return end
    local char = player.Character
    if char and inst:IsDescendantOf(char) then return end
    if inst:IsA("Light") then
        if inst.Enabled then remember(inst, "Enabled"); inst.Enabled = false end
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        if inst.Transparency < 1 then remember(inst, "Transparency"); inst.Transparency = 1 end
    elseif inst:IsA("BasePart") and not inst:IsA("Terrain") then
        if inst.CastShadow then remember(inst, "CastShadow"); inst.CastShadow = false end
        if inst.Reflectance > 0 then remember(inst, "Reflectance"); inst.Reflectance = 0 end
        if inst:IsA("MeshPart") and inst.RenderFidelity ~= Enum.RenderFidelity.Performance then
            remember(inst, "RenderFidelity"); inst.RenderFidelity = Enum.RenderFidelity.Performance
        end
    end
end

local function applyGraphics(mode)
    G.base = G.base or {}
    pcall(function()
        local r = settings().Rendering
        if G.base.quality == nil then G.base.quality = r.QualityLevel end
        r.QualityLevel = (mode == "Ultra") and Enum.QualityLevel.Level01 or Enum.QualityLevel.Level04
    end)
    pcall(function()
        if G.base.shadows == nil then G.base.shadows = Lighting.GlobalShadows end
        Lighting.GlobalShadows = false
    end)
    if mode == "Ultra" then
        pcall(function()
            local t = workspace.Terrain
            if G.base.deco == nil then G.base.deco = t.Decoration end
            t.Decoration = false
        end)
        pcall(function()
            local t = workspace.Terrain
            if G.base.wave == nil then G.base.wave = t.WaterWaveSize end
            t.WaterWaveSize = 0
        end)
    end
    local count = 0
    for _, list in ipairs({ Lighting:GetDescendants(), workspace:GetDescendants() }) do
        for _, inst in ipairs(list) do
            if not S.running or G.wanted ~= mode then return false end
            pcall(lowerInstance, inst, mode)
            count += 1
            if count % 300 == 0 then task.wait() end
        end
    end
    return true
end

local function restoreGraphics()
    local list = {}
    for inst, rec in pairs(G.saved) do table.insert(list, { inst, rec }) end
    G.saved = setmetatable({}, { __mode = "k" })
    for i, item in ipairs(list) do
        local inst, rec = item[1], item[2]
        if inst.Parent then
            for prop, value in pairs(rec) do pcall(function() inst[prop] = value end) end
        end
        if i % 300 == 0 then task.wait() end
    end
    local b = G.base; G.base = nil
    if b then
        if b.quality ~= nil then pcall(function() settings().Rendering.QualityLevel = b.quality end) end
        if b.shadows ~= nil then pcall(function() Lighting.GlobalShadows = b.shadows end) end
        if b.deco ~= nil then pcall(function() workspace.Terrain.Decoration = b.deco end) end
        if b.wave ~= nil then pcall(function() workspace.Terrain.WaterWaveSize = b.wave end) end
    end
end

-- worker เดียว: คืนค่าเดิม -> ใช้โหมดใหม่ (สลับโหมดรัว ๆ ก็ไม่ตีกัน)
local function pumpGraphics()
    if G.busy then return end
    G.busy = true
    task.spawn(function()
        while S.running and (G.wanted ~= G.applied or G.dirty) do
            local want = G.wanted
            restoreGraphics()
            G.dirty = false; G.applied = "Off"
            if want ~= "Off" then
                G.dirty = true
                if applyGraphics(want) then G.applied = want; G.dirty = false end
            end
        end
        G.busy = false
    end)
end

local function setPerfMode(mode)
    S.perfMode = mode
    G.wanted = mode
    pumpGraphics()
end

local function onNewInstance(inst)
    if G.wanted ~= "Off" then pcall(lowerInstance, inst, G.wanted) end
end
connect(workspace.DescendantAdded, onNewInstance)
connect(Lighting.DescendantAdded, onNewInstance)

local function setRender3d(on)
    S.render3d = on and true or false
    pcall(function() RunService:Set3dRenderingEnabled(S.render3d) end)
end
local function applyFpsCap(n)
    S.fpsCap = n
    if HAS_FPSCAP then pcall(setfpscap, (n == 0) and DEFAULT_FPS or n) end
end

-- PHASE 3: incremental world index. Full traversal happens once, then changes are event-driven.
local WorldIndex = { enemies = {}, safeZones = {}, collectibles = {}, worms = {} }
-- Phase 1 sense modules (inline parity with src/sense/*)
-- Logic mirrors src/sense/world_index.lua + src/sense/census.lua + src/sense/classify.lua
local function matchKeyword(name, kws)
    local l = string.lower(tostring(name))
    for _, k in ipairs(kws or {}) do
        if string.find(l, string.lower(tostring(k)), 1, true) then return true end
    end
    return false
end

-- CENSUS (v6.4): ชื่อจริงที่เจอใน Workspace — ปุ่ม SAVE NAME LOG ที่แท็บ SYSTEM
local Census = { monsters = {}, items = {}, worms = {}, events = {}, shouts = {}, nMonsters = 0, nItems = 0, nWorms = 0 }
local censusSeen = setmetatable({}, { __mode = "k" })

local function isWormInstance(inst, name)
    local par = inst.Parent
    if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then return false end
    if par and par:IsA("Model") and par:FindFirstChildOfClass("Humanoid") then return false end
    if matchKeyword(name, CFG.WormKeywords) then return true end
    if par and par ~= workspace and matchKeyword(string.lower(par.Name), CFG.WormKeywords) then return true end
    return false
end

local function indexRemove(inst)
    WorldIndex.enemies[inst] = nil
    WorldIndex.safeZones[inst] = nil
    WorldIndex.collectibles[inst] = nil
    WorldIndex.worms[inst] = nil
end

local function indexCandidate(inst)
    if not inst or not inst.Parent then return end
    local char = player.Character
    if char and inst:IsDescendantOf(char) then return end
    if inst:IsA("Model") then
        if Players:GetPlayerFromCharacter(inst) then return end
        local name = string.lower(inst.Name)
        local hum = inst:FindFirstChildOfClass("Humanoid")
        if matchKeyword(name, CFG.SafeKeywords) then WorldIndex.safeZones[inst] = true end
        -- Bosses indexed independently of hunt keywords (MODE: BOSS).
        local isHuntTarget = matchKeyword(name, CFG.HuntKeywords)
        local isBossTarget = matchKeyword(name, CFG.BossKeywords)
        if hum and (isHuntTarget or isBossTarget) then WorldIndex.enemies[inst] = true end
        if matchKeyword(name, CFG.BuffKeywords) then WorldIndex.collectibles[inst] = true end
        if isWormInstance(inst, name) then WorldIndex.worms[inst] = true end
        if hum and not censusSeen[inst] and Census.nMonsters < 400 then
            censusSeen[inst] = true
            local key = string.sub(inst.Name, 1, 60)
            local rec = Census.monsters[key]
            if not rec then rec = { n = 0, matched = false, boss = false }; Census.monsters[key] = rec; Census.nMonsters += 1 end
            rec.n += 1
            if isHuntTarget or isBossTarget then rec.matched = true end
            if isBossTarget then rec.boss = true end
        end
    elseif inst:IsA("BasePart") then
        local name = string.lower(inst.Name)
        if matchKeyword(name, CFG.SafeKeywords) then WorldIndex.safeZones[inst] = true end
        if matchKeyword(name, CFG.BuffKeywords) then WorldIndex.collectibles[inst] = true end
        if isWormInstance(inst, name) then WorldIndex.worms[inst] = true end
    end
end

local function stop()
    if S.stopped then return end
    S.stopped = true
    S.running = false; S.huntOn = false; restoreNoclip()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    rootMaid:DoCleaning()
    if ENV.NEWTJ_FARM_STOP == stop then ENV.NEWTJ_FARM_STOP = nil end
    -- คืนค่ากราฟิก / 3D / FPS เดิมทั้งหมดเมื่อปิดสคริปต์
    task.spawn(function()
        local t0 = os.clock()
        while G.busy and os.clock() - t0 < 5 do task.wait() end
        G.wanted = "Off"; G.dirty = false; G.applied = "Off"
        restoreGraphics()
        pcall(function() RunService:Set3dRenderingEnabled(true) end)
        if HAS_FPSCAP and S.fpsCap ~= 0 then pcall(setfpscap, DEFAULT_FPS) end
    end)
end
ENV.NEWTJ_FARM_STOP = stop
connect(player.CharacterAdded, function()
    noclipParts = {}; noclipList = {}; noclipRefresh = 0
    S.pathPoints = nil; S.moveDir = nil; S.roamPoint = nil
    S.stuckTime = 0; S.noActTime = 0; S.recovering = false
    S.stuckAnchor = nil; S.escapePoint = nil; S.safeTime = 0; S.safeWarps = 0
end)
-- P0 baseline: นับการตาย แยกจาก respawn สาเหตุอื่น (นับอย่างเดียว)
-- ============================================================
-- SURVIVE (P0.5): ตายแล้วกดเกิดใหม่เอง + เดินหนีเมื่อเลือดต่ำ + เคลมรางวัล
--  * Died (ขาเข้าจาก AntRemotes) = สัญญาณตายที่เชื่อถือได้ (Humanoid.Died ไม่ทำงาน เพราะเกมเก็บเลือดเป็น attribute HP)
--  * เมนูเกิดใหม่เปิดหลังตาย ~5 วินาที -> ยิง AntRemotes.Respawn:FireServer() (ไม่ยุ่งกับปุ่ม REVIVE ที่ใช้ Robux)
--  * เคลมใช้เฉพาะ remote/อาร์กิวเมนต์ที่เห็นใน spy log; ยืนยันผลจาก Celebrate "Reward" ที่ตามมา
-- ============================================================
local function dumpPacket(pkt)
    local out, n = {}, 0
    if type(pkt) ~= "table" then out.value = string.sub(tostring(pkt), 1, 60); return out end
    for k, v in pairs(pkt) do
        n += 1; if n > 12 then break end
        local tv, s = type(v), nil
        if tv == "number" or tv == "string" or tv == "boolean" then s = tostring(v)
        elseif tv == "table" then s = "{table}"
        else s = typeof(v) .. ":" .. tostring(v) end
        out[tostring(k)] = string.sub(s, 1, 60)
    end
    return out
end

local Flee = {
    on = CFG.FleeEnabled, active = false, startedAt = 0, untilT = 0, endedAt = 0, point = nil, pickedAt = 0,
    hist = {}, lastSample = 0, maxHp = 1, frac = 1, drop = 0, src = "none", minFrac = 1, count = 0, sec = 0,
}
-- SURVIVE-PURE-BEGIN
function Flee.sample(hp, now)
    if now - Flee.lastSample >= 0.25 then
        Flee.lastSample = now
        local h = Flee.hist
        h[#h + 1] = { now, hp }
        local cut = now - CFG.FleeWindow
        while #h > 1 and h[1][1] < cut do table.remove(h, 1) end
        local mx = 0
        for i = 1, #h do if h[i][2] > mx then mx = h[i][2] end end
        local recent = hp
        for i = #h, 1, -1 do
            if now - h[i][1] > CFG.FleeDropWindow then break end
            if h[i][2] > recent then recent = h[i][2] end
        end
        Flee.maxHp = math.max(mx, 1)
        Flee.drop = (recent - hp) / Flee.maxHp
    end
    Flee.frac = hp / Flee.maxHp
    if Flee.frac < Flee.minFrac then Flee.minFrac = Flee.frac end
end
function Flee.danger()
    return Flee.frac <= CFG.FleeHpFraction or Flee.drop >= CFG.FleeDropFraction
end
-- SURVIVE-PURE-END
function Flee.reset()
    Flee.active = false; Flee.hist = {}; Flee.lastSample = 0; Flee.maxHp = 1; Flee.frac = 1; Flee.drop = 0; Flee.point = nil
end
function Flee.read(char, hum)
    local hp = char and char:GetAttribute("HP")
    if type(hp) == "number" then Flee.src = "attr"; return hp end
    if hum and hum.MaxHealth > 0 then Flee.src = "humanoid"; return hum.Health end
    Flee.src = "none"
    return nil
end

local Death = { lastAt = -1000, sig = {}, sample = nil, dead = false, token = 0, respawnOn = true, respawnSent = 0 }
function Death.record(src)
    Death.sig[src] = (Death.sig[src] or 0) + 1
    local now = os.clock()
    if now - Death.lastAt < 8 then return false end -- สัญญาณหลายตัวของการตายครั้งเดียวกัน นับครั้งเดียว
    Death.lastAt = now
    S.base.deaths += 1
    Death.dead = true
    Flee.reset()
    return true
end
connect(player.CharacterAdded, function()
    Death.dead = false; Death.token += 1; Flee.reset()
end)

local Gain = { count = 0, sums = {}, kinds = {}, nKinds = 0, samples = {} }
function Gain.on(pkt)
    Gain.count += 1
    if type(pkt) ~= "table" then return end
    if #Gain.samples < 4 then Gain.samples[#Gain.samples + 1] = dumpPacket(pkt) end
    local n = 0
    for k, v in pairs(pkt) do
        n += 1; if n > 16 then break end
        local tv = type(v)
        if tv == "number" then
            local key = tostring(k)
            Gain.sums[key] = (Gain.sums[key] or 0) + v
        elseif tv == "string" then
            local key = string.sub(v, 1, 24)
            if Gain.kinds[key] or Gain.nKinds < 40 then
                if not Gain.kinds[key] then Gain.nKinds += 1 end
                Gain.kinds[key] = (Gain.kinds[key] or 0) + 1
            end
        end
    end
end

local Claim = {
    on = CFG.ClaimEnabled, busy = false, passPending = false, celebrateAt = -1000,
    tried = 0, rewards = 0, samples = {}, lastCycle = os.clock() - CFG.ClaimInterval + 20, lastDaily = -100000,
}
function Claim.onCelebrate(kind)
    if kind == "Reward" then Claim.celebrateAt = os.clock(); Claim.rewards += 1 end
end
function Claim.onNotify(msg)
    if type(msg) == "string" and string.find(string.lower(msg), "battle pass stage", 1, true) then Claim.passPending = true end
end
local function baseHookDeath(char)
    task.spawn(function()
        local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
        if hum and S.running then connect(hum.Died, function() Death.record("humanoid") end) end
    end)
end
connect(player.CharacterAdded, baseHookDeath)
if player.Character then baseHookDeath(player.Character) end

local agentPath = PathfindingService:CreatePath({ AgentRadius = 3, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = false })

-- UTILS
local function getChar()
    local c = player.Character; if not c then return nil, nil, nil end
    return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end
-- mirrors src/sense/remotes.lua
local function resolve(segments)
    local key = table.concat(segments, ".")
    local cached = S.remotes[key]; if cached and cached.Parent then return cached end
    local n = game
    for _, seg in ipairs(segments) do n = n:FindFirstChild(seg); if not n then return nil end end
    S.remotes[key] = n; return n
end
local function fireRemote(remote, args)
    args = args or {}
    if remote:IsA("RemoteFunction") then return true, remote:InvokeServer(unpack(args))
    else remote:FireServer(unpack(args)); return true, "sent" end
end
local function getPosition(inst)
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local p = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
        if p then return p.Position end
        local pv = inst:GetPivot(); if pv then return pv.Position end
    end
    return nil
end
local bossCache = setmetatable({}, { __mode = "k" })
local function isBoss(inst)
    local v = bossCache[inst]
    if v == nil then v = matchKeyword(inst.Name, CFG.BossKeywords); bossCache[inst] = v end
    return v
end

-- Initial staggered scan + live index (mirrors WorldIndex:bindWorkspace)
connect(workspace.DescendantAdded, function(inst)
    indexCandidate(inst)
    if inst.Parent and inst.Parent:IsA("Model") then indexCandidate(inst.Parent) end
end)
connect(workspace.DescendantRemoving, function(inst)
    if S.baseFiredInst[inst] then S.base.collectGone += 1; S.baseFiredInst[inst] = nil end -- P0 fix: นับก่อน indexRemove ไม่งั้น autoCollectTick ไม่เห็นชิ้นที่หาย
    indexRemove(inst)
    if inst.Parent and inst.Parent:IsA("Model") then indexCandidate(inst.Parent) end
end)
task.spawn(function()
    local n = 0
    for _, inst in ipairs(workspace:GetDescendants()) do
        if not S.running then return end
        indexCandidate(inst)
        n += 1
        if n % 400 == 0 then task.wait() end
    end
end)

local function faceTowards(hrp, pos)
    local d = pos - hrp.Position; d = Vector3.new(d.X, 0, d.Z)
    if d.Magnitude > 0.1 then pcall(function() hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + d.Unit) end) end
end

-- สกิลจาก RobloxSpy 2026-12-04 (MoveFx / AbilityFx)
-- ฝั่งไคลเอนต์ที่ยืนยันแล้ว: AntRemotes.Move:FireServer(direction, nil)
-- เซิร์ฟเวอร์ตอบ MoveFx.k เป็นชื่อสกิลที่ใส่อยู่ (FoxfireHit เป็นเอฟเฟกต์โดน ไม่ใช่การยิง)
-- Stomp มาทาง AbilityFx — ยิง AntRemotes.Ability ถ้ามี (ไม่ยิง Lightning/Zap/Static ที่ไม่มีในล็อก)
local SKILL_BOOK = {
    Roots = { kind = "move", range = 90, aim = "flat" },
    Pounce = { kind = "move", range = 18, aim = "flat" },
    Swarm = { kind = "move", range = 32, aim = "up" },
    BlackHole = { kind = "move", range = 54, aim = "flat" },
    Foxfire = { kind = "move", range = 142, aim = "flat" },
    Stomp = { kind = "ability", range = 138, aim = "up" },
}
local function flatAim(fromPos, toPos, look)
    local d = toPos - fromPos
    d = Vector3.new(d.X, 0, d.Z)
    if d.Magnitude > 0.1 then return d.Unit end
    if look then
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude > 0.01 then return flat.Unit end
    end
    return Vector3.new(0, 0, -1)
end
local function skillDirection(book, hrp, tPos)
    if book and book.aim == "up" then return Vector3.new(0, 1, 0) end
    return flatAim(hrp.Position, tPos, hrp.CFrame.LookVector)
end
local function makeRayParams(extra)
    local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
    local list = {}; local char = player.Character
    if char then table.insert(list, char) end
    if extra then for _, e in ipairs(extra) do table.insert(list, e) end end
    rp.FilterDescendantsInstances = list; rp.IgnoreWater = true; return rp
end
local function hasLineOfSight(fromPos, inst)
    local root = inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChildWhichIsA("BasePart")
    if not root then return false end
    local d = root.Position - fromPos; local dist = d.Magnitude
    if dist < 1 then return true end
    d = d.Unit
    local res = workspace:Raycast(fromPos + d * 2, d * math.max(dist - 3, 0.5), makeRayParams({ inst }))
    if not res then return true end
    return res.Instance:IsDescendantOf(inst)
end
local function hasGroundAhead(fromPos, dirFlat)
    local start = fromPos + dirFlat * CFG.EdgeCheckDist + Vector3.new(0, 3, 0)
    return workspace:Raycast(start, Vector3.new(0, -50, 0), makeRayParams(nil)) ~= nil
end

-- พื้นราบ + หลีกเลี่ยงสิ่งกีดขวาง + กระโดดข้ามหลุม/ขอนไม้
local BAD_GROUND_WORDS = {
    "tree", "rock", "stone", "sign", "npc", "mountain", "cliff", "hole", "pit",
    "bush", "log", "stump", "fence", "wall", "boulder", "crate", "box", "prop"
}

local function isFlatGround(pos, maxAngle)
    maxAngle = maxAngle or CFG.MaxSlopeAngle or 18
    local ray = workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -15, 0), makeRayParams(nil))
    if not ray then return false end
    local angle = math.deg(math.acos(math.clamp(ray.Normal:Dot(Vector3.yAxis), -1, 1)))
    return angle <= maxAngle
end

local function isBadObstacleName(name)
    name = string.lower(tostring(name or ""))
    for _, w in ipairs(BAD_GROUND_WORDS) do
        if string.find(name, w, 1, true) then return true end
    end
    return false
end

local function hasSafeFlatGroundAhead(fromPos, dirFlat, dist)
    dist = dist or CFG.EdgeCheckDist
    local checkPos = fromPos + dirFlat * dist + Vector3.new(0, 3, 0)
    local ray = workspace:Raycast(checkPos, Vector3.new(0, -50, 0), makeRayParams(nil))
    if not ray then return false end
    if not isFlatGround(ray.Position) then return false end
    if isBadObstacleName(ray.Instance.Name) then return false end
    return true
end

-- ตรวจจับหลุมหรือขอนไม้ข้างหน้า แล้วกระโดดข้าม
local function tryJumpObstacle(hrp, hum, dirFlat)
    if not hrp or not hum then return false end
    if os.clock() - (S.lastJump or 0) < 0.7 then return false end

    local origin = hrp.Position + Vector3.new(0, 1.5, 0)
    local forward = dirFlat.Unit * 6
    -- ตรวจช่องว่าง (หลุม)
    local gapRay = workspace:Raycast(origin + forward * 0.4, Vector3.new(0, -8, 0), makeRayParams(nil))
    local farRay = workspace:Raycast(origin + forward, Vector3.new(0, -8, 0), makeRayParams(nil))
    local needJumpGap = (not gapRay) and farRay ~= nil

    -- ตรวจขอนไม้ / วัตถุเตี้ยข้างหน้า
    local obstacleRay = workspace:Raycast(origin, forward + Vector3.new(0, 0.5, 0), makeRayParams(nil))
    local needJumpObstacle = false
    if obstacleRay and obstacleRay.Instance then
        local hitName = string.lower(obstacleRay.Instance.Name)
        local heightDiff = obstacleRay.Position.Y - (hrp.Position.Y - 2)
        if heightDiff > 0.4 and heightDiff < (CFG.JumpObstacleHeight or 4.5) then
            if isBadObstacleName(hitName) or heightDiff < 3.2 then
                needJumpObstacle = true
            end
        end
    end

    if needJumpGap or needJumpObstacle then
        hum.Jump = true
        S.lastJump = os.clock()
        return true
    end
    return false
end

-- เช็คว่าจุดนี้อยู่ใน (หรือใกล้) Safe Zone หรือไม่
local function isSafeZoneAt(pos, margin)
    for _, z in ipairs(S.safeZones) do if (z.pos - pos).Magnitude < CFG.SafeZoneRadius + (margin or 0) then return true end end
    return false
end

-- SCAN
local function scanTargets()
    S.targets = {}; S.safeZones = {}
    local _, _, hrp = getChar()
    local origin = hrp and hrp.Position or Vector3.zero
    for inst in pairs(WorldIndex.safeZones) do
        if not inst.Parent then indexRemove(inst) else
            local pos = getPosition(inst)
            if pos and (pos - origin).Magnitude <= 300 then table.insert(S.safeZones, { pos = pos, name = inst.Name }) end
        end
    end
    for inst in pairs(WorldIndex.enemies) do
        if not inst.Parent then indexRemove(inst) else
            local hum = inst:FindFirstChildOfClass("Humanoid")
            local pos = getPosition(inst)
            if hum and hum.Health > 0 and pos and (pos - origin).Magnitude <= CFG.ScanRadius then
                table.insert(S.targets, { inst = inst, boss = isBoss(inst) })
            end
        end
    end
    S.lastScan = os.clock()
end
local function pickTarget()
    local _, _, hrp = getChar(); if not hrp then return nil end
    local pf = perf()
    local now, best, bestScore = os.clock(), nil, -math.huge
    for _, t in ipairs(S.targets) do
        local inst = t.inst
        -- Full Auto uses one target pool: bosses and normal enemies are both
        -- eligible. Bosses are prioritized by score instead of being a
        -- mutually-exclusive MODE: BOSS filter.
        if inst and inst.Parent and (S.targetFailUntil[inst] or 0) <= now then
            local hum = inst:FindFirstChildOfClass("Humanoid")
            local pos = hum and hum.Health > 0 and getPosition(inst) or nil
            if pos and not isSafeZoneAt(pos, 6) then
                local dist = (pos - hrp.Position).Magnitude
                local visible = pf.los and hasLineOfSight(hrp.Position, inst)
                local score = -dist + (t.boss and 250 or 0) + (visible and 35 or 0)
                if inst == S.target then score += 80 end
                if score > bestScore then best, bestScore = inst, score end
            end
        end
    end
    if best then S.targetLockUntil = now + 2 end
    return best
end
local function targetAlive(inst)
    if not inst or not inst.Parent then return false end
    local hum = inst:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

-- MOVEMENT
local function getBehindPoint(inst)
    local root = inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChildWhichIsA("BasePart")
    if not root then return nil end
    local radius = CFG.BehindOffset
    pcall(function() local e = inst:GetExtentsSize(); radius = math.max(e.X, e.Z) * 0.5 + CFG.BehindOffset end)
    local look = root.CFrame.LookVector; look = Vector3.new(look.X, 0, look.Z)
    if look.Magnitude < 0.01 then look = Vector3.new(0, 0, 1) end
    look = look.Unit
    local right = Vector3.new(-look.Z, 0, look.X)
    local sway = math.sin(os.clock() * 0.6) * (radius * 0.4)
    return root.Position - look * radius + right * sway
end
local function computePath(from, to)
    S.pathGeneration += 1
    S.pathBlocked = false
    local ok = pcall(function() agentPath:ComputeAsync(from, to) end)
    if ok and agentPath.Status == Enum.PathStatus.Success then
        local w = agentPath:GetWaypoints()
        if #w > 1 then S.pathFailCount = 0; return w end
    end
    S.pathFailCount += 1
    return nil
end
connect(agentPath.Blocked, function(blockedIndex)
    if S.pathPoints and blockedIndex >= S.pathIndex then S.pathBlocked = true end
end)
local function getSmoothPoint(wps, si, fromPos)
    local rem = CFG.LookAhead; local prev = fromPos
    for i = si, #wps do
        local wp = wps[i].Position; local seg = (wp - prev).Magnitude
        if seg >= rem then return prev:Lerp(wp, rem / math.max(seg, 0.001)) end
        rem -= seg; prev = wp
    end
    return prev
end
local function directMoveTo(goal)
    local _, hum, hrp = getChar(); if not hum or not hrp then return end
    local flat = goal - hrp.Position; flat = Vector3.new(flat.X, 0, flat.Z)
    if flat.Magnitude < 0.5 then return end
    local dir = flat.Unit
    if S.moveDir then local b = S.moveDir:Lerp(dir, 0.25); if b.Magnitude > 0.01 then dir = b.Unit end end

    -- ลองหลายมุม โดยให้ความสำคัญกับพื้นราบ (โหมด LITE/ULTRA ลองมุมน้อยลงเพื่อลด raycast)
    local chosen, bestScore = nil, -math.huge
    for _, ang in ipairs(perf().angles) do
        local r = math.rad(ang)
        local rot = Vector3.new(dir.X * math.cos(r) - dir.Z * math.sin(r), 0, dir.X * math.sin(r) + dir.Z * math.cos(r))
        local score = 0
        if hasSafeFlatGroundAhead(hrp.Position, rot, CFG.EdgeCheckDist) then
            score = 100 - math.abs(ang) * 0.4
        elseif hasGroundAhead(hrp.Position, rot) then
            score = 40 - math.abs(ang) * 0.3
        end
        if score > bestScore then
            bestScore = score
            chosen = rot
        end
    end

    if chosen then
        S.moveDir = chosen
        tryJumpObstacle(hrp, hum, chosen) -- กระโดดข้ามหลุม / ขอนไม้ถ้าจำเป็น
        hum:MoveTo(hrp.Position + chosen * 25)
    else
        S.moveDir = nil
    end
end
local function followPathTo(goal)
    local _, hum, hrp = getChar(); if not hum or not hrp or hum.Health <= 0 then return end
    if S.teleport then pcall(function() hrp.CFrame = CFrame.new(goal + Vector3.new(0, 4, 0)) end); return end
    if S.noclip then directMoveTo(goal); return end
    local now = os.clock()
    local needNew = S.pathBlocked or (not S.pathPoints) or (now - S.pathTime > CFG.PathRefresh) or (not S.pathGoal) or (S.pathGoal - goal).Magnitude > 12
    if needNew then
        local w = computePath(hrp.Position, goal)
        if w then S.pathPoints = w; S.pathIndex = 1; S.pathTime = now; S.pathGoal = goal; S.waypointStarted = now; S.pathBlocked = false
        else
            S.pathPoints = nil
            if S.target and S.pathFailCount >= 3 then S.targetFailUntil[S.target] = now + 8; S.target = nil end
            local f = goal - hrp.Position; f = Vector3.new(f.X, 0, f.Z)
            if f.Magnitude > 1 and hasGroundAhead(hrp.Position, f.Unit) then hum:MoveTo(goal) end
            return
        end
    end
    if not S.pathPoints then return end
    while S.pathIndex < #S.pathPoints and (hrp.Position - S.pathPoints[S.pathIndex].Position).Magnitude < 4 do
        S.pathIndex += 1; S.waypointStarted = now
    end
    if now - S.waypointStarted > math.max(2, CFG.PathRefresh * 3) then
        S.pathPoints = nil; S.pathBlocked = true; return
    end
    for i = S.pathIndex, math.min(S.pathIndex + 2, #S.pathPoints) do
        if S.pathPoints[i].Action == Enum.PathWaypointAction.Jump then
            if os.clock() - S.lastJump > 0.8 then hum.Jump = true; S.lastJump = os.clock() end
            break
        end
    end
    hum:MoveTo(getSmoothPoint(S.pathPoints, S.pathIndex, hrp.Position))
    if S.pathIndex >= #S.pathPoints and (hrp.Position - S.pathPoints[#S.pathPoints].Position).Magnitude < 6 then S.pathPoints = nil end
end
-- ROAM
local function groundExistsAt(pos)
    return workspace:Raycast(pos + Vector3.new(0, 15, 0), Vector3.new(0, -60, 0), makeRayParams(nil)) ~= nil
end
local function pickRoamPoint()
    local _, _, hrp = getChar(); if not hrp then return nil end
    for _ = 1, 14 do
        local a = math.random() * math.pi * 2
        local d = math.random(CFG.RoamMinDist, CFG.RoamMaxDist)
        local c = hrp.Position + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
        if groundExistsAt(c) and not isSafeZoneAt(c, 10) and isFlatGround(c) then
            -- ตรวจสอบว่าไม่มีวัตถุต้องห้ามใกล้จุด
            local nearBad = false
            local check = workspace:Raycast(c + Vector3.new(0, 6, 0), Vector3.new(0, -20, 0), makeRayParams(nil))
            if check and isBadObstacleName(check.Instance.Name) then nearBad = true end
            if not nearBad then return c end
        end
    end
    return nil
end
local function doRoam()
    local _, _, hrp = getChar(); if not hrp then return false end
    local now = os.clock()
    if (not S.roamPoint) or (now > S.roamExpire) or ((S.roamPoint - hrp.Position).Magnitude < CFG.RoamArriveDist) then
        S.roamPoint = pickRoamPoint(); S.roamExpire = now + CFG.RoamPointLife; S.pathPoints = nil
    end
    if S.roamPoint then followPathTo(S.roamPoint); return true end
    return false
end

-- SAFE ZONE ESCAPE (v6.1)
-- หาจุดที่อยู่นอก "ทุก" เซฟโซน (ไม่ใช่แค่โซนที่ใกล้สุด) แล้วเดินไป
-- ถ้าอยู่ในเซฟโซนนานเกิน SafeEscapeTimeout จะวาร์ปไปจุดนั้นเลย
local function pickEscapePoint(origin)
    local R = CFG.SafeZoneRadius
    for _, extra in ipairs({ 12, 40, 80, 140 }) do
        local base = math.random() * math.pi * 2
        local fallback = nil
        for i = 0, 15 do
            local a = base + i * (math.pi / 8)
            local c = origin + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + extra)
            if not isSafeZoneAt(c, 5) then
                local hit = workspace:Raycast(c + Vector3.new(0, 30, 0), Vector3.new(0, -80, 0), makeRayParams(nil))
                if hit then
                    if isFlatGround(hit.Position) and not isBadObstacleName(hit.Instance.Name) then
                        return hit.Position
                    end
                    fallback = fallback or hit.Position
                end
            end
        end
        if fallback then return fallback end
    end
    return nil
end

local respawn
local function escapeSafeZone(zone)
    local _, _, hrp = getChar(); if not hrp then return end
    local now = os.clock()
    S.safeName = zone.name
    if (not S.escapePoint and now >= (S.escapeRetry or 0))
        or (S.escapePoint and (now > S.escapeExpire or (S.escapePoint - hrp.Position).Magnitude < 6)) then
        S.escapePoint = pickEscapePoint(hrp.Position); S.escapeExpire = now + 6; S.pathPoints = nil
        if not S.escapePoint then S.escapeRetry = now + 1 end -- หาจุดไม่เจอ: ลองใหม่ทุก 1 วินาที (ไม่ยิง raycast รัวทุกเฟรม)
    end
    -- อยู่ในเซฟโซนนานเกินไป = เดินไม่ออก -> วาร์ปออก (ถ้าวาร์ปหลายรอบแล้วยังไม่หลุด -> respawn)
    if S.safeTime >= CFG.SafeEscapeTimeout then
        S.safeTime = 0; S.safeWarps += 1
        if S.safeWarps >= 3 then S.safeWarps = 0; respawn("stuck"); return end
        if S.escapePoint then
            local p = S.escapePoint
            pcall(function()
                hrp.CFrame = CFrame.new(p + Vector3.new(0, 4, 0))
                hrp.AssemblyLinearVelocity = Vector3.zero
            end)
            S.escapePoint = nil; S.pathPoints = nil; S.pathGoal = nil; S.moveDir = nil; S.stuckAnchor = nil
            return
        end
    end
    local goal = S.escapePoint
    if not goal then -- ไม่เจอจุดปลอดภัย: ถอยห่างจากโซนที่ใกล้สุดเหมือนเดิม
        local away = hrp.Position - zone.pos; away = Vector3.new(away.X, 0, away.Z)
        if away.Magnitude < 0.5 then away = Vector3.new(1, 0, 0) end
        goal = hrp.Position + away.Unit * (CFG.SafeZoneRadius + 10)
    end
    followPathTo(goal)
end

-- STUCK RECOVERY (วาร์ปไปด้านหลังเป้าหมายใกล้สุดโดยไม่กระโดด)
local function findNearestTarget(origin)
    local nearest, nearestDist = nil, math.huge
    for _, entry in ipairs(S.targets) do
        local inst = entry.inst
        local pos = getPosition(inst)
        if targetAlive(inst) and pos and not isSafeZoneAt(pos, 6) then
            local dist = (pos - origin).Magnitude
            if dist < nearestDist then
                nearest, nearestDist = inst, dist
            end
        end
    end
    return nearest
end

local function startStuckRecovery()
    if S.recovering then return end
    S.recovering = true
    S.recoverStart = os.clock()
    S.stuckTime = 0
    local _, _, hrp = getChar()
    if not hrp then S.recovering = false; return end

    if os.clock() - S.lastScan >= scanInterval() then
        scanTargets()
    end
    if S.inSafeZone then
        local p = pickEscapePoint(hrp.Position)
        if p then
            pcall(function()
                hrp.CFrame = CFrame.new(p + Vector3.new(0, 4, 0))
                hrp.AssemblyLinearVelocity = Vector3.zero
            end)
            S.base.warpSafe += 1 -- P0 baseline: warp หนีเซฟโซนใน startStuckRecovery
            S.pathPoints = nil; S.pathGoal = nil; S.moveDir = nil; S.escapePoint = nil
            S.noActTime = 0; S.safeTime = 0; S.stuckAnchor = nil
            S.recovering = false
            return
        end
    end
    local target = findNearestTarget(hrp.Position)
    if target then
        local warpPos = getBehindPoint(target) or getPosition(target)
        if warpPos then
            pcall(function()
                local flatTarget = getPosition(target)
                local lookAt = flatTarget and Vector3.new(flatTarget.X, warpPos.Y, flatTarget.Z) or warpPos + Vector3.new(0, 0, -1)
                hrp.CFrame = CFrame.lookAt(warpPos + Vector3.new(0, 2.5, 0), lookAt)
                hrp.AssemblyLinearVelocity = Vector3.zero
            end)
            S.base.warpMob += 1 -- P0 baseline: warp ไปหลังมอนใน startStuckRecovery
            S.target = target
            S.pathPoints = nil
            S.pathGoal = nil
            S.moveDir = nil
            S.noActTime = 0
            S.recovering = false
            return
        end
    end

    -- หากไม่มีมอนหรือบอสใน index ให้ใช้ respawn เป็น fallback โดยไม่กระโดด
    S.recovering = false
    respawn("stuck")
end

-- RESPAWN
respawn = function(reason)
    local now = os.clock()
    if now - S.lastRespawn < CFG.RespawnCooldown then return end
    S.lastRespawn = now; S.respawnCount += 1
    -- P0 baseline: แยกสาเหตุ respawn (idle = ว่างงาน, stuck = หลุดติด/เซฟโซน)
    if reason == "idle" then S.base.idleRespawns += 1
    elseif reason == "stuck" then S.base.stuckRespawns += 1 end
    S.stuckTime = 0; S.noActTime = 0; S.target = nil; S.pathPoints = nil; S.moveDir = nil; S.roamPoint = nil
    S.recovering = false; S.stuckAnchor = nil; S.escapePoint = nil; S.safeTime = 0

    local char, hum, hrp = getChar(); if not char then return end

    local r = resolve({ "ReplicatedStorage", "AntRemotes", "Respawn" }) or resolve({ "ReplicatedStorage", "AntRemotes", "Reset" })
    if r then pcall(fireRemote, r, {}) end

    task.delay(0.5, function()
        local c, h, root = getChar()
        if root and h and h.Health > 0 then
            local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
            if spawn then
                root.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
            else
                root.CFrame = root.CFrame + Vector3.new(0, 50, 0)
            end
            S.pathPoints = nil; S.moveDir = nil
        end
    end)
end

local function checkStuck(dt, active)
    if S.recovering then return end -- ถ้ากำลัง Recovery อยู่ ไม่ต้องเช็ค Stuck ซ้ำ
    local _, hum, hrp = getChar(); if not hrp then return end
    local now = os.clock()
    S.lastPos = hrp.Position
    if not active then S.stuckTime = 0; S.stuckAnchor = nil; return end
    if not S.stuckAnchor then S.stuckAnchor = hrp.Position; S.stuckAnchorT = now; return end
    local elapsed = now - S.stuckAnchorT
    if elapsed < CFG.StuckWindow then return end
    -- วัด "ระยะสุทธิ" ที่ขยับได้ในช่วงเวลา (เดินไป-กลับ/สั่น/ไถลอยู่ที่เดิม จะไม่ถูกนับว่าคืบหน้า)
    local progress = (hrp.Position - S.stuckAnchor).Magnitude
    S.stuckAnchor = hrp.Position; S.stuckAnchorT = now
    if progress < CFG.StuckMinProgress then
        S.base.stuckEvents += 1 -- P0 baseline: 1 เหตุการณ์/หน้าต่างที่คืบหน้า < StuckMinProgress
        S.stuckTime += elapsed
        if S.stuckTime >= CFG.RespawnTime then
            -- วาร์ปออกจากเซฟโซน/ไปด้านหลังมอน-บอสใกล้สุด แทนการกระโดดหรือดีดขึ้นฟ้า
            startStuckRecovery()
        elseif S.stuckTime >= CFG.StuckClearTime then
            S.pathPoints = nil; S.pathGoal = nil; S.moveDir = nil; S.escapePoint = nil
        end
    else S.stuckTime = 0 end
end

-- AUTO COLLECT (Buff/Orb)
local function autoCollectTick()
    local c = resolve({ "ReplicatedStorage", "AntRemotes", "Collect" })
    if not c then return end
    local _, _, hrp = getChar()
    local origin = hrp and hrp.Position or nil
    local ids, seen = {}, {}
    for v in pairs(WorldIndex.collectibles) do
        if not v.Parent then
            -- P0 baseline: ชิ้นที่เคยยิง Collect แล้วหายจากโลก = เก็บสำเร็จจริง
            if S.baseFiredInst[v] then S.base.collectGone += 1; S.baseFiredInst[v] = nil end
            indexRemove(v)
        else
            local pos = getPosition(v)
            local inRange = not origin or (pos and (pos - origin).Magnitude <= CFG.ScanRadius)
            if inRange then
                -- Different games expose collectible IDs either as an
                -- attribute, a numeric name, or a number embedded in the
                -- instance name. Prefer attributes, then fall back to name.
                local id = v:GetAttribute("ID") or v:GetAttribute("Id") or v:GetAttribute("id")
                id = tonumber(id) or tonumber(v.Name) or tonumber(string.match(v.Name, "%d+"))
                if id and not seen[id] then
                    seen[id] = true
                    table.insert(ids, id)
                    S.baseFiredInst[v] = id -- P0 baseline: จำว่าชิ้นนี้ถูกยิง Collect
                    -- census: จับคู่ ID กับชื่อ Instance (Collect ส่งแต่ตัวเลข ID ไม่มีชื่อ)
                    local rec = Census.items[id]
                    if not rec and Census.nItems < 500 then
                        rec = { name = string.sub(v.Name, 1, 60), n = 0 }; Census.items[id] = rec; Census.nItems += 1
                    end
                    if rec then rec.n += 1 end
                end
            end
        end
    end
    if #ids > 0 then
        S.base.collectFired += #ids -- P0 baseline: นับ ID ที่ยิง (ยังไม่ยืนยันผล)
        pcall(fireRemote, c, { ids })
    end
end

-- ============================================================
-- WORM COLLECT (v6.4): AntRemotes.CollectWorm แยกจาก Collect ปกติ
--  * ตาม LOG: CollectWorm ถูกเรียกด้วยตัวเลข ID ครั้งละ 1 ค่า -> ยิงทีละ ID (ไม่ใช่ชุด ID แบบ Collect)
--  * ยิงเฉพาะ ID ที่อ่านได้จากหนอนจริงใน Workspace (Attribute ID/Id/id/WormId หรือชื่อเป็นตัวเลข) ไม่เดา ID
--  * รูปแบบ/เงื่อนไขฝั่งเซิร์ฟเวอร์ยังไม่ยืนยัน -> ดูสถานะที่หน้า HOME (Worms: seen/sent/no-id)
-- ============================================================
local wormTries, wormLast = {}, {}

local function wormId(inst)
    local function try(o)
        local id = o:GetAttribute("ID") or o:GetAttribute("Id") or o:GetAttribute("id")
            or o:GetAttribute("WormId") or o:GetAttribute("WormID")
        return tonumber(id) or tonumber(o.Name) or tonumber(string.match(o.Name, "%d+"))
    end
    local id = try(inst)
    if id then return id end
    local par = inst.Parent
    if par and par ~= workspace and par:IsA("Model") and matchKeyword(string.lower(par.Name), CFG.WormKeywords) then
        return try(par)
    end
    return nil
end

local function wormTick(now)
    local r = resolve({ "ReplicatedStorage", "AntRemotes", "CollectWorm" })
    if not r then return end
    local _, _, hrp = getChar(); if not hrp then return end
    local origin = hrp.Position
    local present, usedIds = {}, {}
    local seenCount, noId, sent = 0, 0, 0
    for inst in pairs(WorldIndex.worms) do
        if not inst.Parent then indexRemove(inst) else
            local pos = getPosition(inst)
            if pos then
                seenCount += 1
                local id = wormId(inst)
                if not id then
                    noId += 1
                    -- P0 baseline: นับหนอน no-id ตัวละครั้ง (ไม่ซ้ำทุก tick)
                    if not S.baseWormNoId[inst] then S.baseWormNoId[inst] = true; S.base.wormNoId += 1 end
                else
                    present[id] = true
                    if Census.worms[id] == nil and Census.nWorms < 500 then
                        Census.worms[id] = string.sub(inst.Name, 1, 60); Census.nWorms += 1
                    end
                    local dist = (pos - origin).Magnitude
                    if dist <= CFG.WormRange and not usedIds[id] and sent < CFG.WormPerTick
                        and (wormTries[id] or 0) < CFG.WormMaxTries
                        and now - (wormLast[id] or -1000) >= CFG.WormRefire then
                        usedIds[id] = true; sent += 1
                        wormLast[id] = now
                        if dist <= CFG.WormCloseRange then wormTries[id] = (wormTries[id] or 0) + 1 end
                        pcall(function() r:FireServer(id) end)
                        S.wormSent += 1
                    end
                end
            end
        end
    end
    -- ID ที่หายไปจากโลกแล้ว (เก็บสำเร็จ) -> ล้างสถิติ เผื่อเกมใช้ ID เดิมซ้ำกับหนอนตัวใหม่
    for id in pairs(wormTries) do if not present[id] then wormTries[id] = nil; wormLast[id] = nil end end
    S.wormSeen = seenCount; S.wormNoId = noId
end

-- เป้าหมายเดินไปหาหนอนช่วงฝนหนอน: หนอนที่ใกล้สุด (มี ID, ยังไม่ถึงเพดานจำนวนครั้ง, ไม่อยู่ในเซฟโซน)
local function wormGoalPos(origin, now)
    if not CFG.WormSeek or not (S.fullAuto or S.autoWorm) or now >= S.wormRainUntil then S.wormGoal = nil; return nil end
    if now - S.wormGoalAt < 0.5 then return S.wormGoal end
    S.wormGoalAt = now
    local best, bestD
    for inst in pairs(WorldIndex.worms) do
        if inst.Parent then
            local pos = getPosition(inst)
            if pos then
                local d = (pos - origin).Magnitude
                local id = wormId(inst)
                if id and d <= CFG.WormSeekRange and (wormTries[id] or 0) < CFG.WormMaxTries
                    and not isSafeZoneAt(pos, 6) and (not bestD or d < bestD) then
                    best, bestD = pos, d
                end
            end
        end
    end
    S.wormGoal = best
    return best
end

-- HUNT
-- F2: ห้าม Evolve กลางสู้/กำลังฟื้น และเว้นช่วงหลังฝนหนอน/บอสลง
local function evolveHeld(now)
    if not S.running or S.recovering then return true end
    if S.target and targetAlive(S.target) and isBoss(S.target) then return true end -- P0 fix: เดิมบล็อกทุกเป้า ทำให้ Evolve ไม่ยิงใน Full Auto
    local hold = CFG.EvolveHoldDuringBossOrWorm
    if hold > 0 then
        if now < S.wormRainUntil + hold then return true end
        if S.bossDownMsg and now - S.bossDownAt < hold then return true end
    end
    return false
end

-- SURVIVE (P0.5): ส่วนที่เรียก resolve/getChar/นำทาง ต้องอยู่หลังฟังก์ชันเหล่านั้นถูกประกาศ จึงแยกจาก block ด้านบน
function Death.onDied(pkt)
    if not S.running then return end
    if not Death.sample then Death.sample = dumpPacket(pkt) end
    Death.record("remote")
    if not Death.respawnOn or not (S.fullAuto or S.huntOn) then return end
    Death.token += 1
    local token = Death.token
    task.spawn(function()
        task.wait(CFG.DeathRespawnDelay)
        for _ = 1, CFG.DeathRespawnTries do
            if not S.running or token ~= Death.token or not Death.dead then return end
            local r = resolve({ "ReplicatedStorage", "AntRemotes", "Respawn" })
            if r then pcall(function() r:FireServer() end); Death.respawnSent += 1 end
            task.wait(CFG.DeathRespawnRetry)
        end
    end)
end
function Claim.call(name, ...)
    local r = resolve({ "ReplicatedStorage", "AntRemotes", name })
    if not r or not r:IsA("RemoteFunction") then return false end
    local args = { ... }
    Claim.tried += 1
    local ok, res = pcall(function() return r:InvokeServer(unpack(args)) end)
    if not Claim.samples[name] then
        local a = {}
        for i, v in ipairs(args) do a[i] = tostring(v) end
        Claim.samples[name] = { args = table.concat(a, ","), ok = ok, ret = dumpPacket(res) }
    end
    return ok
end
function Claim.cycle(passOnly)
    Claim.busy = true
    task.spawn(function()
        local before = Claim.rewards
        pcall(function()
            local function alive() return S.running and Claim.on and not Death.dead and not Flee.active end
            if not alive() then return end
            Claim.call("PassAction", "claimAll"); task.wait(CFG.ClaimGap)
            if passOnly then return end
            for _, id in ipairs(CFG.ClaimQuestIds) do
                if not alive() then return end
                Claim.call("ClaimQuest", id); task.wait(CFG.ClaimGap)
            end
            for _, key in ipairs(CFG.ClaimRecordKeys) do
                for _ = 1, CFG.ClaimRecordMaxTiers do
                    if not alive() then return end
                    local t0 = Claim.celebrateAt
                    Claim.call("ClaimRecord", key); task.wait(CFG.ClaimGap)
                    if Claim.celebrateAt <= t0 then break end -- ไม่มี Celebrate ตามมา = ไม่มีอะไรให้เคลมแล้ว
                end
            end
            if os.clock() - Claim.lastDaily >= CFG.ClaimDailyInterval then
                Claim.lastDaily = os.clock(); Claim.call("ClaimDaily")
            end
        end)
        Claim.busy = false
        if Claim.rewards > before then print(("[NEWTJ] claim: +%d reward events"):format(Claim.rewards - before)) end
    end)
end
function Claim.tick(now)
    if not Claim.on or Claim.busy or not (S.fullAuto or S.huntOn) then return end
    if Death.dead or Flee.active then return end
    local _, hum = getChar()
    if not hum or hum.Health <= 0 then return end
    if Claim.passPending then Claim.passPending = false; Claim.cycle(true); return end
    if now - Claim.lastCycle >= CFG.ClaimInterval then Claim.lastCycle = now; Claim.cycle(false) end
end

function Flee.threats(origin)
    local out = {}
    for _, t in ipairs(S.targets) do
        local inst = t.inst
        if inst and inst.Parent and targetAlive(inst) then
            local pos = getPosition(inst)
            if pos then
                local d = (pos - origin).Magnitude
                if d <= CFG.FleeThreatRadius then out[#out + 1] = { inst = inst, pos = pos, d = d } end
            end
        end
    end
    return out
end
function Flee.pick(origin, threats)
    local cx, cz = 0, 0
    for _, t in ipairs(threats) do cx += t.pos.X; cz += t.pos.Z end
    local away
    if #threats > 0 then away = Vector3.new(origin.X - cx / #threats, 0, origin.Z - cz / #threats) end
    if not away or away.Magnitude < 1 then
        local a = math.random() * math.pi * 2
        away = Vector3.new(math.cos(a), 0, math.sin(a))
    end
    away = away.Unit
    local best, bestScore
    for i = -5, 5 do
        local r = math.rad(i * 30)
        local dir = Vector3.new(away.X * math.cos(r) - away.Z * math.sin(r), 0, away.X * math.sin(r) + away.Z * math.cos(r))
        local c = origin + dir * CFG.FleeDistance
        local hit = workspace:Raycast(c + Vector3.new(0, 30, 0), Vector3.new(0, -80, 0), makeRayParams(nil))
        if hit and not isSafeZoneAt(hit.Position, 10) then
            local minD = math.huge
            for _, t in ipairs(threats) do
                local d = (hit.Position - t.pos).Magnitude
                if d < minD then minD = d end
            end
            if minD == math.huge then minD = CFG.FleeDistance end
            local score = minD - math.abs(i) * 4
            if isFlatGround(hit.Position) then score += 10 end
            if not bestScore or score > bestScore then best, bestScore = hit.Position, score end
        end
    end
    return best or (origin + away * CFG.FleeDistance)
end
function Flee.tick(hum, hrp, dt)
    if not Flee.on then Flee.active = false; return false end
    local now = os.clock()
    local hp = Flee.read(hum.Parent, hum)
    if hp then Flee.sample(hp, now) end
    local threats = Flee.threats(hrp.Position)
    if not Flee.active then
        if hp and #threats > 0 and Flee.danger() and now - Flee.endedAt >= 0.5 then
            Flee.active = true; Flee.startedAt = now; Flee.untilT = now + CFG.FleeMaxTime; Flee.point = nil
            Flee.count += 1
            if Flee.count <= 5 then print(("[NEWTJ] FLEE hp=%.0f/%.0f (%s)"):format(hp, Flee.maxHp, Flee.src)) end
        else
            return false
        end
    end
    Flee.sec += dt
    S.target = nil
    for _, t in ipairs(threats) do S.targetFailUntil[t.inst] = now + CFG.FleeAvoidTime end
    if now >= Flee.untilT or (#threats == 0 and now - Flee.startedAt >= CFG.FleeMinTime) then
        Flee.active = false; Flee.endedAt = now; Flee.point = nil; S.pathPoints = nil
        return false
    end
    if (not Flee.point) or now - Flee.pickedAt > 1.5 or (Flee.point - hrp.Position).Magnitude < 8 then
        Flee.point = Flee.pick(hrp.Position, threats); Flee.pickedAt = now; S.pathPoints = nil
    end
    followPathTo(Flee.point)
    return true
end

local function huntTick(dt)
    local _, hum, hrp = getChar(); if not hum or not hrp or hum.Health <= 0 then return end
    if S.fullAuto or S.huntOn then S.base.farmSec += dt end -- P0 baseline: นาทีที่ฟาร์มจริง
    pcall(function() hum.WalkSpeed = math.clamp(S.speed, CFG.SpeedMin, CFG.SpeedMax) end)
    if S.noclip then applyNoclip() end
    if os.clock() - S.lastScan >= scanInterval() then scanTargets() end

    local moving = false
    local goalDist, forceFast = nil, false -- ใช้คำนวณความเร็วอัตโนมัติ
    local busy = false -- ยืนรอเก็บหนอนอยู่ (ไม่ถือว่าว่างงาน)
    if S.fullAuto or S.huntOn then
        local fleeing = Flee.tick(hum, hrp, dt)
        local zone, zd
        for _, z in ipairs(S.safeZones) do
            local d = (z.pos - hrp.Position).Magnitude
            if d < CFG.SafeZoneRadius and (not zd or d < zd) then zone, zd = z, d end
        end
        S.inSafeZone = zone ~= nil
        if fleeing then
            moving = true; forceFast = true -- กำลังเดินหนี (Flee.tick สั่งเดินแล้ว)
        elseif zone then
            S.target = nil; S.safeTime += dt
            escapeSafeZone(zone); moving = true; forceFast = true
        else
            S.safeTime = 0; S.safeWarps = 0; S.escapePoint = nil
            local wp = wormGoalPos(hrp.Position, os.clock())
            if wp and not (S.target and isBoss(S.target)) then
                -- ฝนหนอน: ไปเก็บหนอนก่อนมอนธรรมดา (บอสยังมาก่อน)
                S.target = nil
                if S.wormGoalPrev ~= wp then S.pathPoints = nil; S.wormGoalPrev = wp end
                local dW = (wp - hrp.Position).Magnitude
                if dW <= 6 then
                    hum:MoveTo(hrp.Position); busy = true -- ถึงตัวหนอนแล้ว: หยุดรอให้ CollectWorm ทำงาน (ไม่วิ่งเลยตัว)
                else
                    moving = true; goalDist = dW
                    followPathTo(wp)
                end
            else
            if not targetAlive(S.target) then
                S.target = pickTarget(); S.pathPoints = nil
            elseif os.clock() >= S.targetLockUntil then
                local candidate = pickTarget()
                if candidate and candidate ~= S.target then S.base.targetSwitch += 1; S.target = candidate; S.pathPoints = nil end
            end
            if S.target then
                local tPos = getPosition(S.target)
                if tPos then
                    if (tPos - hrp.Position).Magnitude <= CFG.AttackRange then
                        hum:MoveTo(hrp.Position); faceTowards(hrp, tPos)
                    else moving = true; goalDist = (tPos - hrp.Position).Magnitude; followPathTo(getBehindPoint(S.target) or tPos) end
                end
            elseif S.roamOn then
                moving = doRoam()
                if moving and S.roamPoint then goalDist = (S.roamPoint - hrp.Position).Magnitude end
            end
            end
        end
        checkStuck(dt, moving)
        if not moving and not S.target and not S.inSafeZone and not busy then
            S.noActTime += dt
            if S.noActTime >= CFG.IdleRespawnTime then respawn("idle") end
        else S.noActTime = 0 end
    else
        Flee.active = false
        S.target = nil; S.inSafeZone = false
        if S.roamOn then
            local roaming = doRoam()
            if roaming and S.roamPoint then goalDist = (S.roamPoint - hrp.Position).Magnitude end
            checkStuck(dt, roaming)
        else checkStuck(dt, false) end
    end

    -- AUTO SPEED: ไกลเป้า = เร็ว, ใกล้เป้า = ช้าลง (กันพุ่งเลย), หนีเซฟโซน = เร็วสุด; ไม่เกินช่วง SpeedMin..SpeedMax
    do
        local desired = S.speed
        if forceFast then desired = CFG.SpeedMax
        elseif goalDist then desired = CFG.SpeedMin + goalDist * 0.5 end
        desired = math.clamp(desired, CFG.SpeedMin, CFG.SpeedMax)
        S.speed = math.clamp(S.speed + (desired - S.speed) * math.min(1, dt * 4), CFG.SpeedMin, CFG.SpeedMax)
    end

    local now = os.clock()

    -- =========================================================
    -- Bite + Move / Ability (พารามิเตอร์ตาม Spy 2026-12-04)
    -- Move:FireServer(Vector3, nil)  เซิร์ฟเวอร์เลือกสกิลที่ใส่ (Foxfire, Roots, Pounce, Swarm, BlackHole)
    -- Ability:FireServer(Vector3, nil) สำหรับช่อง Ability เช่น Stomp
    -- =========================================================
    -- Bite
    if (S.fullAuto or S.biteOn) and not Flee.active then
        if now - (S.lastFire.Bite or 0) >= CFG.BiteInterval then
            local b = resolve({ "ReplicatedStorage", "AntRemotes", "Bite" })
            if b then
                local targetId = nil
                if S.target and S.target.Parent then
                    local id = S.target:GetAttribute("ID")
                        or S.target:GetAttribute("Id")
                        or S.target:GetAttribute("NetworkId")
                        or S.target:GetAttribute("networkId")
                    id = tonumber(id)
                    if id and id < 0 then targetId = id end
                end
                pcall(function()
                    if targetId then
                        b:FireServer(targetId)
                    else
                        b:FireServer(nil)
                    end
                end)
                S.lastFire.Bite = now
                if not targetId then S.base.biteNil += 1 end -- P0 baseline: นับ Bite(nil) — ยังยิงเหมือนเดิม (A/B ใน Phase 2)
            end
        end
    end

    -- Move skill (Q): FireServer(direction, nil) ตามสปาย — ระยะตามสกิลที่ MoveFx ตอบกลับ
    if (S.fullAuto or S.skillOn) and not Flee.active then
        if now - (S.lastFire.Move or 0) >= CFG.MoveInterval then
            local m = resolve({ "ReplicatedStorage", "AntRemotes", "Move" })
            local book = SKILL_BOOK[S.moveSkill or ""]
            local range = (book and book.range) or S.skillRange or CFG.SkillRange
            if m and targetAlive(S.target) then
                local tPos = getPosition(S.target)
                if tPos and (tPos - hrp.Position).Magnitude <= range then
                    faceTowards(hrp, tPos)
                    local direction = skillDirection(book, hrp, tPos)
                    S.pendingMoveDir = direction
                    S.pendingMoveAt = now
                    pcall(function() m:FireServer(direction, nil) end)
                    S.lastFire.Move = now
                end
            end
        end
    end

    -- Evolve
    if not evolveHeld(now) and S.autoEvolve and now >= S.evolvePausedUntil and now - (S.lastFire.Evolve or 0) >= CFG.EvolveInterval then
        local e = resolve({ "ReplicatedStorage", "AntRemotes", "Evolve" })
        if e then task.spawn(function() pcall(function() e:InvokeServer() end) end); S.lastFire.Evolve = now end
    end

    -- Buff collection
    if S.fullAuto or S.autoCollect then
        if now - (S.lastFire.Collect or 0) >= CFG.CollectInterval then
            autoCollectTick()
            S.lastFire.Collect = now
        end
    end

    -- Worm collection (CollectWorm) - ถี่ขึ้นเมื่อมีประกาศฝนหนอน
    if S.fullAuto or S.autoWorm then
        local wormEvery = (now < S.wormRainUntil) and CFG.WormInterval or (CFG.WormInterval * 2.5)
        if now - (S.lastFire.Worm or 0) >= wormEvery then
            S.lastFire.Worm = now
            wormTick(now)
        end
    end

    -- Ability (Stomp และสกิลช่อง Ability): ยิงเฉพาะรีโมต Ability ไม่เดา Lightning/Zap
    if (S.fullAuto or S.autoAbility) and not Flee.active then
        if now - (S.lastFire.ChainLight or 0) >= (CFG.ChainLightInterval or 2.0) then
            local r = resolve({ "ReplicatedStorage", "AntRemotes", "Ability" })
            local book = SKILL_BOOK[S.abilitySkill or ""] or SKILL_BOOK.Stomp
            local range = (book and book.range) or S.abilityRange or 138
            if r and targetAlive(S.target) then
                local tPos = getPosition(S.target)
                if tPos and (tPos - hrp.Position).Magnitude <= range then
                    local direction = skillDirection(book, hrp, tPos)
                    pcall(function() r:FireServer(direction, nil) end)
                    S.lastFire.ChainLight = now
                end
            end
        end
    end

    -- Fly
    if S.fullAuto or S.autoFly then
        if now - (S.lastFire.Fly or 0) >= CFG.FlyInterval then
            local f = resolve({ "ReplicatedStorage", "AntRemotes", "Fly" })
            if f then pcall(fireRemote, f, {}); S.lastFire.Fly = now end
        end
    end

    -- AimLock
    if S.fullAuto or S.autoAimLock then
        if now - (S.lastFire.AimLock or 0) >= CFG.AimLockInterval then
            local al = resolve({ "ReplicatedStorage", "AntRemotes", "AimLock" })
            if al then pcall(fireRemote, al, {}); S.lastFire.AimLock = now end
        end
    end
end

-- ============================================================
-- ROBUX GUARD (v6.2): ปิดหน้าต่างขอซื้อ Robux อัตโนมัติ
--  * "ไม่เคย" กดปุ่ม Buy / ไม่คลิกตามพิกัด / ไม่ซ่อน UI ของ Roblox (การซ่อน UI ทำให้กดซื้อพลาดได้)
--  * ปิดด้วยวิธีเปิด-ปิดเมนู Inspect ผ่าน GuiService (วิธีที่นักพัฒนาใช้ปิดหน้าต่างซื้อ)
--  * ตรวจว่าหน้าต่างเปิดอยู่จากข้อความที่มองเห็นใน CoreGui (ต้องให้ executor อ่าน CoreGui ได้)
-- ============================================================
local GuiService = game:GetService("GuiService")

-- true/false = หน้าต่างซื้อเปิดอยู่ไหม, nil = ตรวจไม่ได้
local function robuxPromptOpen()
    local ok, result = pcall(function()
        local core = game:GetService("CoreGui")
        for _, root in ipairs(core:GetChildren()) do
            if string.find(string.lower(root.Name), "purchase", 1, true) and not (root:IsA("ScreenGui") and not root.Enabled) then
                for _, d in ipairs(root:GetDescendants()) do
                    if (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Text ~= "" and d.Visible and d.AbsoluteSize.X > 0 then
                        local shown, anc = true, d.Parent
                        while anc and anc ~= root do
                            if anc:IsA("GuiObject") and not anc.Visible then shown = false; break end
                            anc = anc.Parent
                        end
                        if shown then return true end
                    end
                end
            end
        end
        return false
    end)
    if ok then return result end
    return nil
end

-- กดได้เฉพาะปุ่ม Cancel / Close / X เท่านั้น (ห้ามกดปุ่ม Buy / Confirm เด็ดขาด) และไม่คลิกตามพิกัด
local function findCancelButton(root)
    local best, bestScore = nil, 0
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("GuiButton") and d.Visible then
            local name = string.lower(d.Name)
            local label = d:IsA("TextButton") and string.lower(d.Text) or ""
            local score = 0
            if string.find(name, "cancel", 1, true) or label == "cancel" then score = 3
            elseif string.find(name, "close", 1, true) or label == "close" then score = 3
            elseif name == "x" or label == "x" then score = 2 end
            if score > bestScore then best, bestScore = d, score end
        end
    end
    return best
end

local function pressButton(btn)
    local fired = false
    if type(getconnections) == "function" then
        for _, sig in ipairs({ btn.Activated, btn.MouseButton1Click, btn.MouseButton1Up }) do
            pcall(function()
                for _, c in ipairs(getconnections(sig)) do
                    pcall(function() c:Fire() end)
                    fired = true
                end
            end)
        end
    end
    if not fired and type(firesignal) == "function" then
        pcall(firesignal, btn.Activated)
        pcall(firesignal, btn.MouseButton1Click)
        fired = true
    end
    return fired
end

local function closeRobuxPrompt()
    task.spawn(function()
        local pressed = false
        pcall(function()
            local core = game:GetService("CoreGui")
            for _, root in ipairs(core:GetChildren()) do
                if string.find(string.lower(root.Name), "purchase", 1, true) then
                    local btn = findCancelButton(root)
                    if btn and pressButton(btn) then pressed = true end
                end
            end
        end)
        if not pressed then -- ไม่เจอปุ่ม: ใช้วิธีเดิม (เปิด-ปิดเมนู Inspect)
            pcall(function()
                GuiService:InspectPlayerFromUserId(1)
                GuiService:CloseInspectMenu()
            end)
        end
    end)
end

-- บล็อกที่ต้นทาง: ดักคำสั่งเด้งหน้าต่างซื้อของ MarketplaceService (ต้องมี hookfunction) โดยไม่แตะ UI ของ Roblox เลย
do
    local MarketplaceService = game:GetService("MarketplaceService")
    local methods = {
        "PromptProductPurchase", "PromptPurchase", "PromptGamePassPurchase",
        "PromptBundlePurchase", "PromptSubscriptionPurchase", "PromptPremiumPurchase",
    }
    if type(hookfunction) == "function" then
        local wrap = (type(newcclosure) == "function") and newcclosure or function(f) return f end
        for _, name in ipairs(methods) do
            pcall(function()
                local original = MarketplaceService[name]
                if type(original) ~= "function" then return end
                local old
                old = hookfunction(original, wrap(function(self, ...)
                    if S.robuxGuard and S.running and self == MarketplaceService then
                        local now = os.clock()
                        S.robuxClosed += 1
                        if now - (S.lastFire.Evolve or -1000) < 8 then S.evolvePausedUntil = now + CFG.EvolvePauseAfterPrompt end
                        return
                    end
                    return old(self, ...)
                end))
                S.hookCount += 1
            end)
        end
    end
end

local function robuxGuardTick()
    if not S.robuxGuard then S.guardState = "OFF"; return end
    local now = os.clock()
    if now < S.guardPausedUntil then S.guardState = "PAUSED"; return end
    if now - S.guardLast < 0.5 then return end
    S.guardLast = now
    local open = robuxPromptOpen()
    if open == nil then S.guardState = "N/A"; return end
    if not open then S.guardState = "ON"; S.guardWasOpen = false; return end
    S.guardState = "CLOSING"
    if not S.guardWasOpen then
        S.guardWasOpen = true; S.robuxClosed += 1
        -- หน้าต่างเด้งหลังสคริปต์กด Evolve ไม่นาน = Evolve ต้องใช้ Robux -> พัก Auto evolve
        if now - (S.lastFire.Evolve or -1000) < 8 then S.evolvePausedUntil = now + CFG.EvolvePauseAfterPrompt end
        -- กันตรวจผิดแล้วปิดรัว: เกิน 15 ครั้งใน 30 วินาที = พัก guard 30 วินาที
        table.insert(S.guardHits, now)
        while #S.guardHits > 0 and now - S.guardHits[1] > 30 do table.remove(S.guardHits, 1) end
        if #S.guardHits >= 15 then S.guardHits = {}; S.guardPausedUntil = now + 30 end
    end
    closeRobuxPrompt()
end

-- ============================================================
-- AUTO REJOIN (v6.2): หลุด/โดนเตะ -> กลับเซิร์ฟเวอร์เดิม (JobId เดิม)
--  * ลองห้องเดิมก่อน 3 ครั้ง ไม่ได้ค่อยสุ่มห้องสาธารณะ (ห้องส่วนตัวจะลองห้องเดิมเท่านั้น)
--  * ลองไม่เกิน CFG.RejoinMaxTries ครั้งต่อการหลุด 1 ครั้ง (ถูกแบนจะไม่วนซ้ำไม่จบ)
--  * สคริปต์ต้องรันใหม่หลังเข้าห้อง: ใช้ autoexec หรือใส่โค้ดโหลดใน CFG.RejoinReloadCode
-- ============================================================
do
    local TeleportService = game:GetService("TeleportService")
    local NetworkClient = nil
    pcall(function() NetworkClient = game:GetService("NetworkClient") end)
    local CoreGui = nil
    pcall(function() CoreGui = game:GetService("CoreGui") end)

    local function isConnected()
        local connected = true
        pcall(function() if NetworkClient then connected = #NetworkClient:GetChildren() > 0 end end)
        return connected
    end

    local function queueReload()
        local code = CFG.RejoinReloadCode
        if type(code) ~= "string" or code == "" then code = ENV.NEWTJ_RELOAD_CODE end
        if type(code) ~= "string" or code == "" then return false end
        local q = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
        if type(q) ~= "function" then return false end
        local ok = pcall(q, code)
        return ok
    end

    local function rejoinNow(why, force)
        if S.rejoining or not S.autoRejoin or not S.running then return end
        S.rejoining = true; S.rejoinTry = 0; S.rejoinMsg = tostring(why or "")
        task.spawn(function()
            task.wait(CFG.RejoinDelay)
            -- error บางแบบ (เช่น เทเลพอร์ตไม่สำเร็จ) ไม่ได้หลุดจริง: ถ้ายังเชื่อมต่ออยู่ไม่ต้องกลับ
            if not force and isConnected() then S.rejoining = false; return end
            warn("[NEWTJ] disconnected (" .. S.rejoinMsg .. ") - rejoining...")
            queueReload()
            local isPrivate = (game.PrivateServerId or "") ~= ""
            while S.running and S.autoRejoin and S.rejoinTry < CFG.RejoinMaxTries do
                S.rejoinTry += 1
                local sameServer = isPrivate or S.rejoinTry <= 3
                local ok, err = pcall(function()
                    if sameServer and game.JobId ~= "" then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
                    else
                        TeleportService:Teleport(game.PlaceId, player)
                    end
                end)
                if not ok then warn("[NEWTJ] rejoin try " .. S.rejoinTry .. ": " .. tostring(err)) end
                -- ถ้าเทเลพอร์ตสำเร็จ สคริปต์นี้จะหยุดไปเอง; ถ้ายังอยู่ = รอแล้วลองใหม่
                local waited = 0
                while S.running and waited < CFG.RejoinRetryGap do task.wait(0.5); waited += 0.5 end
            end
            S.rejoining = false
        end)
    end

    pcall(function()
        connect(GuiService.ErrorMessageChanged, function()
            local msg = ""
            pcall(function() msg = GuiService:GetErrorMessage() end)
            if msg ~= "" then rejoinNow(msg, false) end
        end)
    end)
    pcall(function()
        if NetworkClient then connect(NetworkClient.ChildRemoved, function() rejoinNow("connection lost", true) end) end
    end)
    task.spawn(function()
        if not CoreGui then return end
        local overlay
        pcall(function()
            local root = CoreGui:WaitForChild("RobloxPromptGui", 15)
            overlay = root and root:WaitForChild("promptOverlay", 15)
        end)
        if overlay and S.running then
            connect(overlay.ChildAdded, function(child)
                if child.Name == "ErrorPrompt" then rejoinNow("error prompt", false) end
            end)
        end
    end)
end

-- ============================================================
-- EVENT / SHOUT LISTENERS (v6.4): ฟังข้อมูล "ขาเข้า" จากเกม (OnClientEvent) เท่านั้น ไม่ยิงกลับ FireServer
--  * EventFx : ชื่อ Event + สถานะ (warn / start / stop) -> เก็บสถานะจริงที่ได้รับ ใช้แสดงผล/บันทึก
--  * Shout   : ข้อความประกาศ -> "RAINING WORMS" เปิดโหมดฝนหนอน, "... IS DOWN" สั่งสแกนเป้าหมายใหม่ทันที
-- ============================================================
do
    local function onMoveFx(pkt)
        if type(pkt) ~= "table" or type(pkt.k) ~= "string" or pkt.k == "FoxfireHit" then return end
        local book = SKILL_BOOK[pkt.k]
        if S.pendingMoveDir and typeof(pkt.d) == "Vector3" and os.clock() - (S.pendingMoveAt or 0) < 1.5 then
            local sent, echo = S.pendingMoveDir, pkt.d
            if sent.Magnitude > 0.2 and echo.Magnitude > 0.2 and sent.Unit:Dot(echo.Unit) > 0.92 and pkt.e ~= nil then
                S.selfId = pkt.e
                S.pendingMoveDir = nil
            end
        end
        if book and book.kind == "move" and S.selfId ~= nil and pkt.e == S.selfId then
            S.moveSkill = pkt.k
            S.skillRange = book.range
        end
    end
    local function onAbilityFx(pkt)
        if type(pkt) ~= "table" or type(pkt.k) ~= "string" then return end
        if S.selfId ~= nil and pkt.e == S.selfId then
            S.abilitySkill = pkt.k
            local book = SKILL_BOOK[pkt.k]
            if book then S.abilityRange = book.range end
        end
    end
    local function onEventFx(...)
        local args = { ... }
        local name, state = tostring(args[1]), tostring(args[2])
        S.events[name] = { state = state, t = os.clock() }
        if #Census.events < 60 then table.insert(Census.events, { name = name, state = state, t = os.time() }) end
    end
    local function onShout(...)
        local msg
        for _, a in ipairs({ ... }) do if type(a) == "string" then msg = a; break end end
        if not msg then return end
        if #Census.shouts < 60 then table.insert(Census.shouts, { msg = string.sub(msg, 1, 200), t = os.time() }) end
        local lower = string.lower(msg)
        if string.find(lower, "raining worms", 1, true) then S.wormRainUntil = os.clock() + CFG.WormRainDuration end
        if string.find(lower, "is down", 1, true) then
            S.bossDownMsg = string.sub(msg, 1, 80); S.bossDownAt = os.clock(); S.lastScan = 0
        end
    end
    local function listen(name, handler)
        local r
        for _ = 1, 30 do
            if not S.running then return end
            r = resolve({ "ReplicatedStorage", "AntRemotes", name })
            if r then break end
            task.wait(2)
        end
        if r and S.running and r:IsA("RemoteEvent") then
            connect(r.OnClientEvent, handler)
            S.listeners[name] = true
        end
    end
    task.spawn(listen, "EventFx", onEventFx)
    task.spawn(listen, "Shout", onShout)
    task.spawn(listen, "MoveFx", onMoveFx)
    task.spawn(listen, "AbilityFx", onAbilityFx)
    task.spawn(listen, "Died", function(pkt) Death.onDied(pkt) end)
    task.spawn(listen, "Gain", function(pkt) Gain.on(pkt) end)
    task.spawn(listen, "Celebrate", function(kind) Claim.onCelebrate(kind) end)
    task.spawn(listen, "Notify", function(msg) Claim.onNotify(msg) end)
end

local function tryRebirth()
    local r = resolve({ "ReplicatedStorage", "AntRemotes", "Rebirth" })
    if not r then S.failReb += 1; return false end
    local now = os.clock()
    if now - (S.lastFire.Rebirth or 0) < CFG.RebirthInterval then return false end
    S.lastFire.Rebirth = now
    local ok, res = pcall(function() return r:InvokeServer() end)
    if not ok or res == nil or res == false then S.failReb += 1; return false end
    S.okReb += 1; return true
end

-- ============================================================
-- GUI v6.0  |  Modern dark theme · Tabs · Collapsible · Draggable
-- ============================================================
local T = {
    card = Color3.fromRGB(25, 30, 42),
    cardOn = Color3.fromRGB(22, 42, 46),
    track = Color3.fromRGB(40, 47, 63),
    stroke = Color3.fromRGB(48, 57, 76),
    text = Color3.fromRGB(236, 241, 248),
    muted = Color3.fromRGB(129, 142, 166),
    knobOff = Color3.fromRGB(176, 186, 206),
    accent = Color3.fromRGB(52, 211, 153),
    onAccent = Color3.fromRGB(6, 30, 22),
    danger = Color3.fromRGB(248, 113, 113),
    warn = Color3.fromRGB(251, 191, 36),
    info = Color3.fromRGB(96, 165, 250),
}

local function new(class, props, parentObj)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parentObj then o.Parent = parentObj end
    return o
end
local function corner(obj, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, obj) end
local function pad(obj, l, t, r, b)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
    }, obj)
end
local function tx(class, props, parentObj)
    props.BackgroundTransparency = props.BackgroundTransparency or 1
    props.BorderSizePixel = 0
    props.Font = props.Font or Enum.Font.GothamMedium
    props.TextSize = props.TextSize or 12
    props.TextColor3 = props.TextColor3 or T.text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return new(class, props, parentObj)
end
local layoutCounter = 0
local function nextOrder() layoutCounter += 1; return layoutCounter end

local camera = workspace.CurrentCamera
local viewport = (camera and camera.ViewportSize) or Vector2.new(800, 600)
local HEADER_H, TABS_H = 48, 34
local PANEL_W = math.clamp(math.floor(viewport.X) - 24, 260, 340)
local PANEL_H = math.clamp(math.floor(viewport.Y) - 48, 250, 430)
local COLLAPSED_W = math.min(PANEL_W, 230)
local function currentViewport()
    local c = workspace.CurrentCamera
    return (c and c.ViewportSize) or viewport
end
local function defaultPos()
    return UDim2.fromOffset(math.max(8, currentViewport().X - PANEL_W - 16), 56)
end

local gui = Instance.new("ScreenGui")
gui.Name = "NEWTJ_FullAuto"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.DisplayOrder = 9998; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = parent

local panel = new("Frame", {
    Name = "Panel", Size = UDim2.fromOffset(PANEL_W, PANEL_H), Position = defaultPos(),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Active = true, ClipsDescendants = true,
}, gui)
corner(panel, 16)
new("UIStroke", { Color = T.stroke, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(23, 28, 40), Color3.fromRGB(12, 15, 22)), Rotation = 90,
}, panel)
local uiScale = new("UIScale", { Scale = S.uiScale }, panel)

-- HEADER ------------------------------------------------------
local header = new("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1 }, panel)
local dot = new("Frame", { Position = UDim2.fromOffset(16, 19), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = T.muted, BorderSizePixel = 0 }, header)
corner(dot, 5)
tx("TextLabel", {
    Position = UDim2.fromOffset(34, 7), Size = UDim2.new(1, -124, 0, 18), Text = "HUNT MODE",
    Font = Enum.Font.GothamBold, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd,
}, header)
local subtitle = tx("TextLabel", {
    Position = UDim2.fromOffset(34, 26), Size = UDim2.new(1, -124, 0, 14), Text = "v6.5 | READY",
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.muted, TextTruncate = Enum.TextTruncate.AtEnd,
}, header)
local dragZone = new("Frame", { Size = UDim2.new(1, -92, 1, 0), BackgroundTransparency = 1, Active = true }, header)

local function headerButton(textValue, xOffset)
    local b = tx("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, xOffset, 0, 8), Size = UDim2.fromOffset(32, 32),
        BackgroundTransparency = 0, BackgroundColor3 = T.track, AutoButtonColor = false, Text = textValue,
        Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Center,
    }, header)
    corner(b, 10)
    return b
end
local closeBtn = headerButton("X", -10)
local collapseBtn = headerButton("-", -48)

new("Frame", {
    Position = UDim2.fromOffset(12, HEADER_H), Size = UDim2.new(1, -24, 0, 1),
    BackgroundColor3 = T.stroke, BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, panel)

-- BODY: tabs + pages -----------------------------------------
local body = new("Frame", {
    Name = "Body", Position = UDim2.fromOffset(0, HEADER_H + 1), Size = UDim2.new(1, 0, 1, -(HEADER_H + 1)), BackgroundTransparency = 1,
}, panel)
local tabBar = new("Frame", { Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, TABS_H), BackgroundColor3 = T.card, BorderSizePixel = 0 }, body)
corner(tabBar, 11); pad(tabBar, 3, 3, 3, 3)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)
local content = new("Frame", {
    Position = UDim2.fromOffset(10, TABS_H + 16), Size = UDim2.new(1, -20, 1, -(TABS_H + 24)), BackgroundTransparency = 1,
}, body)

local pages, tabBtns = {}, {}
local function newPage(name)
    local sf = new("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.stroke, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
    }, content)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
    pad(sf, 0, 2, 5, 8)
    pages[name] = sf
    return sf
end

local refreshers = {}
local function refreshAll(instant)
    for _, f in ipairs(refreshers) do f(instant) end
end

local function section(page, title)
    local l = tx("TextLabel", {
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 20), Text = string.upper(title),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.muted,
    }, page)
    pad(l, 4, 6, 0, 0)
    return l
end

local function toggleRow(page, title, desc, getter, setter, big)
    local h = big and 62 or 52
    local row = new("TextButton", {
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.card,
        AutoButtonColor = false, Text = "", BorderSizePixel = 0,
    }, page)
    corner(row, 12)
    local ty = (h - 34) / 2
    tx("TextLabel", {
        Position = UDim2.fromOffset(14, ty), Size = UDim2.new(1, -86, 0, 18), Text = title,
        Font = Enum.Font.GothamBold, TextSize = big and 15 or 13, TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    tx("TextLabel", {
        Position = UDim2.fromOffset(14, ty + 18), Size = UDim2.new(1, -86, 0, 14), Text = desc or "",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.muted, TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    local track = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(44, 24),
        BackgroundColor3 = T.track, BorderSizePixel = 0,
    }, row)
    corner(track, 12)
    local knob = new("Frame", {
        Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = T.knobOff, BorderSizePixel = 0,
    }, track)
    corner(knob, 9)
    local function refresh(instant)
        local on = getter() and true or false
        local rowColor = on and T.cardOn or T.card
        local trackColor = on and T.accent or T.track
        local knobColor = on and Color3.new(1, 1, 1) or T.knobOff
        local knobPos = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        if (not instant) and S.uiOpen and S.perfMode == "Off" then
            local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(row, info, { BackgroundColor3 = rowColor }):Play()
            TweenService:Create(track, info, { BackgroundColor3 = trackColor }):Play()
            TweenService:Create(knob, info, { Position = knobPos, BackgroundColor3 = knobColor }):Play()
        else
            row.BackgroundColor3 = rowColor; track.BackgroundColor3 = trackColor
            knob.Position = knobPos; knob.BackgroundColor3 = knobColor
        end
    end
    table.insert(refreshers, refresh)
    connect(row.Activated, function() setter(not getter()); refreshAll() end)
    refresh(true)
    return row
end

local function segmentRow(page, title, desc, options, getter, setter)
    local h = desc and 90 or 76
    local row = new("Frame", { LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.card, BorderSizePixel = 0 }, page)
    corner(row, 12)
    tx("TextLabel", {
        Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -28, 0, 18), Text = title,
        Font = Enum.Font.GothamBold, TextSize = 13,
    }, row)
    if desc then
        tx("TextLabel", {
            Position = UDim2.fromOffset(14, 27), Size = UDim2.new(1, -28, 0, 14), Text = desc,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.muted, TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
    end
    local bar = new("Frame", { Position = UDim2.fromOffset(10, h - 42), Size = UDim2.new(1, -20, 0, 32), BackgroundColor3 = T.track, BorderSizePixel = 0 }, row)
    corner(bar, 9); pad(bar, 3, 3, 3, 3)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
    local n = #options
    local btns = {}
    for i, opt in ipairs(options) do
        local b = tx("TextButton", {
            LayoutOrder = i, Size = UDim2.new(1 / n, -3 * (n - 1) / n, 1, 0), BackgroundTransparency = 1,
            BackgroundColor3 = T.accent, AutoButtonColor = false, Text = opt.text, Font = Enum.Font.GothamBold,
            TextSize = 12, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Center,
        }, bar)
        corner(b, 7)
        btns[i] = b
        connect(b.Activated, function() setter(opt.value); refreshAll() end)
    end
    local function refresh()
        local cur = getter()
        for i, opt in ipairs(options) do
            local on = (opt.value == cur)
            btns[i].BackgroundTransparency = on and 0 or 1
            btns[i].TextColor3 = on and T.onAccent or T.muted
        end
    end
    table.insert(refreshers, refresh)
    refresh()
    return row
end

local function actionRow(page, label, cb)
    local b = tx("TextButton", {
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 0, BackgroundColor3 = T.track,
        AutoButtonColor = false, Text = label, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
    }, page)
    corner(b, 12)
    connect(b.Activated, cb)
    return b
end

-- FULL AUTO (master) -----------------------------------------
local function setFullAuto(enabled)
    S.fullAuto = enabled
    S.bossOnly = false -- Bosses and normal targets share one priority queue.
    S.huntOn = enabled
    S.biteOn = enabled
    S.skillOn = enabled
    S.autoRb = enabled
    S.autoEvolve = enabled -- F2: ปิด Full Auto ต้องหยุด Auto Evolve ด้วย
    S.roamOn = enabled
    S.autoCollect = enabled -- Buff collection only; no Orb seeking keywords.
    S.autoWorm = enabled
    S.autoAbility = enabled
    S.autoFly = enabled
    S.autoAimLock = enabled
    S.noclip = enabled or CFG.NoclipDefault
    S.target = nil
    S.pathPoints = nil
    S.roamPoint = nil
    S.lastScan = 0
    if not enabled then
        S.huntOn = false
        S.autoRb = false
        S.roamOn = false
        S.autoCollect = false
        S.autoWorm = false
        S.autoAbility = false
        S.autoFly = false
        S.autoAimLock = false
        S.noclip = false
        restoreNoclip()
        local _, h, r = getChar()
        if h and r then h:MoveTo(r.Position) end
    end
    refreshAll()
end

-- PAGES -------------------------------------------------------
-- ============================================================
-- FEATURES + PROFILES (v6.3): ฟีเจอร์ที่เปิด/ปิดได้ทั้งหมด + บันทึก/โหลดโปรไฟล์ 5 ช่อง
--  * เก็บไฟล์ NEWTJ_MainANT_profiles.json ใน workspace ของ executor (ถ้ามี writefile/readfile)
--    ไม่มี = เก็บในหน่วยความจำ (อยู่จนกว่าจะปิดเกม)
--  * บันทึก: ปุ่มเปิด/ปิดทุกตัว + โหมดประสิทธิภาพ + FPS limit + ขนาดหน้าต่าง
--    (ไม่บันทึก Blackout / ล็อกหน้าต่าง / ตำแหน่งหน้าต่าง เพื่อกันจอดำหรือหน้าต่างหลุดจอ)
-- ============================================================
local function stopWalking()
    local _, h, r = getChar()
    if h and r then h:MoveTo(r.Position) end
end
local FEAT = {
    hunt = { get = function() return S.huntOn end, set = function(v) S.huntOn = v; if not v then stopWalking(); S.pathPoints = nil end end },
    bite = { get = function() return S.biteOn end, set = function(v) S.biteOn = v end },
    skill = { get = function() return S.skillOn end, set = function(v) S.skillOn = v end },
    ability = { get = function() return S.autoAbility end, set = function(v) S.autoAbility = v end },
    aim = { get = function() return S.autoAimLock end, set = function(v) S.autoAimLock = v end },
    roam = { get = function() return S.roamOn end, set = function(v) S.roamOn = v; S.roamPoint = nil end },
    noclip = { get = function() return S.noclip end, set = function(v)
        S.noclip = v
        if not v then restoreNoclip() end
        S.pathPoints = nil; S.moveDir = nil
    end },
    teleport = { get = function() return S.teleport end, set = function(v) S.teleport = v end },
    fly = { get = function() return S.autoFly end, set = function(v) S.autoFly = v end },
    collect = { get = function() return S.autoCollect end, set = function(v) S.autoCollect = v end },
    worm = { get = function() return S.autoWorm end, set = function(v) S.autoWorm = v end },
    rebirth = { get = function() return S.autoRb end, set = function(v) S.autoRb = v end },
    evolve = { get = function() return S.autoEvolve end, set = function(v) S.autoEvolve = v; S.evolvePausedUntil = 0 end },
    guard = { get = function() return S.robuxGuard end, set = function(v) S.robuxGuard = v; S.guardPausedUntil = 0 end },
    rejoin = { get = function() return S.autoRejoin end, set = function(v) S.autoRejoin = v end },
    flee = { get = function() return Flee.on end, set = function(v) Flee.on = v; if not v then Flee.active = false end end },
    claim = { get = function() return Claim.on end, set = function(v) Claim.on = v end },
    autorespawn = { get = function() return Death.respawnOn end, set = function(v) Death.respawnOn = v end },
}
local FEAT_ORDER = {
    "hunt", "bite", "skill", "ability", "aim", "roam", "noclip", "teleport", "fly", "collect", "worm", "rebirth", "evolve", "guard", "rejoin",
    "flee", "claim", "autorespawn",
}

local HttpService = game:GetService("HttpService")
local PROFILE_FILE = "NEWTJ_MainANT_profiles.json"
local HAS_FILES = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local Profiles = { store = { slots = {}, autoLoad = 0 } }

function Profiles.load()
    local raw, t
    if HAS_FILES then pcall(function() if isfile(PROFILE_FILE) then raw = readfile(PROFILE_FILE) end end) end
    if raw then
        local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(decoded) == "table" then t = decoded end
    elseif type(ENV.NEWTJ_PROFILES) == "table" then
        t = ENV.NEWTJ_PROFILES
    end
    if t then Profiles.store = t end
    local st = Profiles.store
    if type(st.slots) ~= "table" then st.slots = {} end
    st.autoLoad = tonumber(st.autoLoad) or 0
end

function Profiles.save()
    ENV.NEWTJ_PROFILES = Profiles.store
    if not HAS_FILES then return false end
    local ok = pcall(function() writefile(PROFILE_FILE, HttpService:JSONEncode(Profiles.store)) end)
    return ok
end
Profiles.load()

-- ส่งออกชื่อที่เก็บได้จริง (มอนใน Workspace / ไอเทมจาก ID / หนอน / Event / Shout) ไปเป็นไฟล์ JSON
local NAMELOG_FILE = "NEWTJ_MainANT_namelog.json"
-- P0 BASELINE: สรุปรายเซสชัน + บันทึกต่อท้ายไฟล์ (1 แถว/เซสชัน, schemaVersion=1)
local BASELINE_FILE = "NEWTJ_MainANT_baseline.json"
local function baselineSnapshot()
    local mins = S.base.farmSec / 60
    local hrs = mins / 60
    local function perMin(n) if mins > 0 then return n / mins end return 0 end
    local function perHour(n) if hrs > 0 then return n / hrs end return 0 end
    local unmatched = 0
    for _, rec in pairs(Census.monsters) do if not rec.matched then unmatched += 1 end end
    local xpPerMin = -1 -- -1 = ยังไม่เจอแหล่ง XP (ดู xpSource)
    if S.base.xpSource ~= "" and S.base.xpSource ~= "NOT FOUND" and mins > 0 then
        xpPerMin = S.base.xpGained / mins
    end
    return {
        schemaVersion = 1, savedAt = os.time(), placeId = game.PlaceId, script = "NEWTJ HUNT MODE v6.5",
        minutes = mins, xpPerMin = xpPerMin,
        deathsPerHour = perHour(S.base.deaths), stuckPerHour = perHour(S.base.stuckEvents),
        warpsPerMin = perMin(S.base.warpSafe + S.base.warpMob),
        idleRespawnsPerMin = perMin(S.base.idleRespawns),
        biteNil = S.base.biteNil, wormNoId = S.base.wormNoId, unmatchedNames = unmatched,
        switchesPerMin = perMin(S.base.targetSwitch),
        collectFired = S.base.collectFired, collectGone = S.base.collectGone,
        xpSource = S.base.xpSource, xpGained = S.base.xpGained, xpResets = S.base.xpResets,
        xpFirst = S.base.xpFirst, xpLast = S.base.xpLast,
        deaths = S.base.deaths, stuckEvents = S.base.stuckEvents,
        deathSignals = Death.sig, deathSample = Death.sample, respawnSent = Death.respawnSent,
        fleeCount = Flee.count, fleeSec = Flee.sec, hpSrc = Flee.src, hpMinFrac = Flee.minFrac,
        claimTried = Claim.tried, claimRewardEvents = Claim.rewards, claimSamples = Claim.samples,
        gainCount = Gain.count, gainSums = Gain.sums, gainKinds = Gain.kinds, gainSamples = Gain.samples,
        warpSafe = S.base.warpSafe, warpMob = S.base.warpMob,
        idleRespawns = S.base.idleRespawns, stuckRespawns = S.base.stuckRespawns,
        respawnCount = S.respawnCount, wormSent = S.wormSent,
        perfMode = S.perfMode, fullAuto = S.fullAuto and true or false,
    }
end
local function saveBaselineSession()
    if not HAS_FILES then return false, "executor has no writefile" end
    local arr = {}
    pcall(function()
        if isfile(BASELINE_FILE) then
            local raw = HttpService:JSONDecode(readfile(BASELINE_FILE))
            if type(raw) == "table" then arr = raw end
        end
    end)
    table.insert(arr, baselineSnapshot())
    local ok, err = pcall(function() writefile(BASELINE_FILE, HttpService:JSONEncode(arr)) end)
    return ok, err, #arr
end

local function exportNameLog()
    local out = {
        game = "Ant Evolution", placeId = game.PlaceId, savedAt = os.time(), script = "NEWTJ HUNT MODE v6.5",
        baseline = baselineSnapshot(),
        monsters = {}, unmatchedMonsters = {}, items = {}, worms = {}, events = Census.events, shouts = Census.shouts,
    }
    for name, rec in pairs(Census.monsters) do
        out.monsters[name] = { seen = rec.n, matchedKeyword = rec.matched, boss = rec.boss }
        if not rec.matched then table.insert(out.unmatchedMonsters, name) end
    end
    table.sort(out.unmatchedMonsters)
    for id, rec in pairs(Census.items) do out.items[tostring(id)] = { name = rec.name, seen = rec.n } end
    for id, nm in pairs(Census.worms) do out.worms[tostring(id)] = nm end
    if not HAS_FILES then return false, "executor has no writefile" end
    local ok, err = pcall(function() writefile(NAMELOG_FILE, HttpService:JSONEncode(out)) end)
    return ok, err
end

local function captureProfile()
    local flags = {}
    for _, id in ipairs(FEAT_ORDER) do flags[id] = FEAT[id].get() and true or false end
    return { t = os.time(), fullAuto = S.fullAuto and true or false, flags = flags, perf = S.perfMode, fps = S.fpsCap, scale = S.uiScale }
end

local function applyProfile(p)
    if type(p) ~= "table" then return false end
    local flags = type(p.flags) == "table" and p.flags or {}
    if p.fullAuto == true then setFullAuto(true) -- F3: ตั้ง Full Auto ก่อน แล้วค่ารายฟีเจอร์ที่เซฟไว้จึงไม่ถูกทับ
    elseif S.fullAuto and not p.fullAuto then setFullAuto(false) end
    for _, id in ipairs(FEAT_ORDER) do
        local v = flags[id]
        if type(v) == "boolean" then FEAT[id].set(v) end
    end
    if type(p.perf) == "string" and PERF[p.perf] then setPerfMode(p.perf) end
    if HAS_FPSCAP and (p.fps == 0 or p.fps == 30 or p.fps == 60) then applyFpsCap(p.fps) end
    if p.scale == 0.85 or p.scale == 1 or p.scale == 1.15 then S.uiScale = p.scale; uiScale.Scale = p.scale end
    refreshAll()
    return true
end

local pHome = newPage("home")
local pCombat = newPage("combat")
local pMove = newPage("move")
local pAuto = newPage("auto")
local pSystem = newPage("system")

-- HOME: ปุ่มหลัก + สถานะ
section(pHome, "Quick start")
toggleRow(pHome, "FULL AUTO", "Hunt, bite, skills, buffs, rebirth - all in one",
    function() return S.fullAuto end, setFullAuto, true)
toggleRow(pHome, "Hunt", "Chase & attack nearby targets", FEAT.hunt.get, FEAT.hunt.set)
section(pHome, "Status")
local statCard = new("Frame", {
    LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = T.card, BorderSizePixel = 0,
}, pHome)
corner(statCard, 12); pad(statCard, 14, 10, 14, 10)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, statCard)
local function stat(initial, big)
    return tx("TextLabel", {
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, big and 20 or 16), Text = initial,
        Font = big and Enum.Font.GothamBold or Enum.Font.GothamMedium, TextSize = big and 13 or 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, statCard)
end
local L = {}
L.status = stat("READY", true)
L.target = stat("Target: none")
L.safe = stat("Safe: 0 | Targets: 0")
L.skill = stat("Move Skill: Ready")
L.stuck = stat(("Stuck: 0.0s/%.1fs | Respawn: 0"):format(CFG.RespawnTime))
L.rb = stat("Rebirth: 0 OK / 0 fail")
L.guard = stat("Robux guard: ON | closed 0")
L.net = stat("Auto rejoin: ON")
L.worm = stat("Worms: seen 0 | sent 0 | no-id 0")
L.base = stat("Base: 0m | XP/m n/a | D/h 0 | Stuck/h 0 | Warp/m 0")
L.event = stat("Events: none")
L.err = stat("")
L.err.Visible = false; L.err.TextColor3 = T.danger; L.err.TextWrapped = true
L.err.TextTruncate = Enum.TextTruncate.None; L.err.AutomaticSize = Enum.AutomaticSize.Y

-- COMBAT: ระบบโจมตีที่ใช้ร่วมกันได้
section(pCombat, "Attacks")
toggleRow(pCombat, "Bite", "Auto bite on current target", FEAT.bite.get, FEAT.bite.set)
toggleRow(pCombat, "Move skill", "Q move: Foxfire, Roots, Pounce, Swarm, BlackHole", FEAT.skill.get, FEAT.skill.set)
toggleRow(pCombat, "Ability", "Ability slot such as Stomp, every 2s in range", FEAT.ability.get, FEAT.ability.set)
toggleRow(pCombat, "Aim lock", "Auto aim-lock remote", FEAT.aim.get, FEAT.aim.set)
toggleRow(pCombat, "Flee when low HP", "Run from nearby enemies when HP is nearly gone", FEAT.flee.get, FEAT.flee.set)

-- MOVE: การเคลื่อนที่
section(pMove, "Navigation")
toggleRow(pMove, "Roam", "Wander to find new targets", FEAT.roam.get, FEAT.roam.set)
toggleRow(pMove, "Noclip", "Pass through obstacles", FEAT.noclip.get, FEAT.noclip.set)
toggleRow(pMove, "Teleport move", "Instant move instead of walking", FEAT.teleport.get, FEAT.teleport.set)
toggleRow(pMove, "Auto fly", "Fire fly remote periodically", FEAT.fly.get, FEAT.fly.set)

-- AUTO: ระบบเก็บ/รีเบิร์ธ
section(pAuto, "Collect & progress")
toggleRow(pAuto, "Buff collect", "Pick up buffs & drops nearby", FEAT.collect.get, FEAT.collect.set)
toggleRow(pAuto, "Worm collect", "CollectWorm + chase worms in a Worm Rain", FEAT.worm.get, FEAT.worm.set)
toggleRow(pAuto, "Auto rebirth", "Rebirth when the button appears", FEAT.rebirth.get, FEAT.rebirth.set)
toggleRow(pAuto, "Auto evolve", "Pauses 5 min after a Robux pop-up", FEAT.evolve.get, FEAT.evolve.set)
toggleRow(pAuto, "Auto respawn", "Press respawn 5s after dying (never Revive)", FEAT.autorespawn.get, FEAT.autorespawn.set)
toggleRow(pAuto, "Auto claim", "Daily, quest, battle pass, records (while farming)", FEAT.claim.get, FEAT.claim.set)
section(pAuto, "Safety")
toggleRow(pAuto, "Robux guard", "Auto-close Robux pop-ups (never buys)", FEAT.guard.get, FEAT.guard.set)
toggleRow(pAuto, "Auto rejoin", "Return to the same server if disconnected", FEAT.rejoin.get, FEAT.rejoin.set)

-- SYSTEM: ประสิทธิภาพ + หน้าต่าง
section(pSystem, "Profiles")
local profInfo
local function slotText(n)
    local p = Profiles.store.slots[tostring(n)]
    if type(p) ~= "table" then return ("Slot %d: empty"):format(n) end
    local when = ""
    pcall(function() when = os.date("%m/%d %H:%M", p.t) end)
    return ("Slot %d: saved %s | %s%s"):format(n, when, string.upper(tostring(p.perf or "Off")), p.fullAuto and " | FULL AUTO" or "")
end
local function updateProfInfo(msg)
    if profInfo then profInfo.Text = (msg and (msg .. "\n") or "") .. slotText(S.profSlot) end
end
segmentRow(pSystem, "Profile slot", "Pick a slot (1-5), then Save or Load",
    { { text = "1", value = 1 }, { text = "2", value = 2 }, { text = "3", value = 3 }, { text = "4", value = 4 }, { text = "5", value = 5 } },
    function() return S.profSlot end, function(v) S.profSlot = v; updateProfInfo() end)
do
    local row = new("Frame", { LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.card, BorderSizePixel = 0 }, pSystem)
    corner(row, 12)
    profInfo = tx("TextLabel", {
        Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), Text = "", Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = T.muted, TextWrapped = true,
    }, row)
end
do
    local row = new("Frame", { LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 }, pSystem)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, row)
    local function profButton(order, label, bg, fg, cb)
        local b = tx("TextButton", {
            LayoutOrder = order, Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = bg,
            AutoButtonColor = false, Text = label, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = fg,
            TextXAlignment = Enum.TextXAlignment.Center,
        }, row)
        corner(b, 12)
        connect(b.Activated, function() cb(b) end)
        return b
    end
    profButton(1, "SAVE", T.accent, T.onAccent, function()
        local n = S.profSlot
        Profiles.store.slots[tostring(n)] = captureProfile()
        local persisted = Profiles.save()
        updateProfInfo(persisted and ("Saved to slot " .. n) or ("Saved to slot " .. n .. " (this session only)"))
    end)
    profButton(2, "LOAD", T.track, T.text, function()
        local n = S.profSlot
        local p = Profiles.store.slots[tostring(n)]
        if type(p) ~= "table" then updateProfInfo("Slot " .. n .. " is empty"); return end
        applyProfile(p)
        updateProfInfo("Loaded slot " .. n)
    end)
    local armed = false
    profButton(3, "DELETE", T.track, T.danger, function(b)
        local n = S.profSlot
        if not armed then
            armed = true; b.Text = "SURE?"
            task.delay(2.5, function() if armed and b.Parent then armed = false; b.Text = "DELETE" end end)
            return
        end
        armed = false; b.Text = "DELETE"
        Profiles.store.slots[tostring(n)] = nil
        if Profiles.store.autoLoad == n then Profiles.store.autoLoad = 0 end
        Profiles.save()
        updateProfInfo("Deleted slot " .. n)
        refreshAll()
    end)
end
toggleRow(pSystem, "Auto-load on start", "Load the selected slot when the script starts",
    function() return Profiles.store.autoLoad == S.profSlot end,
    function(v) Profiles.store.autoLoad = v and S.profSlot or 0; Profiles.save() end)
updateProfInfo()

section(pSystem, "Performance")
segmentRow(pSystem, "Performance mode", "Lowers graphics & script load (tablet-friendly)",
    { { text = "OFF", value = "Off" }, { text = "LITE", value = "Lite" }, { text = "ULTRA", value = "Ultra" } },
    function() return S.perfMode end, setPerfMode)
toggleRow(pSystem, "Blackout (3D off)", "Stop 3D rendering - saves battery & heat",
    function() return not S.render3d end, function(v) setRender3d(not v) end)
if HAS_FPSCAP then
    segmentRow(pSystem, "FPS limit", "Lower cap = cooler device",
        { { text = "DEFAULT", value = 0 }, { text = "60", value = 60 }, { text = "30", value = 30 } },
        function() return S.fpsCap end, applyFpsCap)
end
section(pSystem, "Name log")
local logInfo
local function updateLogInfo(msg)
    if not logInfo then return end
    local unmatched = 0
    for _, rec in pairs(Census.monsters) do if not rec.matched then unmatched += 1 end end
    local base = ("Monsters %d (%d unmatched) | Items %d | Worms %d"):format(Census.nMonsters, unmatched, Census.nItems, Census.nWorms)
    logInfo.Text = (msg and (msg .. "\n") or "") .. base
end
do
    local row = new("Frame", { LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.card, BorderSizePixel = 0 }, pSystem)
    corner(row, 12)
    logInfo = tx("TextLabel", {
        Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), Text = "", Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = T.muted, TextWrapped = true,
    }, row)
end
actionRow(pSystem, "SAVE NAME LOG", function()
    local ok, err = exportNameLog()
    updateLogInfo(ok and ("Saved " .. NAMELOG_FILE) or ("Save failed: " .. tostring(err)))
end)
actionRow(pSystem, "SAVE BASELINE SESSION", function()
    local ok, err, n = saveBaselineSession()
    updateLogInfo(ok and ("Baseline session #" .. tostring(n) .. " saved -> " .. BASELINE_FILE)
        or ("Baseline save failed: " .. tostring(err)))
end)
actionRow(pSystem, "RESET BASELINE", function()
    resetBaseline()
    updateLogInfo("Baseline counters reset")
end)
updateLogInfo()
section(pSystem, "Window")
segmentRow(pSystem, "Window size", nil,
    { { text = "S", value = 0.85 }, { text = "M", value = 1 }, { text = "L", value = 1.15 } },
    function() return S.uiScale end, function(v) S.uiScale = v; uiScale.Scale = v end)
toggleRow(pSystem, "Lock window", "Prevent accidental dragging",
    function() return S.locked end, function(v) S.locked = v end)

-- TABS --------------------------------------------------------
local TAB_LIST = {
    { "home", "HOME" }, { "combat", "COMBAT" }, { "move", "MOVE" }, { "auto", "AUTO" }, { "system", "SYSTEM" },
}
local function selectTab(name)
    S.tab = name
    for key, page in pairs(pages) do page.Visible = (key == name) end
    for key, b in pairs(tabBtns) do
        local on = (key == name)
        b.BackgroundTransparency = on and 0 or 1
        b.TextColor3 = on and T.onAccent or T.muted
    end
end
for i, item in ipairs(TAB_LIST) do
    local n = #TAB_LIST
    local b = tx("TextButton", {
        LayoutOrder = i, Size = UDim2.new(1 / n, -2 * (n - 1) / n, 1, 0), BackgroundTransparency = 1,
        BackgroundColor3 = T.accent, AutoButtonColor = false, Text = item[2], Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Center,
    }, tabBar)
    corner(b, 8)
    tabBtns[item[1]] = b
    connect(b.Activated, function() selectTab(item[1]) end)
end
selectTab("home")

-- COLLAPSE / CLOSE -------------------------------------------
local collapseToken = 0
local function clampPanel()
    local vp = currentViewport()
    local sz = panel.AbsoluteSize
    local x = math.clamp(panel.Position.X.Offset, 90 - sz.X, math.max(vp.X - 90, 0))
    local y = math.clamp(panel.Position.Y.Offset, 0, math.max(vp.Y - 56, 0))
    panel.Position = UDim2.fromOffset(x, y)
end
local function setCollapsed(collapsed)
    S.collapsed = collapsed; S.uiOpen = not collapsed
    collapseBtn.Text = collapsed and "+" or "-"
    collapseToken += 1
    local token = collapseToken
    local size = UDim2.fromOffset(collapsed and COLLAPSED_W or PANEL_W, collapsed and HEADER_H or PANEL_H)
    if not collapsed then body.Visible = true; refreshAll(true) end
    if S.perfMode == "Off" then
        TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = size }):Play()
        task.delay(0.22, function()
            if token == collapseToken then
                if S.collapsed then body.Visible = false end
                clampPanel()
            end
        end)
    else
        panel.Size = size
        if collapsed then body.Visible = false end
        clampPanel()
    end
end
connect(collapseBtn.Activated, function() setCollapsed(not S.collapsed) end)

local closeArmed = false
connect(closeBtn.Activated, function()
    if not closeArmed then
        -- กดครั้งแรก = ถามยืนยัน (กันนิ้วพลาดบนแท็บเล็ต)
        closeArmed = true
        closeBtn.Text = "?"; closeBtn.BackgroundColor3 = T.danger; closeBtn.TextColor3 = Color3.new(1, 1, 1)
        task.delay(2.5, function()
            if closeArmed and closeBtn.Parent then
                closeArmed = false
                closeBtn.Text = "X"; closeBtn.BackgroundColor3 = T.track; closeBtn.TextColor3 = T.muted
            end
        end)
        return
    end
    stop(); pcall(function() gui:Destroy() end)
end)

actionRow(pSystem, "Reset window position", function()
    panel.Position = defaultPos(); clampPanel()
end)

-- DRAG --------------------------------------------------------
local dragging, dragBegin, dragStart, startPos = false, nil, nil, nil
connect(dragZone.InputBegan, function(i)
    if S.locked then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragBegin, dragStart, startPos = true, i, i.Position, panel.Position
    end
end)
connect(UserInputService.InputChanged, function(i)
    if not dragging or S.locked then return end
    if i == dragBegin or i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        panel.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
    end
end)
connect(UserInputService.InputEnded, function(i)
    if dragging and (i == dragBegin or i.UserInputType == Enum.UserInputType.MouseButton1) then
        dragging = false; clampPanel()
    end
end)
connect(gui.Destroying, stop)

-- LOOPS -------------------------------------------------------
local lastTick = os.clock()
connect(RunService.Heartbeat, function()
    if not S.running or not gui.Parent then return end
    local now = os.clock(); local dt = now - lastTick
    if dt < perf().tick then return end -- LITE/ULTRA: ลดความถี่ลูปหลัก
    lastTick = now
    local okTick, errTick = pcall(huntTick, dt)
    if not okTick then
        S.errCount += 1; S.lastErr = tostring(errTick)
        if S.errCount <= 3 then warn("[NEWTJ] tick: " .. S.lastErr) end
    end
end)

local function updateHeader()
    local label, color
    if S.rejoining then label, color = ("REJOINING %d/%d"):format(S.rejoinTry, CFG.RejoinMaxTries), T.warn
    elseif S.recovering then label, color = "RECOVERING", T.warn
    elseif S.inSafeZone then label, color = "SAFE ZONE", T.danger
    elseif S.fullAuto then label, color = "FULL AUTO", T.accent
    elseif S.huntOn then label, color = "HUNTING", T.accent
    elseif S.roamOn then label, color = "ROAMING", T.info
    else label, color = "IDLE", T.muted end
    if S.perfMode ~= "Off" then label = label .. " | " .. string.upper(S.perfMode) end
    subtitle.Text = label
    dot.BackgroundColor3 = color
end

local function updateDetails()
    local ncTag = S.noclip and " | NC" or ""
    if S.recovering then L.status.Text = "!! RECOVERING (WARP) !!"; L.status.TextColor3 = T.warn
    elseif S.inSafeZone then L.status.Text = ("!! SAFE ZONE: %s (%.0fs)"):format(tostring(S.safeName), S.safeTime); L.status.TextColor3 = T.danger
    elseif S.fullAuto then L.status.Text = (S.target and "FULL AUTO" or "FULL AUTO + ROAM") .. " | Spd " .. math.floor(S.speed + 0.5) .. ncTag; L.status.TextColor3 = T.accent
    elseif S.huntOn then L.status.Text = (S.target and "HUNTING" or (S.roamOn and "HUNT+ROAM" or "HUNTING")) .. " | Spd " .. math.floor(S.speed + 0.5) .. ncTag; L.status.TextColor3 = T.accent
    else L.status.Text = (S.roamOn and "ROAMING" or "IDLE") .. " | Hunt OFF" .. ncTag; L.status.TextColor3 = T.text end
    if S.target then
        local tPos = getPosition(S.target); local _, _, hrp = getChar()
        if tPos and hrp then
            local tag = isBoss(S.target) and " (BOSS)" or ""
            L.target.Text = ("Target: %s%s | %.0f"):format(S.target.Name, tag, (tPos - hrp.Position).Magnitude)
        end
    else L.target.Text = S.roamOn and "Target: roaming..." or "Target: none" end
    L.safe.Text = ("Safe: %d | Targets: %d"):format(#S.safeZones, #S.targets)
    if S.recovering then
        L.stuck.Text = "Recovery: warping to nearby target"
    else
        L.stuck.Text = ("Stuck: %.1fs/%.1fs | Respawn: %d"):format(S.stuckTime, CFG.RespawnTime, S.respawnCount)
    end
    local moveRem = math.max(0, CFG.MoveInterval - (os.clock() - (S.lastFire.Move or 0)))
    local abilRem = math.max(0, (CFG.ChainLightInterval or 2) - (os.clock() - (S.lastFire.ChainLight or 0)))
    L.skill.Text = ("%s: %.1fs | %s: %.1fs"):format(S.moveSkill or "Move", moveRem, S.abilitySkill or "Ability", abilRem)
    L.skill.TextColor3 = (moveRem <= 0 or abilRem <= 0) and T.accent or T.text
    L.rb.Text = ("Rebirth: %d OK / %d fail"):format(S.okReb, S.failReb)
    local guardText = "Robux guard: " .. (S.robuxGuard and S.guardState or "OFF") .. " | closed " .. S.robuxClosed
    local evolveLeft = S.evolvePausedUntil - os.clock()
    if evolveLeft > 0 then guardText = guardText .. (" | evolve pause %ds"):format(math.ceil(evolveLeft)) end
    L.guard.Text = guardText
    L.net.Text = "Auto rejoin: " .. (S.autoRejoin and (S.rejoining and ("TRYING %d/%d"):format(S.rejoinTry, CFG.RejoinMaxTries) or "ON") or "OFF")
    L.worm.Text = ("Worms: seen %d | sent %d | no-id %d%s"):format(S.wormSeen, S.wormSent, S.wormNoId, S.listeners.Shout and "" or " | Shout: n/a")
    do
        local b = baselineSnapshot()
        L.base.Text = ("Base: %.0fm | XP/m %s | D/h %.1f | Stuck/h %.1f | Warp/m %.2f | Sw/m %.1f | Loot %d/%d"):format(
            b.minutes, b.xpPerMin >= 0 and ("%.0f"):format(b.xpPerMin) or "n/a",
            b.deathsPerHour, b.stuckPerHour, b.warpsPerMin, b.switchesPerMin, b.collectGone, b.collectFired)
    end
    do
        local nowE, parts = os.clock(), {}
        for name, e in pairs(S.events) do
            if nowE - e.t < 900 then table.insert(parts, name .. ":" .. e.state) end
        end
        table.sort(parts)
        if nowE < S.wormRainUntil then table.insert(parts, ("WORM RAIN %ds"):format(math.ceil(S.wormRainUntil - nowE))) end
        if S.bossDownMsg and nowE - S.bossDownAt < 60 then table.insert(parts, "BOSS DOWN") end
        L.event.Text = "Events: " .. (#parts > 0 and table.concat(parts, " | ") or "none") .. (S.listeners.EventFx and "" or " (EventFx n/a)")
    end
    if S.lastErr then
        L.err.Visible = true; L.err.Text = ("ERR x%d: %s"):format(S.errCount, tostring(S.lastErr))
    else L.err.Visible = false end
end

-- สแกนข้อความ REBIRTH ใน UI ของเกม (ข้าม GUI ของสคริปต์เอง และหยุดเมื่อเจอ)
local function rebirthScan()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, root in ipairs(pg:GetChildren()) do
        if root ~= gui then
            for _, d in ipairs(root:GetDescendants()) do
                if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and d.TextTransparency < 0.95 then
                    local t = string.lower(d.Text)
                    for _, kw in ipairs(CFG.RebirthKeywords) do
                        if string.find(t, kw, 1, true) then tryRebirth(); return end
                    end
                end
            end
        end
    end
end

local errCount = 0
task.spawn(function()
    local lastUi, lastRb, lastXp = 0, 0, 0
    while S.running and gui.Parent do
        local ok, err = pcall(function()
            local now = os.clock()
            local pf = perf()
            robuxGuardTick()
            Claim.tick(now)
            if now - lastXp >= 1.0 then lastXp = now; sampleXp() end -- P0 baseline: วัด XP ทุก 1 วิ
            if now - lastUi >= math.max(pf.ui, CFG.ScanDelay) then
                lastUi = now
                updateHeader()
                -- หน้าต่างพับอยู่/ไม่ได้อยู่หน้า HOME = ไม่ต้องอัปเดตรายละเอียด (ประหยัดแรง)
                if S.uiOpen and S.tab == "home" then updateDetails() end
                if S.uiOpen and S.tab == "system" then updateLogInfo() end
            end
            if (S.fullAuto or S.autoRb) and now - lastRb >= pf.rb then
                lastRb = now
                rebirthScan()
            end
        end)
        if not ok and errCount < 3 then warn("[NEWTJ] status: " .. tostring(err)); errCount += 1 end
        task.wait(0.25)
    end
end)

updateHeader(); updateDetails(); refreshAll(true)
-- ใช้โหมดกราฟิกเริ่มต้น (LITE บนแท็บเล็ต) หลัง UI พร้อมแล้ว
if G.wanted ~= G.applied then task.delay(relaunched and 3 or 0.5, pumpGraphics) end
-- โหลดโปรไฟล์อัตโนมัติ (ถ้าตั้งไว้) หลัง UI พร้อม
task.delay(relaunched and 3 or 0.4, function()
    local n = tonumber(Profiles.store.autoLoad) or 0
    local p = Profiles.store.slots[tostring(n)]
    if S.running and n >= 1 and n <= 5 and type(p) == "table" then
        S.profSlot = n
        applyProfile(p)
        updateProfInfo("Auto-loaded slot " .. n)
    end
end)
print("[NEWTJ HUNT MODE v6.5] Loaded! Mode: " .. S.perfMode .. " | Robux hooks: " .. S.hookCount .. " | Speed " .. CFG.SpeedMin .. "-" .. CFG.SpeedMax .. " (auto)")
