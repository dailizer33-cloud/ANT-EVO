# ANT-EVO — แผนพัฒนารวม (Merged Development Plan)

- วันที่: 2026-12-04
- ฐานโค้ดที่ตรวจ: `main` @ `63828e6` (main.lua 2,402 บรรทัด, ในโค้ดขึ้น NEWTJ HUNT MODE v6.5)
- สถานะ: **แผนเท่านั้น ยังไม่แก้ main.lua** เริ่มลงมือที่ Phase 0 ใน branch แยก ห้ามรวมเข้า main จนกว่าจะผ่านเกณฑ์ของเฟสนั้น

## 1. เป้าหมาย

เปลี่ยน Full Auto จาก "เปิดธงทุกตัวพร้อมกัน" เป็นระบบที่ **ทุกช่วงเวลามีเป้าหมายเดียวที่ active, วัดผลได้, และโค้ดใหม่ต้องชนะโค้ดเดิมด้วยตัวเลข** ก่อนได้เป็นค่าเริ่มต้น
ส่งมอบสุดท้ายยังเป็น `main.lua` ไฟล์เดียว (executor ส่วนใหญ่รันสคริปต์เดียว) โดยพัฒนาเป็นโมดูลใน `src/` แล้ว bundle

## 2. ผลตรวจโค้ดจริง (main.lua @ 63828e6)

| # | สิ่งที่พบ | ตำแหน่ง |
|---|-----------|---------|
| F1 | Full Auto = เปิดธง hunt, bite, skill, rebirth, roam, collect, worm, ability, fly, aimlock, noclip พร้อมกัน ไม่มีนิยาม "เป้าหมายของเซสชัน" | `setFullAuto` |
| F2 | `autoEvolve` เริ่มเป็น `true` และ `setFullAuto` ไม่แตะ ปิด Full Auto แล้ว Evolve ยังยิงตามนาฬิกา | `S` init, `huntTick` (บล็อก Evolve) |
| F3 | `applyProfile` ตั้งค่ารายฟีเจอร์ก่อน แล้วเรียก `setFullAuto(true)` ทับ ค่าที่เซฟไว้ถูกเขียนทับ (รวม noclip) | `applyProfile` |
| F4 | `S.bossOnly` ถูกเขียนแต่ไม่มีที่อ่าน บอสมีผลแค่ +250 ในคะแนน `pickTarget` | `S.bossOnly`, `pickTarget` |
| F5 | Bite ยิง `FireServer(nil)` แม้ไม่มีเป้า รวมถึงตอน roam และหนีเซฟโซน เพราะบล็อกยิงอยู่นอก if ของการล่า | `huntTick` |
| F6 | ฝนหนอนแทรกก่อน `pickTarget()` เว้นแต่เป้าปัจจุบันเป็นบอส บอสกับหนอนไม่ได้ถูกประเมินในรอบเดียวกัน | `huntTick`, `wormGoalPos` |
| F7 | ข้อความ "RECOVERING (SKY WARP)" ไม่ตรงกับโค้ด (จริงคือ CFrame warp ไปหลังมอนหรือจุดหนี) และ `SkyWarpDuration` ใช้เป็นแค่พื้นของ `RespawnCooldown` | `startStuckRecovery`, `updateDetails`, `validateConfig` |
| F8 | `autoCollectTick` ยิง `Collect` พร้อม ID ของทุกชิ้นในรัศมี `ScanRadius` (600) ไม่กรองระยะ ไม่ตรวจว่าเก็บสำเร็จ ส่วนหนอนมีกติกาดีกว่า (ระยะ, เพดานครั้ง, ล้างเมื่อ ID หาย) | `autoCollectTick`, `wormTick` |
| F9 | Move/Ability ใช้ `FireServer(direction, nil)` ตาม `SKILL_BOOK` แล้ว (commit ล่าสุด) เอกสารเก่าที่บอกว่าเดาชื่อรีโมต Lightning/Zap ล้าสมัย | `huntTick`, `SKILL_BOOK` |
| F10 | Census เก็บชื่อที่เจอจริงแต่ไม่ย้อนกลับไปเปลี่ยนการล่า ต้อง export แล้วแก้ CFG ด้วยมือ | `Census`, `exportNameLog` |
| F11 | `huntTick` รวมการเลือกเป้า การเดิน และการยิงรีโมตไว้ในฟังก์ชันเดียว ไม่มีชุดทดสอบ/CI | `huntTick` |

