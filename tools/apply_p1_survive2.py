#!/usr/bin/env python3
"""P0.6 patch: SURVIVE2 (idempotent) — ใช้: python3 tools/apply_p1_survive2.py (แก้ main.lua ที่ root ของ repo)

  1. ความเร็วเดิน 40-50 (SpeedMin/SpeedMax + ค่า fallback ใน validateConfig)
  2. แก้บั๊กนับตาย/กด Respawn ผิด: Died ขาเข้ามาทุกครั้งที่ "มีตัวใดตาย" (รวมมอนที่เราฆ่า)
     -> ข้าม NPC (v ติดลบ), ยืนยันด้วยเลือด HP <= 0 ก่อนนับและก่อนกด Respawn (ห้ามกดตอนยังมีเลือด)
  3. เคลม: อ่านผลตอบกลับ {ok,msg} (หยุด/จำ record ที่ maxed, ClaimDaily ตาม next) และเว้นช่วง 1.0 วินาที (เกมเตือน "Slow down!")
  4. Gain แยกตามแหล่ง (src) + บันทึก Stage/Zone/Rebirths
  5. หนอน: ไม่ดึงเลข ID จากชื่ออีก (Seg1-6 เคยถูกนับเป็น ID 1-6 ปลอม)
  6. Sprint: หาปุ่ม RUN ของเกมแล้วกด 1 ครั้งทุกครั้งที่ปุ่มโผล่ใหม่ (ทดลอง ปิดได้ในแท็บ MOVE)
ทุกจุดต้องพบ anchor 1 ครั้งพอดี ไม่งั้นหยุดโดยไม่แก้ไฟล์
"""
from pathlib import Path
import sys

MARK = "SPRINT (P0.6)"
root = Path(__file__).resolve().parents[1]
path = root / "main.lua"
src = path.read_text(encoding="utf-8")
if MARK in src:
    print("SURVIVE2 patch already applied")
    sys.exit(0)

DEATH_NEW = r'''-- P0.6: ตัวละครเรายังมีเลือดไหม (attribute HP > 0 = ยังไม่ตาย, nil = ไม่รู้)
function Death.alive()
    local char = player.Character
    local hp = char and char:GetAttribute("HP")
    if type(hp) == "number" then return hp > 0 end
    local _, hum = getChar()
    if hum then return hum.Health > 0 end
    return nil
end
function Death.onDied(pkt)
    if not S.running then return end
    if not Death.sample then Death.sample = dumpPacket(pkt) end
    -- Died ขาเข้ามีทุกครั้งที่มีตัวใดตาย (รวมมอนที่เราฆ่า) ตัวถูกฆ่า v: ติดลบ = NPC
    local v = type(pkt) == "table" and tonumber(pkt.v) or nil
    if v and v < 0 then Death.sig.npc = (Death.sig.npc or 0) + 1; return end
    -- ผู้สมัคร = ตัวเรา: ยืนยันว่าเลือดหมดจริง (รอสั้น ๆ ให้ attribute อัปเดต) ห้ามกด Respawn ตอนยังมีชีวิต
    task.spawn(function()
        task.wait(0.6)
        if not S.running then return end
        if Death.alive() == true then Death.sig.unconfirmed = (Death.sig.unconfirmed or 0) + 1; return end
        if not Death.record("remote") then return end
        if not Death.respawnOn or not (S.fullAuto or S.huntOn) then return end
        Death.token += 1
        local token = Death.token
        task.wait(math.max(CFG.DeathRespawnDelay - 0.6, 0))
        for _ = 1, CFG.DeathRespawnTries do
            if not S.running or token ~= Death.token or not Death.dead then return end
            if Death.alive() == true then return end
            local r = resolve({ "ReplicatedStorage", "AntRemotes", "Respawn" })
            if r then pcall(function() r:FireServer() end); Death.respawnSent += 1 end
            task.wait(CFG.DeathRespawnRetry)
        end
    end)
end
'''

