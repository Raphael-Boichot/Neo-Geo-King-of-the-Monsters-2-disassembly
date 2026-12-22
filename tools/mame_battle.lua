-- Fights battles to the end: a bot that walks to the current enemy ($102DDA) and attacks, for the coverage of animations.
-- Environment: BG (background where the fights start; what comes before is ended at once by the game's own end-of-battle
-- flags; default 0, the first battle), SEED,
-- POWER (0 to 2, written once at the start of the fight; default: left alone), HOLD=1 (mostly special moves: POWER is
-- kept and the player is invincible, debug switch bit 1), DIE=1 (energy is not refilled), P2=1,
-- WEAK=n (after n frames of a boss fight, its energy is set to 1, again every n frames, so that the bot can finish it: forced),
-- TIMEOUT=1 (the battle timer is not put back: it can reach 0, with the player kept alive; the bot
-- stops once the last boss is in parts),
-- OUT (log of mode, background and enemy energy), ACTLOG and TILELOG as in mame_actions.lua and mame_tiles.lua.
-- RAM changes: energy refill, timer put back to 60 under 10 (not with DIE or TIMEOUT), WEAK, POWER and the skips before BG only. The battles that are fought are never cut short.
dofile("tools/mame_run.lua")
if os.getenv("TILELOG") then dofile("tools/mame_tiles.lua") end
local s = manager.machine.devices[":maincpu"].spaces["program"]
local F = {}
for _, p in pairs(manager.machine.ioport.ports) do for n, f in pairs(p.fields) do F[n] = f end end
local target, seed = tonumber(os.getenv("BG") or "0"), tonumber(os.getenv("SEED") or "1")
local power, die, two = tonumber(os.getenv("POWER") or "-1"), os.getenv("DIE") == "1", os.getenv("P2") == "1"
local o = io.open(os.getenv("OUT"), "w")
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed // 65536) % n end
local P1, P2, last, since, fought = 0x1013DA, 0x1014DA, "", 0, false
local arrived, weak, boss_since = false, tonumber(os.getenv("WEAK") or "0"), 0
local hold = os.getenv("HOLD") == "1"
local plan = {{}, {}}
local function set(p, name, v) F["P" .. p .. " " .. name]:set_value(v and 1 or 0) end
local function drive(p, obj, f)
  local q = plan[p]
  if not q.stop or f >= q.stop then
    local r = rnd(10)
    q = {start = f, kind = hold and (r < 7 and "hold" or "hit") or r < 5 and "hit" or r < 7 and "hold" or r < 8 and "both" or "wander",
         button = ({"A", "B", "C"})[rnd(3) + 1], button2 = ({"A", "B", "C"})[rnd(3) + 1], dir = rnd(5)}
    q.stop = f + (q.kind == "hold" and 230 or 40)
    plan[p] = q
  end
  local dx, dy
  if s:read_u16(0x102DDA) < 0x8000 then
    local e = s:read_u32(0x102DDA)
    if e >= 0x100000 and e < 0x10F000 then
      dx = s:read_i16(e + 0xA) - s:read_i16(obj + 0xA); dy = s:read_i16(e + 0xE) - s:read_i16(obj + 0xE)
    end
  end
  local right, left, up, down
  if s:read_u8(0x10126A) ~= 0 then -- versus game: the target is the other player
    local e = p == 1 and P2 or P1
    dx = s:read_i16(e + 0xA) - s:read_i16(obj + 0xA); dy = s:read_i16(e + 0xE) - s:read_i16(obj + 0xE)
  end
  if q.kind == "wander" or not dx then
    right, left, up, down = q.dir == 0 or (not dx and q.dir ~= 1), q.dir == 1, q.dir == 2, q.dir == 3
  else
    right, left, up, down = dx > 24, dx < -24, dy > 6, dy < -6
  end
  set(p, "Right", right); set(p, "Left", left); set(p, "Up", up); set(p, "Down", down)
  local t = f - q.start
  local on = q.kind == "hold" and t < 150 or q.kind ~= "hold" and t % 14 < 5
  for _, b in ipairs({"A", "B", "C"}) do set(p, b, on and (b == q.button or (q.kind == "both" and b == q.button2))) end
end
FIGHT = emu.register_frame_done(function()
  local f = manager.machine.screens[":screen"]:frame_number()
  if f < 2600 then return end
  if die or two then
    local c = f % 600
    F["Coin 1"]:set_value(c < 5 and 1 or 0)
    F["1 Player Start"]:set_value(c >= 100 and c < 105 and 1 or 0)
    if two then F["2 Players Start"]:set_value(c >= 140 and c < 145 and 1 or 0) end
  end
  local mode, bg = s:read_u16(0x101006), s:read_u16(0x107CE6)
  local k = string.format("mode%d step%d bg%d", mode, s:read_u16(0x101014), bg)
  if k ~= last then
    o:write(f, " ", k, "\n"); o:flush(); last = k; since = 0
  end
  since = since + 1
  if f % 900 == 0 then
    local a = s:read_u32(0x102DDA)
    o:write(string.format("%d energy %d enemy %s\n", f, s:read_i16(P1 + 0x3C),
      a < 0x80000000 and a >= 0x100000 and a < 0x10F000 and string.format("type %d energy %d", s:read_u8(a + 2), s:read_i16(a + 0x3C)) or "-"))
    o:flush()
    manager.machine.screens[":screen"]:snapshot(string.format("fight_%05d.png", f))
  end
  if bg == target and since > 60 then arrived = true end
  if not arrived and since >= 300 and since % 60 == 0 and mode == 11 then
    s:write_u8(0x10126B, 0xFF); s:write_u8(0x10B1DF, 0xFF); return
  end
  if not die and os.getenv("TIMEOUT") ~= "1" and s:read_u8(0x1013D2) < 0x10 then s:write_u8(0x1013D2, 0x60) end
  if not die then s:write_u16(P1 + 0x3C, 48); if two then s:write_u16(P2 + 0x3C, 48) end end
  if arrived and since > 300 and not fought then
    fought = true
    if power >= 0 then s:write_u16(P1 + 8, power) end
  end
  if arrived and (mode ~= 11 or s:read_u16(0x101014) >= 27) and not die then -- ending and game over screens: no button, so that nothing is skipped
    for n, x in pairs(F) do if n:match("^P[12] ") then x:set_value(0) end end
    return
  end
  local e = s:read_u32(0x102DDA)
  if weak > 0 and arrived and e >= 0x100000 and e < 0x10F000 then
    boss_since = boss_since + 1
    if boss_since % weak == 0 and s:read_i16(e + 0x3C) > 1 then
      s:write_u16(e + 0x3C, 1); o:write(f, " boss weakened\n"); o:flush()
    end
  else boss_since = 0 end
  if os.getenv("TIMEOUT") == "1" and arrived and e >= 0x100000 and e < 0x10F000 and s:read_u8(e + 2) == 9 and s:read_u8(e + 0x59) ~= 0 then
    for n, x in pairs(F) do if n:match("^P[12] ") then x:set_value(0) end end
    return
  end
  if hold then s:write_u8(0x100001, 2); if arrived and power >= 0 then s:write_u16(P1 + 8, power) end end
  drive(1, P1, f)
  if two then drive(2, P2, f) end
end)