**ของเดิมที่ดีและต้องเก็บ:** WorldIndex แบบ incremental + Census, Robux guard (ไม่กด Buy), Auto Rejoin (ห้องเดิมก่อน), PERF Off/Lite/Ultra + คืนกราฟิก, โปรไฟล์ 5 ช่อง (writefile + ENV fallback), กติกาหนอนรายตัว, `stop()` ผ่าน `NEWTJ_FARM_STOP`

## 3. ที่มาของแผน: เอกสาร 7 ฉบับ → สิ่งที่นำมาใช้

| เอกสาร | นำมาใช้ | ไม่นำมาใช้ |
|--------|---------|-------------|
| Colony Director | แกนหลัก: Sense/Director/Act, snapshot, goal เป็นฟังก์ชันบริสุทธิ์, Intent ชุดปิด, Full Auto = โปรไฟล์นโยบาย, A/B ก่อนตัด Bite(nil) | — |
| LEDGER v7 | วัด baseline ก่อนแก้, Ledger ผลตอบแทน, ZoneAtlas, Gate รีโมตทางเดียว, KPI, โค้ดใหม่ต้องชนะเก่า | bandit เต็มรูปแบบจนกว่าจะมีข้อมูล |
| V2 Objective-Driven | เกณฑ์ตรวจรับ, Movement เจ้าเดียว, ยืนยันผลเก็บของ, Safety override | — |
| vNext (เลือกงาน) | เคสทดสอบ F2 และ F3 | ส่วนเซิร์ฟเวอร์ตรวจสิทธิ์ (ใช้ได้เฉพาะเกมที่เป็นเจ้าของ) |
| Full Auto Farm (Orchestrator) | Maid/cleanup ทุก connection, job คืน DONE/WAIT/RETRY/CANCELLED, movement lease, telemetry | ส่วน Server contract (FarmRequest/FarmResult) |
| 6 ชั้น + Utility AI | สูตร utility, telemetry (XP/hr, stuck rate) | humanized jitter / ส่วนหลบการตรวจจับ |
| Agents + Digital Twin | แนวคิด Event Normalizer เท่านั้น | agents, A2A, digital twin (ซับซ้อนเกินสคริปต์ไฟล์เดียว) |

## 4. สถาปัตยกรรมเป้าหมาย

สามจังหวะ คนละความถี่ ห้ามรวมกลับเป็นฟังก์ชันเดียว

- **Sense (~2 Hz):** อ่านโลก สร้าง snapshot แช่แข็ง
- **Director (~5 Hz):** ทุก goal ให้คะแนน utility เลือกใบเดียว ล็อกกันสลับ
- **Act (ต่อเฟรม):** Motor เดินตาม Intent เท่านั้น, Combat/Economy ยิงเฉพาะเมื่อถูกสั่ง ผ่าน Gate

คร่อมทุกชั้น: Config/validate, Maid (cleanup), Recorder (บันทึกย้อนหลัง), Profiles (เก็บนโยบาย ไม่ใช่ธง)

```
ANT-EVO/
  legacy/main.lua            v6.4/6.5 ต้นฉบับ ไม่แก้ (ฐานเปรียบเทียบ)
  src/core/      boot, config, bus, maid, clock
  src/sense/     world_index, census, classify, snapshot, loot_grid, remotes
  src/director/  stack, goals/{survive,worm_rain,boss_window,progress,loot,hunt_route}
  src/act/       intent, motor, combat, economy, gate
  src/session/   guard, rejoin, profile
  src/memory/    ledger, zone_atlas            (Phase 4)
  src/ui/        panel (อ่าน snapshot ไม่เป็นเจ้าของติ๊ก)
  src/debug/     trace (ring buffer), recorder
  tools/bundle.lua   ต่อ src เป็น dist/main.lua
  spec/              เทสต์ตาราง snapshot ไม่ต้องต่อเกม
  docs/PLAN-MERGED.md
```

### สัญญากลาง (freeze ก่อนเขียนโค้ด)

