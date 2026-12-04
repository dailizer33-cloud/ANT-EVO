#!/usr/bin/env python3
"""Static regression checks สำหรับ main.lua (Phase 0)

ไม่ใช่เทสต์พฤติกรรม (สคริปต์รันนอก Roblox ไม่ได้) แต่ล็อกเคสที่เคยพบไม่ให้ย้อนกลับ:
  F2  setFullAuto ต้องคุม autoEvolve และ Evolve ต้องผ่าน evolveHeld()
  F3  applyProfile ต้องเรียก setFullAuto(true) ก่อนวนตั้งค่ารายฟีเจอร์
  F7  ห้ามมีข้อความ SKY WARP ที่ไม่ตรงกับโค้ด
  P0  ตัวนับ baseline และการส่งออกต้องยังอยู่

ใช้: python3 tests/static_check.py [main.lua]
"""
import sys

path = sys.argv[1] if len(sys.argv) > 1 else "main.lua"
src = open(path, encoding="utf-8").read()
fails = []


def check(ok, msg):
    print(("PASS  " if ok else "FAIL  ") + msg)
    if not ok:
        fails.append(msg)


def between(start, end):
    i = src.find(start)
    j = src.find(end, i + 1) if i >= 0 else -1
    return src[i:j] if i >= 0 and j > i else ""


set_full = between("local function setFullAuto(", "-- PAGES")
check("S.autoEvolve = enabled" in set_full, "F2: setFullAuto ตั้งค่า autoEvolve ตามสถานะ Full Auto")

evolve_lines = [l for l in src.splitlines() if "S.autoEvolve and now >= S.evolvePausedUntil" in l]
check(len(evolve_lines) == 1 and "evolveHeld(now)" in evolve_lines[0],
      "F2: เงื่อนไข Evolve ใน huntTick ผ่าน evolveHeld()")
check("local function evolveHeld(" in src and "EvolveHoldDuringBossOrWorm" in src,
      "F2: evolveHeld() และ CFG.EvolveHoldDuringBossOrWorm มีอยู่")

prof = between("local function applyProfile(", "local pHome")
a = prof.find("setFullAuto(true)")
b = prof.find("for _, id in ipairs(FEAT_ORDER)")
check(0 <= a < b, "F3: applyProfile เรียก setFullAuto(true) ก่อนตั้งค่ารายฟีเจอร์")

check("SKY WARP" not in src, "F7: ไม่มีข้อความ SKY WARP")

check("S.base = {" in src and "local function baselineSnapshot()" in src, "P0: ตัวนับ baseline อยู่ครบ")
check("baseline = baselineSnapshot()," in src, "P0: SAVE NAME LOG ส่งออก baseline")
check("S.base.biteNil" in src and "S.base.warpSafe" in src and "S.base.targetSwitch" in src,
      "P0: ตัวนับ Bite(nil) / warp / สลับเป้า ถูกนับ")

if fails:
    print("\n%d check(s) failed" % len(fails))
    sys.exit(1)
print("\nall checks passed")