CLAIM_NEW = r'''function Claim.call(name, ...)
    local r = resolve({ "ReplicatedStorage", "AntRemotes", name })
    if not r or not r:IsA("RemoteFunction") then return false, nil end
    local args = { ... }
    Claim.tried += 1
    local ok, res = pcall(function() return r:InvokeServer(unpack(args)) end)
    if not Claim.samples[name] then
        local a = {}
        for i, v in ipairs(args) do a[i] = tostring(v) end
        Claim.samples[name] = { args = table.concat(a, ","), ok = ok, ret = dumpPacket(res) }
    end
    return ok, res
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
                if not Claim.maxed[key] then
                    for _ = 1, CFG.ClaimRecordMaxTiers do
                        if not alive() then return end
                        local t0 = Claim.celebrateAt
                        local _, res = Claim.call("ClaimRecord", key); task.wait(CFG.ClaimGap)
                        if type(res) == "table" then
                            -- ผลตอบกลับ {ok, msg}: ok ไม่ใช่ true = ไม่มีอะไรให้เคลมแล้ว ("maxed" = จบถาวร)
                            if res.ok ~= true then
                                if type(res.msg) == "string" and string.find(string.lower(res.msg), "maxed", 1, true) then Claim.maxed[key] = true end
                                break
                            end
                        elseif Claim.celebrateAt <= t0 then
                            break -- ไม่รู้รูปแบบผลตอบกลับ: ใช้ Celebrate ที่ตามมาเป็นตัวยืนยัน
                        end
                    end
                end
            end
            if os.time() >= Claim.dailyAt and os.clock() - Claim.lastDaily >= CFG.ClaimDailyInterval then
                Claim.lastDaily = os.clock()
                local _, res = Claim.call("ClaimDaily")
                if type(res) == "table" and tonumber(res.next) then Claim.dailyAt = tonumber(res.next) end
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

'''

SPRINT_BLOCK = r'''-- ============================================================
-- SPRINT (P0.6): ใช้สถานะวิ่งของเกม (ปุ่ม RUN) แทนการดันความเร็วเอง
--  * ใน spy log ไม่มีรีโมต Sprint: เป็นสถานะฝั่งไคลเอนต์ (BindableEvent "Sprint" {visible, active, label="RUN", on, ready})
--  * จึงหาปุ่ม RUN ใน PlayerGui แล้วกด 1 ครั้งทุกครั้งที่ปุ่มโผล่ขึ้นมาใหม่ (เช่น หลังเกิดใหม่) ขณะฟาร์ม
--  * ยังไม่ทราบว่าปุ่มเป็นแบบสลับหรือกดค้าง: path/จำนวนครั้งที่กดบันทึกลง baseline (sprint) เพื่อตรวจผล
-- ============================================================
local Sprint = {
    on = CFG.SprintEnabled, btn = nil, path = "", labelPath = "", lastScan = 0, misses = 0,
    lastPress = 0, presses = 0, flips = 0, wasShown = false, actions = {}, actionsScanned = false,
}
local function sprintShown(obj)
    local a = obj
    while a do
        if a:IsA("GuiObject") and not a.Visible then return false end
        if a:IsA("LayerCollector") then return a.Enabled end
        a = a.Parent
    end
    return false
end
function Sprint.find()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextLabel") or d:IsA("TextButton")) and string.upper(d.Text) == "RUN"
            and not d:FindFirstAncestor("NEWTJ_FullAuto") then
            Sprint.labelPath = string.sub(d:GetFullName(), 1, 200)
            local a = d
            while a and a ~= pg do
                if a:IsA("GuiButton") then return a end
                a = a.Parent
            end
        end
    end
    return nil
end
function Sprint.tick(now)
    if not Sprint.on or not (S.fullAuto or S.huntOn) or Death.dead then return end
    if not Sprint.actionsScanned then
        Sprint.actionsScanned = true
        pcall(function()
            for name in pairs(game:GetService("ContextActionService"):GetAllBoundActionInfo()) do
                local l = string.lower(tostring(name))
                if string.find(l, "sprint", 1, true) or string.find(l, "run", 1, true) or string.find(l, "dash", 1, true) then
                    Sprint.actions[#Sprint.actions + 1] = string.sub(tostring(name), 1, 40)
                end
            end
        end)
    end
    if not Sprint.btn or not Sprint.btn.Parent then
        Sprint.btn = nil; Sprint.wasShown = false
        if now - Sprint.lastScan < (Sprint.misses >= 5 and 30 or 5) then return end
        Sprint.lastScan = now
        Sprint.btn = Sprint.find()
        if not Sprint.btn then Sprint.misses += 1; return end
        Sprint.misses = 0
        Sprint.path = string.sub(Sprint.btn:GetFullName(), 1, 200)
    end
    local shown = sprintShown(Sprint.btn)
    if shown and not Sprint.wasShown then
        Sprint.flips += 1
        if now - Sprint.lastPress >= 3 then
            Sprint.lastPress = now; Sprint.presses += 1
            pcall(pressButton, Sprint.btn)
        end
    end
    Sprint.wasShown = shown
end

'''