```lua
snap = { clock,
  self    = { pos, hp, speed, inSafe, safeId, stuckProgress, combatLock },
  enemies = { { id, name, boss, pos, hp, dist } },
  worms   = { { id, pos, dist, tries } },
  loot    = { { id, name, pos, dist } },
  lootGrid= { cells = { [cellKey] = { count, value, lastSeen } } },
  zones   = { { id, name, pos, radius } },
  events  = { wormRainLeft, bossDownAge, list },
  remotes = { bite, move, collect, collectWorm, evolve, rebirth, ability },
  map     = { hereSector, bestSector } }

goal.consider(snap) -> { id, utility(0..1), urgency("critical"|"normal"), lockFor, intent, combat }

Intent เดิน: Goto{pos,speed,arrival} | Hold{face} | Strafe{enemyId,radius}
             | Escape{fromZone} | Recover{step} | Idle
Intent ยิง : Bite{targetId} | Skill{targetId,dir} | Ability | Collect{ids} | Worm{id}
             (combat = nil แปลว่าห้ามยิง)

Job = { id, canRun, estimate, start, tick, verify -> {ok,dEXP,timeSpent}, abort }
        tick คืน DONE | WAIT | RETRY | CANCELLED พร้อม reason
Gate.fire(remoteKey, args, { cooldown, dedupeKey, expect })   -- ประตูรีโมตทางเดียว
Motor.setGoal(pos, opts) / Motor.stop()                       -- เจ้าของการเดินเดียว
```

ไดรเวอร์การเดินมีได้ทีละตัวต่อ Intent: GroundNoclip (เมื่อนโยบายขอ), Path (เมื่อปิด noclip), Teleport (เฉพาะ Recover ขั้น warp) ห้าม noclip กับ path แย่งกันในเฟรมเดียว

### น้ำหนักเริ่มต้นของโปรไฟล์ FullColony (ข้อมูล ไม่ใช่ลำดับ if)

| goal | utility | เงื่อนไข |
|------|---------|----------|
| survive | 1.00 | อยู่ในเซฟโซน / เลือดวิกฤต / ติดแข็ง (critical แทรกได้เสมอ) |
| worm_rain | 0.92 | หน้าต่างอีเวนต์เปิด และหนอนมี ID ที่ยังไม่หมดโควต้า |
| boss_window | 0.85 | บอสในระยะ หรือ shout "is down" ยังใหม่ (critical เฉพาะระยะโจมตี) |
| progress | 0.70 | เกต evolve/rebirth เปิด และไม่ได้ล็อกต่อสู้ |
| loot (magnet) | 0.55 | ของมีค่าอยู่ในงบระยะ และไม่ได้ล็อกต่อสู้ |
| hunt_route | 0.40 | ค่าพื้น เดินเซกเตอร์ที่เคยมีมอนและเพิ่งไม่ถูกเยี่ยม |

โปรไฟล์อื่นสลับได้โดยไม่แก้โค้ด: FarmDense, BossOnly, WormOnly, SafeProgress
เมื่อมี Ledger (Phase 4) ให้ตัวเลขจริงมาแทนน้ำหนักเริ่มต้นทีละส่วน

## 5. Magnet Farming — ตัวเราเป็นแม่เหล็ก

**แนวคิด:** ตัวเราเป็นจุดดึงด้วย *ตำแหน่ง* คือยืนในจุดที่ของรอบข้างรวมกันมากที่สุด แล้วให้ระบบเก็บของเกมเองรับของที่อยู่ในรัศมี แทนการวิ่งไล่ทีละชิ้น

**ปัจจุบัน (F8):** ยิง Collect ทุก ID ใน 600 studs ไม่กรองระยะ ไม่ยืนยันผล และไม่มีจุดยืน

**ออกแบบ**
1. **Sense — `LootGrid`:** spatial hash (เซลล์ ~80–100 studs) เหนือ `WorldIndex.collectibles` + หนอน เก็บ count, value, lastSeen ต่อเซลล์ (ชื่อจาก Census, มูลค่าจริงจาก Ledger เมื่อมี)
2. **Goal `loot` โหมด magnet:** utility ∝ Σ มูลค่าของในรัศมีเก็บ ÷ (เวลาเดินไป + เวลายืนรอ) เลือกจุดยืนจากเซลล์ที่รวมของได้มากสุด ถึงแล้วเป็น `Hold` จน ID หายหมด แล้วย้ายกลุ่มถัดไป มี `lockFor` กันสลับไปมา
3. **ลำดับความสำคัญ:** รองจาก survive / worm_rain / boss_window และไม่แย่งตอน combat lock
4. **Act:** Motor เดินไปจุดยืน (เจ้าของเดียว) Gate ส่ง `Collect` เฉพาะ ID ที่อยู่ในรัศมีที่วัดได้ พร้อม cooldown + dedupe
5. **Verify:** ID ที่ยังอยู่เกิน T วินาทีหลังยิงนับเป็นพลาด ถึงเพดานแล้วพัก ID นั้น (ยกตรรกะ `wormTries` มาใช้กับของทั่วไป) Ledger บันทึกรัศมีที่เกมรับจริงจาก ID ที่หายไป
6. **Safety:** ไม่ปักจุดในเซฟโซน (ใช้ ZoneAtlas จาก Phase 4) ไม่ใช้ noclip หรือ warp ลัดไปกองของ

