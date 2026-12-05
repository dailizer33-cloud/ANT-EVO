#!/usr/bin/env python3
"""P0.5 patch: SURVIVE (idempotent) — ใช้: python3 tools/apply_p1_survive.py (แก้ main.lua ที่ root ของ repo)

  1. ตาย: ฟัง AntRemotes.Died (ขาเข้า) เป็นสัญญาณตาย + กด AntRemotes.Respawn หลังตาย ~5 วินาที
  2. เดินหนีเมื่อเลือดใกล้หมด (อ่าน attribute HP) — ไม่ยุ่งกับผู้เล่นอื่น
  3. เคลมรางวัล (ClaimDaily / ClaimQuest / PassAction / ClaimRecord) ตาม remote ที่เห็นใน spy log
  4. บันทึกสัญญาณตาย/Gain/ผลเคลมลง baseline เพื่อใช้ถอดรหัสรอบถัดไป
ทุกจุดต้องพบ anchor 1 ครั้งพอดี ไม่งั้นหยุดโดยไม่แก้ไฟล์
"""
from pathlib import Path
import sys

MARK = "SURVIVE (P0.5)"
root = Path(__file__).resolve().parents[1]
path = root / "main.lua"
src = path.read_text(encoding="utf-8")
if MARK in src:
    print("SURVIVE patch already applied")
    sys.exit(0)

CFG_ADD = r'''    -- P0.5 SURVIVE: เดินหนีเมื่อเลือดต่ำ / เกิดใหม่หลังตาย / เคลมรางวัล
    FleeEnabled = true, FleeHpFraction = 0.35, FleeDropFraction = 0.4, FleeDropWindow = 3, FleeWindow = 120,
    FleeThreatRadius = 70, FleeDistance = 110, FleeMinTime = 2, FleeMaxTime = 8, FleeAvoidTime = 15,
    DeathRespawnDelay = 5.0, DeathRespawnRetry = 1.0, DeathRespawnTries = 4, -- เมนูเกิดใหม่ใช้ได้หลังตาย ~5 วินาที
    ClaimEnabled = true, ClaimInterval = 300, ClaimDailyInterval = 1800, ClaimGap = 0.4,
    ClaimQuestIds = { 3 }, -- เห็นใน spy log เฉพาะเลข 3 (ใส่ 1, 2 เพิ่มเองได้ถ้ามีเควสต์ช่องอื่น)
    ClaimRecordKeys = { "mutate", "grow", "bugs", "food", "roll", "evolve", "rebirth", "eggs", "feast", "play" },
    ClaimRecordMaxTiers = 12,
'''

SURVIVE_EARLY = r'''-- ============================================================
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
'''

FLEE_LATE = r'''-- SURVIVE (P0.5): ส่วนที่เรียก resolve/getChar/นำทาง ต้องอยู่หลังฟังก์ชันเหล่านั้นถูกประกาศ จึงแยกจาก block ด้านบน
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

'''

BASE_EXPORT = (
    "        deaths = S.base.deaths, stuckEvents = S.base.stuckEvents,\n"
    "        deathSignals = Death.sig, deathSample = Death.sample, respawnSent = Death.respawnSent,\n"
    "        fleeCount = Flee.count, fleeSec = Flee.sec, hpSrc = Flee.src, hpMinFrac = Flee.minFrac,\n"
    "        claimTried = Claim.tried, claimRewardEvents = Claim.rewards, claimSamples = Claim.samples,\n"
    "        gainCount = Gain.count, gainSums = Gain.sums, gainKinds = Gain.kinds, gainSamples = Gain.samples,\n"
)

