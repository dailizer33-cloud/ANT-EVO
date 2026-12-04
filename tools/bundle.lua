--[[ tools/bundle.lua — Phase 1
     Concatenates src modules into dist/main.lua for single-file executors.
     Usage (from repo root, with a Lua host):
       lua tools/bundle.lua
     Or run the equivalent steps manually until the full graph is extracted.
]]
print([[
Phase 1 bundle is a work-in-progress.

Planned order (dependency → consumer):
  1. src/core/maid.lua
  2. src/core/config.lua
  3. src/sense/classify.lua
  4. src/sense/remotes.lua
  5. src/sense/world_index.lua
  6. src/sense/census.lua
  7. src/act/motor.lua
  8. src/act/combat.lua
  9. src/director/goals/legacy_hunt.lua
 10. src/session/* (guard, rejoin, profile)
 11. src/ui/panel.lua
 12. src/debug/trace.lua
 13. entry / boot that wires state S, CFG, Heartbeat → legacy_hunt

Until extraction is complete, the live script remains the monolithic
main.lua on this branch (copied from p0-baseline). Do not delete it.
]])