**KPI:** ชิ้น/นาที สูงกว่า baseline, อัตราเก็บสำเร็จสูงขึ้น, ระยะเดินต่อชิ้นลดลง, remote ซ้ำโดยไม่มีเหตุผล = 0

**นอกขอบเขต:** การดึงของมาที่ตัวด้วยการย้าย/reparent ชิ้นของ หรือยิง Collect ให้ไกลกว่ารัศมีที่เกมกำหนด (เป็นการบิดสถานะที่ใช้ร่วมกับผู้เล่นอื่น)

## 6. เฟสพัฒนา (ทุกเฟสจบต้อง bundle แล้วเล่นจริงได้)

### Phase 0 — วัดของเดิม + แก้จุดเสี่ยงต่ำ (branch `plan/p0-baseline`)
- วัด baseline 3 เซสชัน (30–60 นาที/เซสชัน): XP/นาที, ตาย/ชม., stuck/ชม., warp/นาที, respawn ตอนว่าง/นาที, จำนวน Bite ที่ `targetId=nil`, worm no-id, ชื่อมอนที่ Census จับได้แต่ keyword ไม่ตรง, สลับเป้า/นาที, **ของที่ยิง Collect vs ที่หายจริง**
- แก้เล็ก พฤติกรรมเปลี่ยนน้อย:
  - **F2:** ปิด Full Auto ต้องหยุด Evolve ด้วย และ Evolve ไม่ยิงกลางสู้ (เจ้าของ repo ตัดสินว่าจะเปลี่ยนค่าเริ่มต้น `autoEvolve` เป็น `false` ด้วยหรือไม่)
  - **F3:** `applyProfile` ไม่ให้ `setFullAuto(true)` เขียนทับค่ารายฟีเจอร์ที่เซฟไว้
  - **F7:** แก้ข้อความ SKY WARP ให้ตรงกับโค้ด
- **ไม่แก้ในเฟสนี้:** Bite(nil) (ต้อง A/B ใน Phase 2), คะแนนบอส, keyword, UI
- เพิ่ม luacheck + smoke test (CI)
- **จบเมื่อ:** มีบันทึก baseline เก็บไว้เทียบ และเคส F2/F3 มี test

### Phase 1 — แยกโมดูล พฤติกรรมเท่าเดิม
- ย้าย config, remotes, world index, locomotor, combat IO ออกจากก้อน ห่อ `huntTick` ทั้งก้อนเป็น goal ชั่วคราว `legacy_hunt`
- เพิ่ม Maid: ลงทะเบียน Heartbeat, CharacterAdded, DescendantAdded/Removing, OnClientEvent, task.spawn/delay ทุกตัว `stop()` เรียกซ้ำได้
- `tools/bundle.lua` เป็นส่วนของเฟสนี้ ไม่ใช่งานท้ายโปรเจกต์
- **จบเมื่อ:** `dist/main.lua` ไล่บอส/หนอน/เซฟโซนไม่ต่างจาก Phase 0, `stop()` ถอดคอนเนคชัน คืนกราฟิก/noclip ครบ, spec `classify` + `validateConfig` ผ่านโดยไม่เปิดเกม

### Phase 2 — Sense + Intent + Gate (พฤติกรรมเปลี่ยนจุดเดียว)
- สร้าง snapshot (รวม `lootGrid`), Intent ชุดปิด, Gate รีโมตทางเดียว, Motor เจ้าเดียว
- `legacy_hunt` แปลง if เดิมเป็น Intent สมมูล
- **A/B 5 นาทีก่อนตัด Bite(nil):** ถ้า DPS ตกเพราะเกมใช้ Bite(nil) เป็น auto-aim ให้ใช้ `mode="cone"` เฉพาะตอนประชิด ห้ามกลับไปยิงทั้ง roam
- **จบเมื่อ:** ไม่มีรีโมตนอก Gate, Bite(nil) ระหว่าง roam/หนีเซฟโซน = 0 (หรือเหลือเฉพาะ cone ตอนประชิด) และจดตัวเลขเทียบ Phase 0

