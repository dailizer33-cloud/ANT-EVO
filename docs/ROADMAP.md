# แผนพัฒนาระบบ FULL AUTOFARM — ANT-EVO

อ้างอิงสถาปัตยกรรมใน [ARCHITECTURE.md](ARCHITECTURE.md) · แต่ละ phase จบด้วยผลลัพธ์ที่ "ใช้งานได้เท่าเดิม" เสมอ (ไม่มี phase ที่ระบบพังค้างระหว่างทาง)

---

## Phase 0 — ฐานโครงการ (ความปลอดภัยในการแก้โค้ด)

**เป้าหมาย:** แก้โค้ดได้โดยไม่กลัวเสีย เพราะตรวจอัตโนมัติได้

- [ ] ติดตั้ง luacheck + StyLua (เช็กไวยากรณ์/ตัวแปรค้าง)
- [ ] เพิ่ม smoke test นอกเกม: โหลด main.lua ในสภาพแวดล้อม mock (mock `game`, `task`, `Instance`) ให้ผ่านถึงบรรทัดโหลดโดยไม่ error — จับ syntax/runtime พื้นฐานได้
- [ ] เพิ่ม GitHub Actions: รัน luacheck + smoke test ทุก push
- [ ] สร้าง `CHANGELOG.md` เริ่มจาก v6.4

**เสร็จเมื่อ:** CI เขียว, แก้โค้ดแล้วรู้ทันทีว่าพังไหม

---

## Phase 1 — แยกโมดูล Layer 1 (Core) แบบ zero-behavior-change

**เป้าหมาย:** ย้ายโค้ดที่ "บริสุทธิ์" ออกก่อน (ไม่พึ่งเกมโดยตรง)

- [ ] `core/config.lua` — ย้าย `CFG` + `validateConfig` + `normalizeKeywords` (main.lua:5–143)
- [ ] `core/state.lua` — ย้าย `S`, `G` ให้อยู่ที่เดียว ยังไม่เปลี่ยนวิธีเข้าถึง
- [ ] `core/events.lua` — สร้าง bus ใหม่ (ยังไม่ย้ายผู้ใช้เก่า)
- [ ] `build/bundle.lua` v0 — รวมไฟล์กลับเป็น main.lua แบบ concat ตรง ๆ ตรวจ diff ว่าผลรวมตรงกับของเดิม

**เสร็จเมื่อ:** `main.lua` (bundled) ทำงานเหมือนเดิม 100% + diff ตรวจสอบได้

---

## Phase 2 — แยก Layer 2 (Infrastructure)

**เป้าหมาย:** ย้ายส่วนที่คุยกับเอนจินเกมโดยไม่ตัดสินใจเชิงกลยุทธ์

- [ ] `infra/perf_manager.lua` (ส่วน 3) + `infra/graphics_manager.lua` (ส่วน 5)
- [ ] `infra/noclip.lua` (ส่วน 4)
- [ ] `infra/world_index.lua` — รวม incremental index + census (ส่วน 6–7)
- [ ] `infra/remotes.lua` — `fireRemote/resolve` + แคช
- [ ] `infra/terrain_probe.lua` — LOS/พื้นราบ/สิ่งกีดขวาง (ส่วน 9–10)
- [ ] `infra/movement.lua` — pathfinding + roam + teleport (ส่วน 12–13)

**เสร็จเมื่อ:** โมดูล infra ไม่มีการอ้างถึง GUI และไม่มี keyword ของเกม hard-code ค้างอยู่ในตัว

---

## Phase 3 — แยก Layer 3 (Domain) + Scheduler

**เป้าหมาย:** หัวใจของ full autofarm — พฤติกรรมทั้งหมดกลายเป็น task ใน scheduler

- [ ] `core/scheduler.lua` — รับ task `{ name, interval, priority, activeWhen, fn }`; Heartbeat เดียวขับเคลื่อน
- [ ] `domain/scanner.lua` (ส่วน 11) — คืน target list พร้อมคะแนน (boss > ใกล้ > ไม่อยู่เซฟ)
- [ ] `domain/hunt.lua` — refactor huntTick เป็น state machine: `IDLE → APPROACH → ATTACK → RECOVER` (ส่วน 19)
- [ ] `domain/safety.lua` — safe escape + stuck + respawn (ส่วน 14–16) พร้อม priority สูงสุด
- [ ] `domain/collector.lua` (ส่วน 17), `domain/worm.lua` (ส่วน 18)
- [ ] `domain/progression.lua` — rebirth + evolve + robux guard (ส่วน 20)
- [ ] `domain/rejoin.lua` (ส่วน 21), `domain/event_listener.lua` (ส่วน 22)