GAIN_BYSRC = r'''    local gsrc = pkt.src
    if type(gsrc) == "string" and (Gain.bySrc[gsrc] or Gain.nSrc < 20) then
        local b = Gain.bySrc[gsrc]
        if not b then b = { n = 0, pw = 0, dna = 0 }; Gain.bySrc[gsrc] = b; Gain.nSrc += 1 end
        b.n += tonumber(pkt.n) or 1
        b.pw += tonumber(pkt.pw) or 0
        b.dna += tonumber(pkt.dna) or 0
    end
'''

EXPORT_EXTRA = (
    "        fleeCount = Flee.count, fleeSec = Flee.sec, hpSrc = Flee.src, hpMinFrac = Flee.minFrac,\n"
    "        charAttrs = (function()\n"
    "            local c = player.Character\n"
    "            if not c then return {} end\n"
    "            return { stage = c:GetAttribute(\"Stage\"), zone = c:GetAttribute(\"Zone\"), rebirths = c:GetAttribute(\"Rebirths\"), hp = c:GetAttribute(\"HP\") }\n"
    "        end)(),\n"
    "        sprint = { found = Sprint.btn ~= nil, path = Sprint.path, labelPath = Sprint.labelPath, presses = Sprint.presses, flips = Sprint.flips, actions = Sprint.actions },\n"
)

