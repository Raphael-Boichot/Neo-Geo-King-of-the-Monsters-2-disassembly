-- Grapples with a boss again and again and wins them, to see every pose of a thrown boss.
-- Helped: starts from a save state of tools/save_states.sh; the energy of both sides and the timer are put back, and the counter of lost grapples (+$64) is held at 3,
-- so that the player wins when a button is pressed (docs/grapples.md). The moves themselves are the game's own.
-- Env: STATE, BUTTON (A or B: the two throws; default both in turn), FRAMES (default 12000), OUT (log: player action, boss behaviour, boss type:action, picture number, frames),
--      TILELOG as in mame_tiles.lua, SHOTS=n (a picture every 4 frames during the first n throws).
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local scr = manager.machine.screens[":screen"]
if os.getenv("TILELOG") then dofile("tools/mame_tiles.lua") end
local F = {}
for _, p in pairs(manager.machine.ioport.ports) do for n, f in pairs(p.fields) do F[n] = f end end
local TABLES = 0x055358                   -- Sprite_ActionTables
local P1, n, last, shots = 0x1013DA, 0, tonumber(os.getenv("FRAMES") or "12000"), tonumber(os.getenv("SHOTS") or "0")
local count, order, throws, before = {}, {}, 0, 0
local function set(k, v) F["P1 " .. k]:set_value(v and 1 or 0) end
GRAPPLE = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then manager.machine:load(os.getenv("STATE")) end
  if n < 6 then return end
  local boss = mem:read_u32(0x102DDA)
  mem:write_u16(P1 + 0x3C, 48); mem:write_u8(P1 + 0x64, 3); mem:write_u8(P1 + 0x63, 0); mem:write_u8(0x1013D2, 0x60)
  local a = mem:read_u16(P1 + 4)
  if boss >= 0x100000 and boss < 0x10F000 then
    if mem:read_u16(boss + 0x3C) < 0x60 then mem:write_u16(boss + 0x3C, 0x80) end
    local t = mem:read_u8(boss + 2)
    for x = 0x102DE4, 0x102DE4 + 111 * 0x80, 0x80 do                       -- the sprite blocks of the boss
      if mem:read_u8(x) ~= 0 and mem:read_u8(x + 2) == t then
        local act = mem:read_u16(x + 4) & 0x7F
        local pic = mem:read_u16(mem:read_u32(TABLES + 4 * t) + 2 * act)
        local k = string.format("player %02X behaviour %02X boss %02X:%02X picture %03X", a, mem:read_u8(boss + 0x52), t, act, pic)
        if not count[k] then order[#order + 1] = k; count[k] = 0 end
        count[k] = count[k] + 1
      end
    end
    if (a == 0x0E or a == 0x0F) and before ~= a then throws = throws + 1 end
    if throws > 0 and throws <= shots and n % 4 == 0 and (a == 0x0E or a == 0x0F or mem:read_u8(boss + 0x52) >= 0xA0) then scr:snapshot(string.format("throw%02d_%05d.png", throws, n)) end
    before = a
    local dx, dy = mem:read_i16(boss + 0xA) - mem:read_i16(P1 + 0xA), mem:read_i16(boss + 0xE) - mem:read_i16(P1 + 0xE)
    local held = a == 5 or a == 6
    set("Right", not held and dx > 8); set("Left", not held and dx < -8); set("Up", not held and dy > 3); set("Down", not held and dy < -3)
    local button = os.getenv("BUTTON") or (n // 600 % 2 == 0 and "A" or "B")
    for _, x in ipairs({"A", "B"}) do set(x, held and x == button and n % 8 < 4) end
  end
  if n >= last then
    local o = io.open(os.getenv("OUT"), "w")
    for _, k in ipairs(order) do o:write(k, " frames ", count[k], "\n") end
    o:close(); print("throws", throws); manager.machine:exit()
  end
end)