**เสร็จเมื่อ:** ลบ huntTick ตัวเดิมออก, ทุกงานวิ่งผ่าน scheduler และปิด/เปิดรายตัวได้จาก config

---

## Phase 4 — แยก Layer 4 (UI)

- [ ] `ui/theme.lua` + `ui/widgets.lua` (ส่วน 23 ช่วงต้น)
- [ ] `ui/pages/*` — หนึ่งไฟล์ต่อแท็บ (home/combat/move/auto/system)
- [ ] `ui/hud.lua` — updateHeader/updateDetails อ่านสถานะผ่าน State.get เท่านั้น
- [ ] `profiles.lua` — save/load 5 ช่อง + autoload

**เสร็จเมื่อ:** UI เปลี่ยนธีม/เพิ่มหน้าใหม่ได้โดยไม่แตะ domain

---

## Phase 5 — ความสามารถใหม่ของ Full Autofarm (หลังโครงสร้างนิ่ง)

เรียงตามคุณค่าต่อผู้ใช้ / ความเสี่ยง:

1. **Import/Export config จากหน้า SYSTEM** — คัดลอก config เป็นข้อความ เอาไปแปะเครื่องอื่น
2. **Priority mode ผู้ใช้เลือกเอง** — เช่น `worm-first` / `boss-first` / `rebirth-farm` เป็น preset ของ scheduler แทน toggle หลายปุ่ม
3. **Session stats บน HOME** — kill/hour, rebirth/hour, worm/hour (นับจาก event bus ที่มีอยู่แล้ว ไม่ต้อง poll)
4. **Error watchdog** — นับ error ต่อนาที เกิน threshold → รีเซ็ต task นั้น (ต่อยอด `S.errCount` เดิม)
5. **Worm rain smart-roam** — จดจำตำแหน่งหนอนที่เจอบ่อย ใช้เป็น roam point ช่วงฝนหนอน (ต่อยอด census)

---

## Phase 6 — Release Process

- [ ] `build/bundle.lua` ฉบับสมบูรณ์: รวมตามลำดับ layer + ตรวจชื่อซ้ำ + รายงานขนาด
- [ ] CI: bundle → luacheck → smoke test → แนบ main.lua ไว้ใน release
- [ ] เวอร์ชันเดียวที่ต้องแก้: `core/config.lua` (VERSION) — ไฟล์อื่นอ่านจาก config
- [ ] Tag ตามรุ่น: v6.5 (refactor จบ Phase 4), v7.0 (เริ่ม Phase 5)

---

## ประมาณการและลำดับความเสี่ยง

| Phase | ขนาดงาน | ความเสี่ยง | เหตุผล |
|-------|---------|-----------|--------|
| 0 | S | ต่ำ | เพิ่มเครื่องมือ ไม่แตะ logic |
| 1 | S | ต่ำ | ย้ายโค้ดบริสุทธิ์ ตรวจ diff ได้ |
| 2 | M | กลาง | มี cache/lifecycle ต้องระวังลำดับ apply/restore |
| 3 | L | สูง | huntTick คือหัวใจ — refactor เป็น state machine ต้องทดสอบพฤติกรรมในเกม |
| 4 | M | กลาง | GUI ผูก S แน่น ต้องผ่าน State.get ทั้งหมด |
| 5 | M (ต่อฟีเจอร์) | ต่ำ–กลาง | ทำบนโครงสร้างที่นิ่งแล้ว |
| 6 | S | ต่ำ | เครื่องมือ build |

**กฎห้ามฝ่า:** ทุก phase จบแล้ว bundle ต้องรันได้จริงในเกม (ทดสอบในเกมโดยผู้ใช้) ก่อน merge — เพราะไม่มีวิธีทดสอบพฤติกรรมเกมแบบอัตโนมัติ
