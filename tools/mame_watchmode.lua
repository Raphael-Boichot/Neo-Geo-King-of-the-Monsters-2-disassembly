-- Fast run: logs every change of the listed work-RAM words and takes a snapshot SNAP_AFTER frames later.
-- Environment: WORDS=101006,... (hex, default the screen mode), LAST, SNAP_AFTER (60), BOT / SEED / P2 as in mame_bot.lua.
local here = debug.getinfo(1, "S").source:match("^@(.*[/\\])") or ""
if os.getenv("BOT") then dofile(here .. "mame_bot.lua") end
local inputs = dofile(here .. "mame_inputs.lua")
local last, after = tonumber(os.getenv("LAST") or "6000"), tonumber(os.getenv("SNAP_AFTER") or "60")
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local words, old, due = {}, {}, {}
for w in (os.getenv("WORDS") or "101006"):gmatch("%x+") do words[#words + 1] = tonumber(w, 16) end
MODE_SUB = emu.register_frame_done(function()
  local scr = manager.machine.screens[":screen"]
  local f = scr:frame_number()
  inputs(f)
  for _, a in ipairs(words) do
    local v = mem:read_u16(a)
    if v ~= old[a] then
      print(string.format("CHG %d %06X %s -> %04X", f, a, old[a] and string.format("%04X", old[a]) or "----", v))
      old[a] = v; due[f + after] = string.format("%05d_%06X_%04X", f, a, v)
    end
  end
  if due[f] then scr:snapshot(due[f] .. ".png"); due[f] = nil end
  if f >= last then manager.machine:exit() end
end)
