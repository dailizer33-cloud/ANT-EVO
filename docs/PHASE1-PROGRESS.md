# Phase 1 Progress — Module Extraction (plan/p1-modules)

Base: `plan/p0-baseline` + Maid integration

## Done
- [x] Branch `plan/p1-modules`
- [x] `src/core/maid.lua` + wired into `main.lua` via workflow
- [x] `src/core/config.lua`
- [x] `src/sense/classify.lua` + `spec/classify_spec.lua`
- [x] **`src/sense/remotes.lua`** — resolve / fire / getPosition
- [x] **`src/sense/census.lua`** — name log data + record/export helpers
- [x] **`src/sense/world_index.lua`** — incremental index + bindWorkspace
- [x] `tools/apply_p1_sense.py` — restructure inline block (matchKeyword before indexCandidate)
- [x] `docs/PHASE1-SENSE.md`

## Apply on branch
```bash
python3 tools/apply_p1_sense.py
# or workflow: apply-p1-sense
```

## Next
1. Extract motor (`src/act/motor.lua`) — path / roam / escape / stuck recovery movement
2. Extract combat IO (`src/act/combat.lua`) — Bite / Move / Ability fire sites
3. Wrap `huntTick` as `legacy_hunt`
4. Real `tools/bundle.lua` → `dist/main.lua`

## Acceptance (Phase 1 overall)
- Behaviour parity with p0 + Maid
- `stop()` cleans Maid + graphics/noclip
- Offline specs pass
