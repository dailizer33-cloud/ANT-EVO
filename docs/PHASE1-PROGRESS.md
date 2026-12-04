# Phase 1 Progress — Module Extraction (plan/p1-modules)

Base: `plan/p0-baseline` @ `092a168`

## Goal
Extract modules **without changing farm behaviour**. Wrap existing `huntTick` as temporary goal `legacy_hunt`. Introduce Maid. Provide `tools/bundle.lua` → `dist/main.lua`.

## Done
- [x] Branch `plan/p1-modules` created from `plan/p0-baseline`
- [x] `src/core/maid.lua` — idempotent cleanup of connections / tasks / nested maids
- [x] `src/core/config.lua` — `validate` + keyword normalise (mirrors p0 validateConfig)
- [x] `src/sense/classify.lua` — pure keyword / role helpers
- [x] `spec/classify_spec.lua` — offline tests for Classify
- [x] `tools/apply_p1_maid.py` — applies rootMaid into monolithic `main.lua`
- [x] Skeleton dirs: act / director / session / ui / debug / tools / legacy

## Apply Maid to main.lua (required next action on this branch)
```bash
python3 tools/apply_p1_maid.py
```
This replaces the plain `conns` table with `rootMaid`, registers every `connect()` with the Maid, and calls `rootMaid:DoCleaning()` inside `stop()`. Farm behaviour is unchanged.

## Next steps (in order)
1. Run `python3 tools/apply_p1_maid.py` and commit the resulting `main.lua`
2. Extract remotes helpers → `src/sense/remotes.lua` (`resolve`, `fireRemote`)
3. Extract WorldIndex + Census → `src/sense/world_index.lua` + `census.lua` (use Classify)
4. Extract motor / movement → `src/act/motor.lua`
5. Extract combat IO → `src/act/combat.lua`
6. Wrap huntTick → `src/director/goals/legacy_hunt.lua`
7. Implement `tools/bundle.lua` → `dist/main.lua`
8. Parity check vs p0; offline specs pass

## Non-goals for Phase 1
- No change to Bite(nil) policy
- No real Director goals (survive / worm_rain / …)
- No Intent / Gate enforcement (Phase 2)
- No Ledger / ZoneAtlas

## Acceptance
- `dist/main.lua` farms like p0-baseline
- `stop()` disconnects everything and restores graphics/noclip
- `spec/classify` + config validation pass without opening the game
