# สถาปัตยกรรมระบบ FULL AUTOFARM — ANT-EVO (NEWTJ HUNT MODE)

วิเคราะห์จาก `main.lua` รุ่น v6.4 (2,370 บรรทัด) ณ commit `3ab9b14`

---

## 1. สถานะปัจจุบัน (As-Is)

โค้ดทั้งหมดอยู่ในไฟล์เดียว (`main.lua`) แต่แบ่งเป็นส่วนเชิงตรรกะชัดเจนด้วย comment header:

| # | ส่วน | บรรทัด (ประมาณ) | หน้าที่ |
|---|------|-----------------|---------|
| 1 | `CFG` + validation | 5–143 | ค่าตั้งทั้งหมด + `validateConfig()` บังคับช่วงค่า |
| 2 | Relaunch guard | 146–162 | ตรวจ `NEWTJ_FARM_STOP` ป้องกันรันซ้ำ (getgenv) |
| 3 | PERF profiles | 163–211 | Off/Lite/Ultra: ลด tick, scan, UI, raycast, angles |
| 4 | Noclip | 214–242 | cache รายการ part + apply/restore ตามเฟรม |
| 5 | LITE/ULTRA graphics | 244–380 | ปิดเอฟเฟกต์/แสง/Decal + `pumpGraphics()` worker เดียว |
| 6 | World index (incremental) | 382–440 | traverse ครั้งเดียว แล้ว event-driven ผ่าน `ChildAdded/Removed` |
| 7 | CENSUS | 392–440 | เก็บ "ชื่อจริง" จาก Workspace/Remote ทำตารางจับคู่ |
| 8 | stop() lifecycle | 442–467 | ตัด connection, คืนค่าเดิมทั้งหมด |
| 9 | Utils | 469–553 | `getChar/resolve/fireRemote/getPosition/isBoss/faceTowards` + LOS raycast |
| 10 | Terrain / obstacle | 554–618 | ตรวจพื้นราบ, สิ่งกีดขวาง, กระโดดข้าม (`tryJumpObstacle`) |
| 11 | SCAN | 625–676 | หาเป้าหมายจาก keywords (hunt/boss/safe/buff) ใน scan radius |
| 12 | MOVEMENT | 677–777 | PathfindingService + waypoint + noclip walk + teleport |
| 13 | ROAM | 778–807 | เดินหาเป้าเองเมื่อไม่มีเป้า (roam point มีอายุ) |
| 14 | SAFE ZONE ESCAPE | 808–866 | หาจุดออกจากเซฟโซน + warp ถ้าเกิน timeout |
| 15 | STUCK RECOVERY | 867–931 | วัด progress จริง (StuckWindow) → sky warp recovery |
| 16 | RESPAWN | 932–981 | จัดการตาย/รีสปอว์น + cooldown |
| 17 | AUTO COLLECT | 982–1014 | เก็บ buff/orb ตาม interval |
| 18 | WORM COLLECT | 1015–1097 | `CollectWorm` ทีละ ID + seek หนอนช่วงฝนหนอน |
| 19 | HUNT | 1098–1306 | หัวใจหลัก: เลือกเป้า → เดินเข้า → กัด → skill/ability/evolve |
| 20 | ROBUX GUARD | 1307–1447 | ปิดหน้าต่างซื้อ Robux อัตโนมัติ (hook MarketplaceService) |
| 21 | AUTO REJOIN | 1448–1530 | หลุดห้อง → ย้อน JobId เดิม, retry ตามลำดับ |
| 22 | EVENT / SHOUT listeners | 1531–1582 | ฟัง `OnClientEvent` (EventFx, Shout) → เปิดโหมดฝนหนอน/เปลี่ยนเป้า |
| 23 | GUI | 1583–2242 | แท็บ HOME / COMBAT / MOVE / AUTO / SYSTEM, collapse, profiles |
| 24 | Main loops + boot | 2243–2370 | `Heartbeat → huntTick`, ลูปสถานะ UI, โหลด profile อัตโนมัติ |

