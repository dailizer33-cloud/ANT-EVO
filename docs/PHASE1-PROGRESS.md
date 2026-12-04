# Phase 1 Progress — Module Extraction (plan/p1-modules)

Base: `plan/p0-baseline` @ `092a168`

## Goal
Extract modules **without changing farm behaviour**. Wrap existing `huntTick` as temporary goal `legacy_hunt`. Introduce Maid. Provide `tools/bundle.lua` → `dist/main.lua`.

## Done in this commit
- [x] Branch `plan/p1-modules` created from `plan/p0-baseline`
- [x] `src/core/maid.lua` — idempotent cleanup of connections / tasks / nested maids
- [x] `src/core/config.lua` — `validate` + keyword normalise (mirrors p0 validateConfig)
- [x] `src/sense/classify.lua` — pure keyword / role helpers
- [x] `spec/classify_spec.lua` — offline tests for Classify
- [x] Skeleton dirs: act / director / session / ui / debug / tools / legacy

## Next steps (in order)
1. **Wire Maid into main path**  
   Replace `conns` table + `connect()` with a root Maid. Ensure `stop()` calls `Maid:DoCleaning()` and still restores noclip / graphics / FPS.
2. **Extract remotes helpers** → `src/sense/remotes.lua` (`resolve`, `fireRemote`)
3. **Extract WorldIndex + Census** → `src/sense/world_index.lua` + `census.lua` (use Classify)
4. **Extract motor / movement** → `src/act/motor.lua` (followPathTo, directMoveTo, roam, escape)
5. **Extract combat IO** → `src/act/combat.lua` (Bite / Move / Ability fire sites)
6. **Wrap huntTick** → `src/director/goals/legacy_hunt.lua` that still owns the same control flow
7. **`tools/bundle.lua`**  
   Concatenate modules in dependency order into `dist/main.lua`. Keep a single-file executor entry.
8. **Parity check**  
   Same boss / worm / safe-zone / collect behaviour as p0. `stop()` fully cleans. Specs pass offline.
9. **Copy current main.lua** → `legacy/main.lua` as frozen comparison baseline.

## Non-goals for Phase 1
- No change to Bite(nil) policy
- No real Director goals (survive / worm_rain / …)
- No Intent / Gate enforcement (Phase 2)
- No Ledger / ZoneAtlas

## Acceptance
- `dist/main.lua` farms like p0-baseline
- `stop()` disconnects everything and restores graphics/noclip
- `spec/classify` + config validation pass without opening the game