EDITS = [
    ("cfg", "    BiteInterval = 0.52, MoveInterval = 5.0, EvolveInterval = 8.0, RebirthInterval = 3.0,\n",
     "    BiteInterval = 0.52, MoveInterval = 5.0, EvolveInterval = 8.0, RebirthInterval = 3.0,\n" + CFG_ADD),
    ("early block", "local function baseHookDeath(char)\n", SURVIVE_EARLY + "local function baseHookDeath(char)\n"),
    ("humanoid.Died hook", "connect(hum.Died, function() S.base.deaths += 1 end)",
     "connect(hum.Died, function() Death.record(\"humanoid\") end)"),
    ("late flee block", "local function huntTick(dt)\n", FLEE_LATE + "local function huntTick(dt)\n"),
    ("huntTick: fleeing call", "    if S.fullAuto or S.huntOn then\n        local zone, zd\n",
     "    if S.fullAuto or S.huntOn then\n        local fleeing = Flee.tick(hum, hrp, dt)\n        local zone, zd\n"),
    ("huntTick: fleeing branch", "        if zone then\n            S.target = nil; S.safeTime += dt\n",
     "        if fleeing then\n            moving = true; forceFast = true -- กำลังเดินหนี (Flee.tick สั่งเดินแล้ว)\n"
     "        elseif zone then\n            S.target = nil; S.safeTime += dt\n"),
    ("huntTick: reset when not hunting", "        S.target = nil; S.inSafeZone = false\n",
     "        Flee.active = false\n        S.target = nil; S.inSafeZone = false\n"),
    ("gate bite", "    if S.fullAuto or S.biteOn then\n", "    if (S.fullAuto or S.biteOn) and not Flee.active then\n"),
    ("gate move", "    if S.fullAuto or S.skillOn then\n", "    if (S.fullAuto or S.skillOn) and not Flee.active then\n"),
    ("gate ability", "    if S.fullAuto or S.autoAbility then\n", "    if (S.fullAuto or S.autoAbility) and not Flee.active then\n"),
    ("listeners", "    task.spawn(listen, \"AbilityFx\", onAbilityFx)\n",
     "    task.spawn(listen, \"AbilityFx\", onAbilityFx)\n"
     "    task.spawn(listen, \"Died\", function(pkt) Death.onDied(pkt) end)\n"
     "    task.spawn(listen, \"Gain\", function(pkt) Gain.on(pkt) end)\n"
     "    task.spawn(listen, \"Celebrate\", function(kind) Claim.onCelebrate(kind) end)\n"
     "    task.spawn(listen, \"Notify\", function(msg) Claim.onNotify(msg) end)\n"),
    ("status loop: claim tick", "            robuxGuardTick()\n", "            robuxGuardTick()\n            Claim.tick(now)\n"),
    ("baseline export", "        deaths = S.base.deaths, stuckEvents = S.base.stuckEvents,\n", BASE_EXPORT),
    ("FEAT entries", "    rejoin = { get = function() return S.autoRejoin end, set = function(v) S.autoRejoin = v end },\n",
     "    rejoin = { get = function() return S.autoRejoin end, set = function(v) S.autoRejoin = v end },\n"
     "    flee = { get = function() return Flee.on end, set = function(v) Flee.on = v; if not v then Flee.active = false end end },\n"
     "    claim = { get = function() return Claim.on end, set = function(v) Claim.on = v end },\n"
     "    autorespawn = { get = function() return Death.respawnOn end, set = function(v) Death.respawnOn = v end },\n"),
    ("FEAT_ORDER",
     "\"hunt\", \"bite\", \"skill\", \"ability\", \"aim\", \"roam\", \"noclip\", \"teleport\", \"fly\", \"collect\", \"worm\", \"rebirth\", \"evolve\", \"guard\", \"rejoin\",\n",
     "\"hunt\", \"bite\", \"skill\", \"ability\", \"aim\", \"roam\", \"noclip\", \"teleport\", \"fly\", \"collect\", \"worm\", \"rebirth\", \"evolve\", \"guard\", \"rejoin\",\n"
     "    \"flee\", \"claim\", \"autorespawn\",\n"),
    ("UI: flee row", "toggleRow(pCombat, \"Aim lock\", \"Auto aim-lock remote\", FEAT.aim.get, FEAT.aim.set)\n",
     "toggleRow(pCombat, \"Aim lock\", \"Auto aim-lock remote\", FEAT.aim.get, FEAT.aim.set)\n"
     "toggleRow(pCombat, \"Flee when low HP\", \"Run from nearby enemies when HP is nearly gone\", FEAT.flee.get, FEAT.flee.set)\n"),
    ("UI: claim + respawn rows", "toggleRow(pAuto, \"Auto evolve\", \"Pauses 5 min after a Robux pop-up\", FEAT.evolve.get, FEAT.evolve.set)\n",
     "toggleRow(pAuto, \"Auto evolve\", \"Pauses 5 min after a Robux pop-up\", FEAT.evolve.get, FEAT.evolve.set)\n"
     "toggleRow(pAuto, \"Auto respawn\", \"Press respawn 5s after dying (never Revive)\", FEAT.autorespawn.get, FEAT.autorespawn.set)\n"
     "toggleRow(pAuto, \"Auto claim\", \"Daily, quest, battle pass, records (while farming)\", FEAT.claim.get, FEAT.claim.set)\n"),
]

for name, old, new in EDITS:
    n = src.count(old)
    if n != 1:
        print("ERROR: anchor '%s' found %d times (expected 1) - main.lua not modified" % (name, n))
        sys.exit(1)
for name, old, new in EDITS:
    src = src.replace(old, new, 1)
path.write_text(src, encoding="utf-8")
print("SURVIVE patch applied: %d edits" % len(EDITS))
