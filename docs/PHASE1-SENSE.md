# Phase 1 — Sense extraction (remotes / WorldIndex / Census)

## Modules (source of truth)

| File | Responsibility |
|------|----------------|
| `src/sense/remotes.lua` | `resolve`, `fire`, `ant`, `getPosition` — cache on caller-supplied table |
| `src/sense/census.lua` | Name log: monsters / items / worms / events / shouts + exportTable |
| `src/sense/world_index.lua` | Incremental index: enemies, safeZones, collectibles, worms; `candidate` / `remove` / `isBoss` / `bindWorkspace` |
| `src/sense/classify.lua` | Pure keyword match + roles (already on branch) |

## Dependencies

```
classify (pure)
    ↑
world_index  →  uses matchKeyword + optional Census:recordMonster
    ↑
census (data only)
remotes (independent; needs S.remotes cache table)
```

## Runtime (executor single-file)

Until `tools/bundle.lua` is complete, `main.lua` keeps **local** `WorldIndex`, `Census`, `resolve`, `fireRemote`, `matchKeyword`, `isBoss` with identical behaviour.

`tools/apply_p1_sense.py` restructures the inline block to:
1. Define `matchKeyword` **before** `indexCandidate` (removes forward-decl race)
2. Align comments with module paths
3. Keep all call sites (`WorldIndex.*`, `Census.*`, `resolve`, `fireRemote`) unchanged

## Call sites that must keep working

- `resolve({ "ReplicatedStorage", "AntRemotes", "Bite"|"Move"|"Collect"|"CollectWorm"|"Evolve"|"Rebirth"|"Ability"|"Fly"|"AimLock"|"Respawn" })`
- `fireRemote(remote, args)`
- `WorldIndex.enemies|safeZones|collectibles|worms`
- `indexRemove` / `indexCandidate` during scan + collect ticks
- `Census.monsters|items|worms|events|shouts` + export name log
- `isBoss(inst)` in pickTarget / huntTick / UI

## Acceptance

- Static F2/F3/F7/P0 checks still pass
- Maid still registered on workspace Descendant connections
- No change to Bite(nil) / farm prioritisation