**จุดแข็ง:** state รวมศูนย์ (`S`), มี perf profile, มี recovery ครบ (stuck/safe/respawn/rejoin), มี guard ป้องกันความเสียหาย (Robux), world index แบบ incremental ลดภาระ CPU

**จุดอ่อน:**
- ทุกส่วนอ้างถึง `S`, `CFG`, `G` ร่วมกัน → แก้ทีเดียวกระทบทั้งไฟล์ ทดสอบยาก
- HUNT (บรรทัด 1098–1306) ผสม 3 หน้าที่: เลือกเป้า, เคลื่อนที่, ยิง remote
- GUI อ่าน/เขียน `S` โดยตรงทั่วไฟล์ → ไม่มีขอบเขตชั้นข้อมูล
- ไม่มี build pipeline: แก้ไฟล์ใหญ่ไฟล์เดียว, ไม่มี lint/test/CI

---

## 2. สถาปัตยกรรมเป้าหมาย (To-Be)

แบ่งเป็น **4 ชั้น (Layers)** + ทิศทางการพึ่งพาไปข้างเดียว (บน → ล่าง) เพื่อให้ยัง bundle กลับเป็นไฟล์เดียวสำหรับ executor ได้

```
┌─────────────────────────────────────────────────────────┐
│  LAYER 4: PRESENTATION (UI)                             │
│  ui/theme · ui/framework · ui/pages/* · ui/hud          │
│  อ่านสถานะผ่าน State.get() เท่านั้น ห้ามแตะโมดูลล่างตรง ๆ │
├─────────────────────────────────────────────────────────┤
│  LAYER 3: DOMAIN (พฤติกรรม autofarm)                    │
│  hunt · targeting · collector · worm · rebirth/evolve   │
│  guardian (robux) · rejoin · event_listener             │
├─────────────────────────────────────────────────────────┤
│  LAYER 2: INFRASTRUCTURE (ความสามารถเกม/ตัวเกม)          │
│  world_index · remotes · movement · terrain_probe       │
│  noclip · perf_manager · graphics_manager               │
├─────────────────────────────────────────────────────────┤
│  LAYER 1: CORE (พื้นฐาน)                                │
│  config · state · events( bus ) · scheduler · lifecycle │
└─────────────────────────────────────────────────────────┘
```

### โครงสร้างไฟล์เป้าหมาย

```
src/
├── core/
│   ├── init.lua            -- bootstrap: relaunch guard, stop(), service refs
│   ├── config.lua          -- CFG + validateConfig + presets
│   ├── state.lua           -- S (สถานะเดียวของระบบ) + State.get()/set()
│   ├── events.lua          -- bus เล็ก ๆ: on/emit (tick, target, status, error)
│   └── scheduler.lua       -- จัดงานตาม interval ต่อโหมด (Bite/Collect/Worm/...)
├── infra/
│   ├── world_index.lua     -- incremental index + census (ส่วน 6–7)
│   ├── remotes.lua         -- fireRemote, resolve, แคช remote ที่พบ
│   ├── movement.lua        -- pathfinding, waypoint, roam, teleport (ส่วน 12–13)
│   ├── terrain_probe.lua   -- พื้นราบ/สิ่งกีดขวาง/LOS (ส่วน 9 ครึ่งหลัง + 10)
│   ├── noclip.lua          -- ส่วน 4
│   ├── perf_manager.lua    -- PERF profiles + fpscap (ส่วน 3)
│   └── graphics_manager.lua-- LITE/ULTRA + pumpGraphics (ส่วน 5)
├── domain/
│   ├── scanner.lua         -- SCAN: คืนเป้าหมายที่ดีที่สุด (ส่วน 11)
│   ├── hunt.lua            -- state machine ล่า: IDLE→APPROACH→ATTACK→SKILL (ส่วน 19)
│   ├── safety.lua          -- safe zone escape + stuck recovery + respawn (ส่วน 14–16)
│   ├── collector.lua       -- buff/orb (ส่วน 17)
│   ├── worm.lua            -- worm collect + worm rain mode (ส่วน 18)
│   ├── progression.lua     -- rebirth + evolve + robux guard (ส่วน 20 + rebirthScan)
│   ├── rejoin.lua          -- auto rejoin (ส่วน 21)
│   └── event_listener.lua  -- EventFx/Shout OnClientEvent (ส่วน 22)
├── ui/
│   ├── theme.lua           -- สี/ฟอนต์/ขนาด
│   ├── widgets.lua         -- new/corner/pad/tx/toggle/slider
│   ├── pages/              -- home.lua, combat.lua, move.lua, auto.lua, system.lua
│   └── hud.lua             -- updateHeader / updateDetails (ข้อความสถานะ)
└── profiles.lua            -- บันทึก/โหลด 5 ช่อง + auto-load

build/bundle.lua            -- รวม src/* กลับเป็น main.lua ไฟล์เดียว (เรียงตาม layer)
```

