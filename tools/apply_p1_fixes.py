#!/usr/bin/env python3
"""P0 review fixes (docs/PLAN-MERGED.md Phase 0) — idempotent.

  1. evolveHeld(): บล็อก Evolve เฉพาะตอนมีบอสที่ยังมีชีวิตเป็นเป้า
     (เดิมบล็อกทุกครั้งที่มี S.target ทำให้ Auto Evolve แทบไม่ทำงานใน Full Auto)
  2. collectGone: นับใน handler DescendantRemoving ก่อน indexRemove
     (เดิมชิ้นที่หายถูกถอดจาก index ก่อนที่ autoCollectTick จะเห็น จึงนับได้ ~0)

ใช้: python3 tools/apply_p1_fixes.py   (แก้ main.lua ที่ root ของ repo)
"""
from pathlib import Path
import sys

MARK = "-- P0 fix:"
root = Path(__file__).resolve().parents[1]
path = root / "main.lua"
src = path.read_text(encoding="utf-8")

if MARK in src:
    print("P0 review fixes already applied")
    # P0.5/P0.6: ต่อด้วย tools/apply_p1_survive.py แล้ว tools/apply_p1_survive2.py (รันซ้ำได้)
    import subprocess
    rc = subprocess.call([sys.executable, str(root / "tools" / "apply_p1_survive.py")])
    if rc == 0:
        rc = subprocess.call([sys.executable, str(root / "tools" / "apply_p1_survive2.py")])
    sys.exit(rc)

EDITS = [
    ("evolveHeld: บล็อกเฉพาะบอส",
     "    if S.target then return true end\n",
     "    if S.target and targetAlive(S.target) and isBoss(S.target) then return true end -- P0 fix: เดิมบล็อกทุกเป้า ทำให้ Evolve ไม่ยิงใน Full Auto\n"),
    ("collectGone: นับก่อน indexRemove",
     "connect(workspace.DescendantRemoving, function(inst)\n    indexRemove(inst)\n",
     "connect(workspace.DescendantRemoving, function(inst)\n"
     "    if S.baseFiredInst[inst] then S.base.collectGone += 1; S.baseFiredInst[inst] = nil end -- P0 fix: นับก่อน indexRemove ไม่งั้น autoCollectTick ไม่เห็นชิ้นที่หาย\n"
     "    indexRemove(inst)\n"),
]

for name, old, new in EDITS:
    n = src.count(old)
    if n != 1:
        print("ERROR: anchor '%s' found %d times (expected 1) - main.lua not modified" % (name, n))
        sys.exit(1)
for name, old, new in EDITS:
    src = src.replace(old, new, 1)
path.write_text(src, encoding="utf-8")
print("P0 review fixes applied: %d edits" % len(EDITS))
