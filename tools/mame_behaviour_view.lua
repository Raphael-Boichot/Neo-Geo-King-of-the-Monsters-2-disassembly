-- Pictures of single behaviours of a boss: starts from a save state taken in its battle, gives the boss each number of BEHS in turn
-- (forced: +$52 = number, +$51 = $FF, +$74 = 0, as the game does when it starts one) and goes back to the state after each.
-- With TYPES (hexadecimal, one per number), an enemy of that type is created in front of the player with the behaviour instead, with the
-- same fields as Enemy_SpawnTyped, in a free object; the boss of the state goes on fighting.
-- Environment: STATE (name of the save state), BEHS (hexadecimal, separated by commas), OUT (log: every change of behaviour with its
-- frame), SHOTS (frames after the start, default 4,16,30,45,60,80,105,140), GAP (frames per number, default 150).
local m = manager.machine
local s, screen = m.devices[":maincpu"].spaces["program"], m.screens[":screen"]
local o = assert(io.open(os.getenv("OUT"), "w"))
local list, types, shots, gap = {}, {}, {}, tonumber(os.getenv("GAP") or "150")
for x in os.getenv("BEHS"):gmatch("%x+") do list[#list + 1] = tonumber(x, 16) end
for x in (os.getenv("TYPES") or ""):gmatch("%x+") do types[#types + 1] = tonumber(x, 16) end
for x in (os.getenv("SHOTS") or "4,16,30,45,60,80,105,140"):gmatch("%d+") do shots[tonumber(x)] = true end
local i, t, last, ready, wait, tries = 1, -1, nil, false, 0, 0
local made
local function create(n, b)
  for i = 0, 15 do
    local a = 0x1015DA + i * 0x80
    if s:read_u8(a) == 0 then
      for j = 0, 0x7F do s:write_u8(a + j, 0) end
      for j = 0x30, 0x37 do s:write_u8(a + j, 0xFF) end
      s:write_u16(a + 0xA, (s:read_u16(0x1013DA + 0xA) + 120) & 0xFFFF)
      s:write_u16(a + 0xE, s:read_u16(0x1013DA + 0xE))
      s:write_u8(a + 1, 4); s:write_u8(a + 2, n); s:write_u16(a + 0x3C, 1); s:write_u16(a + 0x5A, 1)
      s:write_u8(a + 0x51, 0xFF); s:write_u8(a + 0x52, b); s:write_u8(a, 0xFF)
      return a
    end
  end
end
local function boss()
  if made then return s:read_u8(made) ~= 0 and made or nil end
  local e = s:read_u32(0x102DDA)
  if e >= 0x100000 and e < 0x10F000 then return e end
end
VIEW = emu.register_frame_done(function()
  if t == -1 then made = nil; m:load(os.getenv("STATE")); t = -2; wait = 0; return end
  local e = boss()
  s:write_u16(0x1013DA + 0x3C, 48)
  if t == -2 and types[i] then
    wait = wait + 1
    if wait > 5 then
      made = create(types[i], list[i]); last = nil; t = 0
      o:write(string.format("%02X type %02X %s\n", list[i], types[i], made and "created" or "no free object"))
    end
    return
  end
  if t == -2 then                       -- wait for the boss to stand on the ground, chosen a move (after 500 frames, any move will do)
    wait = wait + 1
    local b = e and s:read_u8(e + 0x52) or 0
    if wait > 5 and b >= 0x70 and (b <= 0x79 and s:read_u16(e + 0x1E) == 0 or wait > 500) then
      ready = true
      s:write_u8(e + 0x52, list[i]); s:write_u8(e + 0x51, 0xFF); s:write_u16(e + 0x74, 0); s:write_u8(e + 0x4D, 0)
      last = nil; t = 0
      o:write(string.format("%02X start at %d, boss type %d\n", list[i], wait, s:read_u8(e + 2)))
    elseif wait > 1500 then o:write(string.format("%02X no start\n", list[i])); m:exit() end
    return
  end
  t = t + 1
  local b = e and s:read_u8(e + 0x52)
  if b ~= last then o:write(string.format("  %d: %s\n", t, b and string.format("%02X", b) or "-")); last = b end
  if shots[t] then screen:snapshot(string.format("%02X_%03d.png", list[i], t)) end
  if t >= gap then
    i = i + 1; o:flush()
    if not list[i] then m:exit() end
    t = -1
  end
end)
