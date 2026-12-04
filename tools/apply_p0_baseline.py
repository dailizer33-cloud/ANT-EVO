#!/usr/bin/env python3
# ANT-EVO — P0 baseline counters (branch plan/p0-baseline)
# สเปก: เพิ่มตัวนับ scorecard อย่างเดียว ไม่เปลี่ยนพฤติกรรมการฟาร์ม (F2/F3/F7 = เช็คลิสต์แยก)
# คู่กับ .github/workflows/apply-p0-baseline.yml | รันจาก root ของ repo: python3 tools/apply_p0_baseline.py
import os, sys

EDITS = [
    (
        "\nlocal function perf() return PERF[S.perfMode] or PERF.Off end",
        """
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

local function perf() return PERF[S.perfMode] or PERF.Off end""",
    ),
    (
        "    S.stuckAnchor = nil; S.escapePoint = nil; S.safeTime = 0; S.safeWarps = 0\nend)\n",
        """    S.stuckAnchor = nil; S.escapePoint = nil; S.safeTime = 0; S.safeWarps = 0
end)
-- P0 baseline: นับการตาย แยกจาก respawn สาเหตุอื่น (นับอย่างเดียว)
local function baseHookDeath(char)
    task.spawn(function()
        local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
        if hum and S.running then connect(hum.Died, function() S.base.deaths += 1 end) end
    end)
end
connect(player.CharacterAdded, baseHookDeath)
if player.Character then baseHookDeath(player.Character) end
""",
    ),
    (
        "        if S.safeWarps >= 3 then S.safeWarps = 0; respawn(); return end",
        "        if S.safeWarps >= 3 then S.safeWarps = 0; respawn(\"stuck\"); return end",
    ),
    (
        "            end)\n            S.pathPoints = nil; S.pathGoal = nil; S.moveDir = nil; S.escapePoint = nil",
        """            end)
            S.base.warpSafe += 1 -- P0 baseline: warp หนีเซฟโซนใน startStuckRecovery
            S.pathPoints = nil; S.pathGoal = nil; S.moveDir = nil; S.escapePoint = nil""",
    ),
    (
        "            end)\n            S.target = target",
        """            end)
            S.base.warpMob += 1 -- P0 baseline: warp ไปหลังมอนใน startStuckRecovery
            S.target = target""",
    ),
    (
        "    respawn()",
        "    respawn(\"stuck\")",
    ),
    (
        "respawn = function()",
        "respawn = function(reason)",
    ),
    (
        "    S.lastRespawn = now; S.respawnCount += 1\n    S.stuckTime = 0; S.noActTime = 0; S.target = nil; S.pathPoints = nil; S.moveDir = nil; S.roamPoint = nil",
        """    S.lastRespawn = now; S.respawnCount += 1
    -- P0 baseline: แยกสาเหตุ respawn (idle = ว่างงาน, stuck = หลุดติด/เซฟโซน)
    if reason == "idle" then S.base.idleRespawns += 1
    elseif reason == "stuck" then S.base.stuckRespawns += 1 end
    S.stuckTime = 0; S.noActTime = 0; S.target = nil; S.pathPoints = nil; S.moveDir = nil; S.roamPoint = nil""",
    ),
    (
        "    if progress < CFG.StuckMinProgress then\n        S.stuckTime += elapsed",
        """    if progress < CFG.StuckMinProgress then
        S.base.stuckEvents += 1 -- P0 baseline: 1 เหตุการณ์/หน้าต่างที่คืบหน้า < StuckMinProgress
        S.stuckTime += elapsed""",
    ),
    (
        "        if not v.Parent then indexRemove(v) else",
        """        if not v.Parent then
            -- P0 baseline: ชิ้นที่เคยยิง Collect แล้วหายจากโลก = เก็บสำเร็จจริง
            if S.baseFiredInst[v] then S.base.collectGone += 1; S.baseFiredInst[v] = nil end
            indexRemove(v)
        else""",
    ),
    (
        "                    table.insert(ids, id)\n                    -- census: จับคู่ ID กับชื่อ Instance (Collect ส่งแต่ตัวเลข ID ไม่มีชื่อ)",
        """                    table.insert(ids, id)
                    S.baseFiredInst[v] = id -- P0 baseline: จำว่าชิ้นนี้ถูกยิง Collect
                    -- census: จับคู่ ID กับชื่อ Instance (Collect ส่งแต่ตัวเลข ID ไม่มีชื่อ)""",
    ),
    (
        "    if #ids > 0 then pcall(fireRemote, c, { ids }) end",
        """    if #ids > 0 then
        S.base.collectFired += #ids -- P0 baseline: นับ ID ที่ยิง (ยังไม่ยืนยันผล)
        pcall(fireRemote, c, { ids })
    end""",
    ),
    (
        "                if not id then noId += 1 else",
        """                if not id then
                    noId += 1
                    -- P0 baseline: นับหนอน no-id ตัวละครั้ง (ไม่ซ้ำทุก tick)
                    if not S.baseWormNoId[inst] then S.baseWormNoId[inst] = true; S.base.wormNoId += 1 end
                else""",
    ),
    (
        "    local _, hum, hrp = getChar(); if not hum or not hrp or hum.Health <= 0 then return end\n    pcall(function() hum.WalkSpeed = math.clamp(S.speed, CFG.SpeedMin, CFG.SpeedMax) end)",
        """    local _, hum, hrp = getChar(); if not hum or not hrp or hum.Health <= 0 then return end
    if S.fullAuto or S.huntOn then S.base.farmSec += dt end -- P0 baseline: นาทีที่ฟาร์มจริง
    pcall(function() hum.WalkSpeed = math.clamp(S.speed, CFG.SpeedMin, CFG.SpeedMax) end)""",
    ),
    (
        "                if candidate and candidate ~= S.target then S.target = candidate; S.pathPoints = nil end",
        "                if candidate and candidate ~= S.target then S.base.targetSwitch += 1; S.target = candidate; S.pathPoints = nil end",
    ),
    (
        "            if S.noActTime >= CFG.IdleRespawnTime then respawn() end",
        "            if S.noActTime >= CFG.IdleRespawnTime then respawn(\"idle\") end",
    ),
    (
        "                S.lastFire.Bite = now\n            end",
        """                S.lastFire.Bite = now
                if not targetId then S.base.biteNil += 1 end -- P0 baseline: นับ Bite(nil) — ยังยิงเหมือนเดิม (A/B ใน Phase 2)
            end""",
    ),
    (
        "local NAMELOG_FILE = \"NEWTJ_MainANT_namelog.json\"\nlocal function exportNameLog()",
        """local NAMELOG_FILE = "NEWTJ_MainANT_namelog.json"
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

local function exportNameLog()""",
    ),
    (
        "        game = \"Ant Evolution\", placeId = game.PlaceId, savedAt = os.time(), script = \"NEWTJ HUNT MODE v6.5\",\n        monsters = {}, unmatchedMonsters = {}, items = {}, worms = {}, events = Census.events, shouts = Census.shouts,",
        """        game = "Ant Evolution", placeId = game.PlaceId, savedAt = os.time(), script = "NEWTJ HUNT MODE v6.5",
        baseline = baselineSnapshot(),
        monsters = {}, unmatchedMonsters = {}, items = {}, worms = {}, events = Census.events, shouts = Census.shouts,""",
    ),
    (
        "L.worm = stat(\"Worms: seen 0 | sent 0 | no-id 0\")\nL.event = stat(\"Events: none\")",
        """L.worm = stat("Worms: seen 0 | sent 0 | no-id 0")
L.base = stat("Base: 0m | XP/m n/a | D/h 0 | Stuck/h 0 | Warp/m 0")
L.event = stat("Events: none")""",
    ),
    (
        "    L.worm.Text = (\"Worms: seen %d | sent %d | no-id %d%s\"):format(S.wormSeen, S.wormSent, S.wormNoId, S.listeners.Shout and \"\" or \" | Shout: n/a\")\n    do",
        """    L.worm.Text = ("Worms: seen %d | sent %d | no-id %d%s"):format(S.wormSeen, S.wormSent, S.wormNoId, S.listeners.Shout and "" or " | Shout: n/a")
    do
        local b = baselineSnapshot()
        L.base.Text = ("Base: %.0fm | XP/m %s | D/h %.1f | Stuck/h %.1f | Warp/m %.2f | Sw/m %.1f | Loot %d/%d"):format(
            b.minutes, b.xpPerMin >= 0 and ("%.0f"):format(b.xpPerMin) or "n/a",
            b.deathsPerHour, b.stuckPerHour, b.warpsPerMin, b.switchesPerMin, b.collectGone, b.collectFired)
    end
    do""",
    ),
    (
        "    local lastUi, lastRb = 0, 0",
        "    local lastUi, lastRb, lastXp = 0, 0, 0",
    ),
    (
        "            robuxGuardTick()\n            if now - lastUi >= math.max(pf.ui, CFG.ScanDelay) then",
        """            robuxGuardTick()
            if now - lastXp >= 1.0 then lastXp = now; sampleXp() end -- P0 baseline: วัด XP ทุก 1 วิ
            if now - lastUi >= math.max(pf.ui, CFG.ScanDelay) then""",
    ),
    (
        "end)\nupdateLogInfo()",
        """end)
actionRow(pSystem, "SAVE BASELINE SESSION", function()
    local ok, err, n = saveBaselineSession()
    updateLogInfo(ok and ("Baseline session #" .. tostring(n) .. " saved -> " .. BASELINE_FILE)
        or ("Baseline save failed: " .. tostring(err)))
end)
actionRow(pSystem, "RESET BASELINE", function()
    resetBaseline()
    updateLogInfo("Baseline counters reset")
end)
updateLogInfo()""",
    ),
]


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    path = os.path.join(root, "main.lua")
    with open(path, "r", encoding="utf-8") as f:
        src = f.read()
    bad = []
    for i, (old, _new) in enumerate(EDITS):
        n = src.count(old)
        if n != 1:
            bad.append((i + 1, n))
    if bad:
        for idx, n in bad:
            print("EDIT #%d: anchor found %d times (expected exactly 1)" % (idx, n))
        sys.exit(1)
    for old, new in EDITS:
        src = src.replace(old, new, 1)
    with open(path, "w", encoding="utf-8") as f:
        f.write(src)
    print("P0 baseline: applied %d/%d edits to %s" % (len(EDITS), len(EDITS), path))


if __name__ == "__main__":
    main()