# (ชื่อ, ข้อความเดิม, ข้อความใหม่) — แทนที่แบบตรงตัว
EDITS = [
    ("speed cfg", "    SpeedMin = 50, SpeedMax = 60,\n", "    SpeedMin = 40, SpeedMax = 50,\n"),
    ("speed fallback min", "    cfg.SpeedMin = clampNumber(cfg.SpeedMin, 16, 200, 50)\n",
     "    cfg.SpeedMin = clampNumber(cfg.SpeedMin, 16, 200, 40)\n"),
    ("speed fallback max", "    cfg.SpeedMax = math.max(clampNumber(cfg.SpeedMax, 16, 200, 80), cfg.SpeedMin)\n",
     "    cfg.SpeedMax = math.max(clampNumber(cfg.SpeedMax, 16, 200, 50), cfg.SpeedMin)\n"),
    ("claim gap", "    ClaimEnabled = true, ClaimInterval = 300, ClaimDailyInterval = 1800, ClaimGap = 0.4,\n",
     "    ClaimEnabled = true, ClaimInterval = 300, ClaimDailyInterval = 1800, ClaimGap = 1.0, -- เกมเตือน \"Slow down!\" ถ้าเคลมถี่กว่า ~0.5 วินาที\n"),
    ("sprint cfg", "    ClaimRecordMaxTiers = 12,\n",
     "    ClaimRecordMaxTiers = 12,\n"
     "    SprintEnabled = true, -- กดปุ่ม RUN ของเกมเมื่อปุ่มโผล่ขึ้นมาใหม่ (ขณะฟาร์ม)\n"),
    ("claim fields", "    tried = 0, rewards = 0, samples = {}, lastCycle = os.clock() - CFG.ClaimInterval + 20, lastDaily = -100000,\n",
     "    tried = 0, rewards = 0, samples = {}, lastCycle = os.clock() - CFG.ClaimInterval + 20, lastDaily = -100000,\n"
     "    maxed = {}, dailyAt = 0,\n"),
    ("gain table", "local Gain = { count = 0, sums = {}, kinds = {}, nKinds = 0, samples = {} }\n",
     "local Gain = { count = 0, sums = {}, kinds = {}, nKinds = 0, samples = {}, bySrc = {}, nSrc = 0 }\n"),
    ("gain by src", "    if #Gain.samples < 4 then Gain.samples[#Gain.samples + 1] = dumpPacket(pkt) end\n",
     "    if #Gain.samples < 4 then Gain.samples[#Gain.samples + 1] = dumpPacket(pkt) end\n" + GAIN_BYSRC),
    ("worm id", "        return tonumber(id) or tonumber(o.Name) or tonumber(string.match(o.Name, \"%d+\"))\n",
     "        return tonumber(id) or tonumber(o.Name) -- P0.6: ไม่ดึงเลขจากชื่อ (Seg1-6 เคยถูกนับเป็น ID ปลอม)\n"),
    ("sprint block", "local function robuxGuardTick()\n", SPRINT_BLOCK + "local function robuxGuardTick()\n"),
    ("export extra", "        fleeCount = Flee.count, fleeSec = Flee.sec, hpSrc = Flee.src, hpMinFrac = Flee.minFrac,\n", EXPORT_EXTRA),
    ("export gainBySrc", "gainCount = Gain.count, gainSums = Gain.sums, gainKinds = Gain.kinds, gainSamples = Gain.samples,\n",
     "gainCount = Gain.count, gainSums = Gain.sums, gainKinds = Gain.kinds, gainSamples = Gain.samples, gainBySrc = Gain.bySrc,\n"),
    ("sprint tick", "            Claim.tick(now)\n", "            Claim.tick(now)\n            Sprint.tick(now)\n"),
    ("FEAT sprint", "    autorespawn = { get = function() return Death.respawnOn end, set = function(v) Death.respawnOn = v end },\n",
     "    autorespawn = { get = function() return Death.respawnOn end, set = function(v) Death.respawnOn = v end },\n"
     "    sprint = { get = function() return Sprint.on end, set = function(v) Sprint.on = v end },\n"),
    ("FEAT_ORDER sprint", "    \"flee\", \"claim\", \"autorespawn\",\n", "    \"flee\", \"claim\", \"autorespawn\", \"sprint\",\n"),
    ("UI sprint row", "toggleRow(pMove, \"Auto fly\", \"Fire fly remote periodically\", FEAT.fly.get, FEAT.fly.set)\n",
     "toggleRow(pMove, \"Auto fly\", \"Fire fly remote periodically\", FEAT.fly.get, FEAT.fly.set)\n"
     "toggleRow(pMove, \"Game sprint (RUN)\", \"Press the game's RUN button when it appears\", FEAT.sprint.get, FEAT.sprint.set)\n"),
]

# แทนที่ทั้งช่วงฟังก์ชัน (ตัดด้วยหัวฟังก์ชัน แทนการใส่ข้อความเดิมทั้งก้อน)
SLICES = [
    ("Death.onDied", "function Death.onDied(pkt)\n", "function Claim.call(name, ...)\n", DEATH_NEW),
    ("Claim.call..tick", "function Claim.call(name, ...)\n", "function Flee.threats(origin)\n", CLAIM_NEW),
]

for name, old, new in EDITS:
    n = src.count(old)
    if n != 1:
        print("ERROR: anchor '%s' found %d times (expected 1) - main.lua not modified" % (name, n))
        sys.exit(1)
for name, a, b, new in SLICES:
    if src.count(a) != 1 or src.count(b) != 1 or src.index(a) >= src.index(b):
        print("ERROR: slice '%s' markers not found exactly once in order - main.lua not modified" % name)
        sys.exit(1)

for name, old, new in EDITS:
    src = src.replace(old, new, 1)
# ทำ slice จากท้ายไปต้นเพื่อไม่ให้ตำแหน่งเลื่อน: Claim ก่อน แล้วค่อย Death
for name, a, b, new in reversed(SLICES):
    i = src.index(a)
    j = src.index(b, i + 1)
    src = src[:i] + new + src[j:]
path.write_text(src, encoding="utf-8")
print("SURVIVE2 patch applied: %d edits + %d slices" % (len(EDITS), len(SLICES)))