### หลักการสำคัญ

1. **State เดียว ผ่าน core/state.lua** — โมดูลอื่นอ่านผ่าน getter เท่านั้น การเขียนสถานะสำคัญ (เช่น `running`, `fullAuto`) ทำผ่าน event bus เพื่อให้ UI อัปเดตโดยไม่ poll
2. **Scheduler แทน while loop กระจาย** — ทุกงานเป็น "task" ที่มี `{ name, interval, fn, activeWhen }` สมัครกับ scheduler; Heartbeat เดียวเรียก scheduler → ง่ายต่อ perf profile (แค่ขยาย interval)
3. **Domain ไม่รู้จัก GUI** — UI สั่งงานผ่าน events เท่านั้น (เช่น `emit("toggle", "worm", true)`)
4. **Bundle กลับเป็นไฟล์เดียว** — executor รันไฟล์เดียวได้เท่านั้น ดังนั้น `build/bundle.lua` รวมตามลำดับ layer 1→4 และตรวจด้วย luacheck ก่อน commit (main.lua คือ build artifact)
5. **คงพฤติกรรมเดิมขณะ refactor** — แต่ละ phase ต้องผลลัพธ์เหมือนเดิม (hunt loop, recovery, guard) ก่อนไป phase ถัดไป

---

## 3. แผนผังข้อมูล / สถานะ (Data Flow)

```
RunService.Heartbeat
        │
        ▼
   Scheduler (ทุก dt, กรองตาม perf().tick)
        │
        ├─ Scanner.scan()      ──ใช้──▶ WorldIndex ──▶ (keywords + census)
        ├─ Hunt.tick()         ──ใช้──▶ Movement, Remotes, TerrainProbe
        ├─ Collector.tick()    ──ใช้──▶ WorldIndex, Movement
        ├─ Worm.tick()         ──ใช้──▶ Remotes(CollectWorm), Movement
        ├─ Progression.tick()  ──ใช้──▶ Remotes(Rebirth/Evolve), Guardian
        ├─ Safety.tick()       ──ใช้──▶ TerrainProbe, Movement
        └─ EventListener (OnClientEvent → emit "wormRain"/"bossDown")
                                   │
                                   ▼
                            State + Events bus ──▶ UI/HUD (แสดงผล, ไม่คำนวณ)
```

ตัวจบวงความเสี่ยงทั้งหมด: `Safety` (stuck/safe/respawn) มีสิทธิ์ override ทุก task อื่น — ต้องคงลำดับนี้ใน scheduler (priority: Safety > Worm(rain) > Hunt > Collect > Progression)

---

## 4. ข้อจำกัดที่ต้องยอมรับในการออกแบบ

- สภาพแวดล้อมรันคือ Roblox executor ฝั่ง client: ไม่มี `require` ระบบไฟล์, ไม่มี test runner ในเกม → ทดสอบได้ด้วย static check + โหลดจริงเป็น smoke test
- `getgenv/gethui/hookfunction/setfpscap` อาจไม่มีทุก executor → ทุกจุดใช้ต้องมี pcall/feature-detect (โค้ดเดิมทำถูกแล้ว ต้องคงไว้)
- ชื่อ remote/โมเดลเกมเปลี่ยนได้ตลอด → คงระบบ keywords + census เป็นแหล่งความจริง และเพิ่มหน้า SYSTEM ให้ import/export config เป็นข้อความได้
