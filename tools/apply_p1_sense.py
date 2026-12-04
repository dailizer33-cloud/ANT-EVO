#!/usr/bin/env python3
"""Phase 1: restructure remotes / WorldIndex / Census block in main.lua
   Behaviour-preserving. Idempotent if marker present.
"""
from pathlib import Path
import sys

MARKER = "-- Phase 1 sense modules (inline parity with src/sense/*)"
root = Path(__file__).resolve().parents[1]
path = root / "main.lua"
src = path.read_text(encoding="utf-8")

if MARKER in src:
    print("Sense block already restructured")
    sys.exit(0)

start = src.find("local WorldIndex = { enemies = {}, safeZones = {}, collectibles = {}, worms = {} }")
if start < 0:
    print("WorldIndex anchor not found")
    sys.exit(1)

end = src.find("local function faceTowards(hrp, pos)", start)
if end < 0:
    print("faceTowards anchor not found")
    sys.exit(1)

stop_pos = src.find("local function stop()", start)
if stop_pos < 0 or stop_pos > end:
    print("unexpected stop() placement")
    sys.exit(1)

part_a_end = stop_pos
part_c_start = src.find("matchKeyword = function(name, kws)", start)
if part_c_start < 0 or part_c_start > end:
    print("matchKeyword assignment not found")
    sys.exit(1)

new_a = '''local WorldIndex = { enemies = {}, safeZones = {}, collectibles = {}, worms = {} }
''' + MARKER + '''
-- Logic mirrors src/sense/world_index.lua + src/sense/census.lua + src/sense/classify.lua
local function matchKeyword(name, kws)
    local l = string.lower(tostring(name))
    for _, k in ipairs(kws or {}) do
        if string.find(l, string.lower(tostring(k)), 1, true) then return true end
    end
    return false
end

-- CENSUS (v6.4): ชื่อจริงที่เจอใน Workspace — ปุ่ม SAVE NAME LOG ที่แท็บ SYSTEM
local Census = { monsters = {}, items = {}, worms = {}, events = {}, shouts = {}, nMonsters = 0, nItems = 0, nWorms = 0 }
local censusSeen = setmetatable({}, { __mode = "k" })

local function isWormInstance(inst, name)
    local par = inst.Parent
    if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then return false end
    if par and par:IsA("Model") and par:FindFirstChildOfClass("Humanoid") then return false end
    if matchKeyword(name, CFG.WormKeywords) then return true end
    if par and par ~= workspace and matchKeyword(string.lower(par.Name), CFG.WormKeywords) then return true end
    return false
end

local function indexRemove(inst)
    WorldIndex.enemies[inst] = nil
    WorldIndex.safeZones[inst] = nil
    WorldIndex.collectibles[inst] = nil
    WorldIndex.worms[inst] = nil
end

local function indexCandidate(inst)
    if not inst or not inst.Parent then return end
    local char = player.Character
    if char and inst:IsDescendantOf(char) then return end
    if inst:IsA("Model") then
        if Players:GetPlayerFromCharacter(inst) then return end
        local name = string.lower(inst.Name)
        local hum = inst:FindFirstChildOfClass("Humanoid")
        if matchKeyword(name, CFG.SafeKeywords) then WorldIndex.safeZones[inst] = true end
        -- Bosses indexed independently of hunt keywords (MODE: BOSS).
        local isHuntTarget = matchKeyword(name, CFG.HuntKeywords)
        local isBossTarget = matchKeyword(name, CFG.BossKeywords)
        if hum and (isHuntTarget or isBossTarget) then WorldIndex.enemies[inst] = true end
        if matchKeyword(name, CFG.BuffKeywords) then WorldIndex.collectibles[inst] = true end
        if isWormInstance(inst, name) then WorldIndex.worms[inst] = true end
        if hum and not censusSeen[inst] and Census.nMonsters < 400 then
            censusSeen[inst] = true
            local key = string.sub(inst.Name, 1, 60)
            local rec = Census.monsters[key]
            if not rec then rec = { n = 0, matched = false, boss = false }; Census.monsters[key] = rec; Census.nMonsters += 1 end
            rec.n += 1
            if isHuntTarget or isBossTarget then rec.matched = true end
            if isBossTarget then rec.boss = true end
        end
    elseif inst:IsA("BasePart") then
        local name = string.lower(inst.Name)
        if matchKeyword(name, CFG.SafeKeywords) then WorldIndex.safeZones[inst] = true end
        if matchKeyword(name, CFG.BuffKeywords) then WorldIndex.collectibles[inst] = true end
        if isWormInstance(inst, name) then WorldIndex.worms[inst] = true end
    end
end

'''

part_b = src[part_a_end:part_c_start]

new_c = '''local bossCache = setmetatable({}, { __mode = "k" })
local function isBoss(inst)
    local v = bossCache[inst]
    if v == nil then v = matchKeyword(inst.Name, CFG.BossKeywords); bossCache[inst] = v end
    return v
end

-- Initial staggered scan + live index (mirrors WorldIndex:bindWorkspace)
connect(workspace.DescendantAdded, function(inst)
    indexCandidate(inst)
    if inst.Parent and inst.Parent:IsA("Model") then indexCandidate(inst.Parent) end
end)
connect(workspace.DescendantRemoving, function(inst)
    indexRemove(inst)
    if inst.Parent and inst.Parent:IsA("Model") then indexCandidate(inst.Parent) end
end)
task.spawn(function()
    local n = 0
    for _, inst in ipairs(workspace:GetDescendants()) do
        if not S.running then return end
        indexCandidate(inst)
        n += 1
        if n % 400 == 0 then task.wait() end
    end
end)

'''

if "-- mirrors src/sense/remotes.lua" not in part_b:
    part_b = part_b.replace(
        "local function resolve(segments)",
        "-- mirrors src/sense/remotes.lua\nlocal function resolve(segments)",
        1,
    )

new_src = src[:start] + new_a + part_b + new_c + src[end:]
path.write_text(new_src, encoding="utf-8")
print("Sense block restructured in", path)
print("bytes", len(new_src))
