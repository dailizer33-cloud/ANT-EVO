#!/usr/bin/env python3
"""Apply Phase 1 Maid integration to main.lua (idempotent if already applied)."""
from pathlib import Path
import sys
root = Path(__file__).resolve().parents[1]
path = root / "main.lua"
src = path.read_text(encoding="utf-8")
if "rootMaid:DoCleaning()" in src:
    print("Maid already integrated")
    # P0 review fixes (+ SURVIVE P0.5 ผ่าน apply_p1_fixes.py): ต่อด้วย tools/apply_p1_fixes.py (รันซ้ำได้) ผ่าน trigger เดิมของ workflow apply-p1-maid
    import subprocess
    sys.exit(subprocess.call([sys.executable, str(root / "tools" / "apply_p1_fixes.py")]))
if "local function connect(sig, cb) local c = sig:Connect(cb); table.insert(conns, c); return c end" not in src:
    print("Unexpected main.lua shape; abort")
    sys.exit(1)

maid_block = r'''
-- ============================================================
-- Maid (Phase 1) — replaces plain conns table; stop() remains idempotent
-- ============================================================
local Maid = {}
Maid.__index = Maid
function Maid.new()
    return setmetatable({ _tasks = {}, _cleaning = false }, Maid)
end
function Maid:Give(task)
    if task == nil then return task end
    if self._cleaning then
        local t = typeof(task)
        if t == "RBXScriptConnection" then pcall(function() task:Disconnect() end)
        elseif type(task) == "function" then pcall(task)
        elseif t == "table" and type(task.DoCleaning) == "function" then pcall(function() task:DoCleaning() end)
        end
        return task
    end
    table.insert(self._tasks, task)
    return task
end
function Maid:GiveConnect(signal, callback)
    local conn = signal:Connect(callback)
    self:Give(conn)
    return conn
end
function Maid:DoCleaning()
    if self._cleaning then return end
    self._cleaning = true
    local tasks = self._tasks
    self._tasks = {}
    for i = #tasks, 1, -1 do
        local task = tasks[i]
        local t = typeof(task)
        if t == "RBXScriptConnection" then pcall(function() task:Disconnect() end)
        elseif type(task) == "function" then pcall(task)
        elseif t == "table" and type(task.DoCleaning) == "function" then pcall(function() task:DoCleaning() end)
        end
        tasks[i] = nil
    end
    self._cleaning = false
end
Maid.Destroy = Maid.DoCleaning

local rootMaid = Maid.new()
local conns = {} -- kept for compatibility during transition; prefer rootMaid

local function connect(sig, cb)
    local c = sig:Connect(cb)
    table.insert(conns, c)
    rootMaid:Give(c)
    return c
end
'''

old_connect = "local conns = {}\nlocal function connect(sig, cb) local c = sig:Connect(cb); table.insert(conns, c); return c end"
if old_connect not in src:
    print("connect anchor not found")
    sys.exit(1)
src = src.replace(old_connect, maid_block, 1)

old_stop = """    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)"""
new_stop = """    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    rootMaid:DoCleaning()"""
if old_stop not in src:
    print("stop anchor not found")
    sys.exit(1)
src = src.replace(old_stop, new_stop, 1)
path.write_text(src, encoding="utf-8")
print("Maid integrated into", path)