### Phase 3 — Director แทน legacy_hunt
- ลง survive, worm_rain, boss_window, hunt_route (hunt_route ยังสุ่มจุดได้ แต่ต้องส่ง Intent `Goto`)
- UI บรรทัดสถานะแสดง `GOAL <id> u=<utility> lock <s> WHY <เหตุผล>` + trace 40 บรรทัดในแท็บ SYSTEM
- **spec จาก snapshot ปลอม:** เซฟโซนแม้มีบอสใกล้ → survive / ฝนหนอน+มอนธรรมดา → worm_rain / ฝนหนอน+บอสในระยะโจมตี → boss_window / ฝนหนอน+บอสไกล → worm_rain จนล็อกหมด / ไม่มีเป้า → hunt_route
- **จบเมื่อ:** ทุกการเปลี่ยนทางเดินชี้ goal id ได้ ไม่เหลือฟังก์ชันที่ทั้งเลือกเป้าและยิงรีโมต

### Phase 4 — Ledger + ZoneAtlas (ความจำและตัวเลข)
- **Ledger:** snapshot ก่อน/หลังทุก job → outcome `{ok, dEXP, dCurrency, timeSpent, risk}` EWMA (α=0.2) + หน้าต่าง 10 นาที แยกบัญชีตาม context `normal | wormrain | bossdown`
- **ZoneAtlas:** กริด ~80–100 studs เก็บ kills, deaths, stuck, travelTime, yield, ธงเซฟ, ธงพื้นเสีย `hunt_route` เลือกช่องที่เคยมีมอนและนานที่สุดที่ยังไม่ถูกเดินทับ ช่องที่ถูกมาร์กเซฟไม่ถูกเลือก
- บันทึก/โหลดข้ามเซสชันต่อ PlaceId (pattern เดียวกับ Profiles, มี `schemaVersion=1`)
- ตัวจัดเวลาแบบ UCB/epsilon-explore (≤10%) เป็นตัวเลือก **เปิดทีละช่วงเมื่อชนะ baseline >10% ต่อเนื่อง 30 นาที** ถ้าไม่ชนะไม่สลับค่าเริ่มต้น
- **จบเมื่อ:** เซสชันที่สองไม่เริ่มที่มุมว่างมุมเดิม, rejoin แล้วค่าที่เรียนรู้ไม่หาย, มีรายงานเทียบ legacy vs ใหม่จากเกมจริง

### Phase 5 — เศรษฐกิจ + Magnet + Progress + หลุดติด
- **Magnet Farming** ตามหัวข้อที่ 5 (ใช้ `lootGrid` จาก Phase 2, Atlas จาก Phase 4)
- ยืนยันผล Collect/CollectWorm: ID ยังอยู่เกิน T = พลาด, ถึงเพดานแล้วพัก
- `progress` เป็น goal: Invoke Evolve/Rebirth เฉพาะตอน combatLock ปิดและ guard ไม่ได้พัก evolve
- **บันไดหลุดติดเดียว:** repath → sidestep มุมพื้นราบ → ถอยสั้น → warp (งบ 2 ครั้ง/60 วินาที) → respawn เมื่องบหมดหรือ warp แล้วยังอยู่ในเซฟโซน
- **จบเมื่อ:** evolve ไม่ถูกเรียกขณะ goal เป็น boss_window/worm_rain, no-id และ ID ที่ยิงแล้วไม่หายต่ำกว่า Phase 0, warp/นาทีต่ำกว่า Phase 0 โดย respawn ตอนว่างไม่เพิ่ม

### Phase 6 — UI นโยบาย + แท็บ FARM
- ปุ่ม FULL AUTO เปลี่ยนเป็นตัวเลือกโปรไฟล์: FullColony / FarmDense / BossOnly / WormOnly / SafeProgress
- แท็บขั้นสูงยังเปิดไดรเวอร์ noclip/teleport ได้เพื่อดีบัก แต่ไม่ทำให้ Director หาย
- โปรไฟล์ 5 ช่องเดิมเก็บ policy + perf + alias + sector heat (ไม่เก็บธง 15 ตัว)
- แท็บ FARM: ตาราง yield สดต่อกลยุทธ์, goal ปัจจุบัน + เหตุผล, ปุ่ม EXPORT/IMPORT/RESET LEDGER, ติดแท็กชื่อที่ keyword ไม่ตรง (enemy/boss/loot/worm/ignore) แล้วเซฟเป็น alias ทับ keyword
- **จบเมื่อ:** โหลดสล็อตแล้วได้ goal ชุดเดิมโดยไม่ต้องเปิดธงทีละตัว, เพิ่มมอนใหม่ได้โดยไม่แก้ CFG ในซอร์ส

## 7. เกณฑ์ตรวจรับรวม

- ปิด Full Auto แล้วทุก job หยุด (รวม Evolve) และ Motor คืนการควบคุมทันที
- Movement มี owner เดียว, remote ทุกตัวผ่าน Gate, ไม่ยิงซ้ำโดยไม่มีเหตุผล
- XP/นาที ≥ baseline +20% ภายใน 2 สัปดาห์หลังเปิดตัวจัดเวลาใหม่เต็มรูปแบบ
- ตาย/ชม. ไม่สูงกว่า baseline, stuck/ชม. ลด ≥ 30%
- เวลา explore ≤ 10%, atlas ≤ 2,000 เซลล์, recorder ≤ 500 รายการ
- `dist/main.lua` ไฟล์เดียว ผ่าน luacheck + smoke test ก่อน merge ทุกครั้ง
- ทุกไฟล์ JSON ที่บันทึกมี `schemaVersion`

## 8. ความเสี่ยงและทางกัน

| ความเสี่ยง | ทางกัน |
|------------|--------|
| Bite(nil) อาจเป็น auto-aim ของเกม | ห้ามตัดมืด ๆ ต้อง A/B ใน Phase 2 |
| ชื่อเซฟโซน (safe/shop/npc) จำแนกผิด | ให้ติดแท็ก ignore ใน Phase 6, Atlas ไม่ให้ช่องนั้นเป็นเป้าเดิน |
| Path กับ noclip แย่งกันทำให้ตัวส่าย | locomotor ล็อกไดรเวอร์ต่อ Intent |
| executor ไม่เท่ากัน (writefile, hookfunction, gethui) | boot ตรวจความสามารถแบบ v6.4 ห้ามสมมติว่าครบ, ใช้ ENV fallback |
| แยกไฟล์แล้วลืม bundle จนรันในเกมไม่ได้ | bundle เป็นงานของ Phase 1 + CI ตรวจ |
| อ่าน stat/ชื่อ object พังเมื่อเกมอัปเดต | fallback หลายทาง + เตือนบน UI |
| หลาย AI/คนแก้โค้ดต่อกัน | freeze สัญญากลางใน `docs/CONTRACTS.md` + `schemaVersion` |

## 9. ขอบเขตและข้อจำกัด

- สคริปต์นี้เป็นฝั่ง client ที่รันผ่าน executor การใช้งานในเกมที่ไม่ใช่ของตนเองอาจขัดต่อ ToS ของ Roblox/เกม และเสี่ยงโดนแบน ควรทดสอบกับบัญชีรองและยอมรับความเสี่ยงเอง
- ส่วน "Server เป็นผู้ตรวจสิทธิ์" ในเอกสารต้นทางใช้ได้เฉพาะเกมที่ผู้ใช้เป็นเจ้าของ ไม่อยู่ในแผนนี้
- **ไม่อยู่ในแผน:** multi-agent / digital twin, การสุ่มจังหวะเพื่อหลบการตรวจจับ, การดึงของด้วยการย้ายชิ้นของ, การยิง Collect เกินรัศมีที่เกมกำหนด
- ผลวิเคราะห์มาจาก source inspection ยังไม่ได้รันในเกม ชื่อ remote/พารามิเตอร์ต้องยืนยันด้วย baseline ใน Phase 0

## 10. เริ่มทันที (Phase 0 checklist)

- [ ] แตก branch `plan/p0-baseline` จาก main
- [ ] ใส่ตัวนับ/บันทึก baseline (ไม่เปลี่ยนพฤติกรรม) แล้วเล่น 3 เซสชัน
- [ ] แก้ F2, F3, F7 พร้อม test
- [ ] เพิ่ม luacheck + smoke test
- [ ] เปิด issue "Full Autofarm — Colony Director" อ้างไฟล์นี้
