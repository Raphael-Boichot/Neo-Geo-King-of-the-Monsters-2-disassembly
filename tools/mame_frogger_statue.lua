-- Puts the never used pictures of the Statue of Liberty (actions $40 to $4A of Huge Frogger's set) over the action of Huge Frogger that has the same number of
-- frames and the same speed, for docs/screens/frogger_statue.gif. Forced: starts from the save state battle1_1p_boss, the boss object is removed and its sprite
-- kept, a copy of the sprite shows the statue at the same place. Nothing is moved by hand: the offsets of both pictures are those of the ROM.
-- Env: STATE; DEPTH (statue in front of the boss, default 1). One picture every 3 frames.
local mem, scr = manager.machine.devices[":maincpu"].spaces["program"], manager.machine.screens[":screen"]
-- action of the boss, action of the statue, frames to show, pixels moved per frame
local plan = {{0x00, 0x40, 72, 0}, {0x01, 0x41, 64, 1}, {0x18, 0x48, 45, 0}, {0x00, 0x40, 36, 0}, {0x2C, 0x49, 24, 0}, {0x00, 0x40, 36, 0}}
local P1, X, Y = 0x1013DA, 1600, 128
local n, body, statue, step, t, x, shot = 0, nil, nil, 1, 0, X + 150, 0
local depth = tonumber(os.getenv("DEPTH") or "1")
local function start(a, action)
  mem:write_u16(a + 4, action); mem:write_u16(a + 0xC, 0); mem:write_u16(a + 0xE, 0); mem:write_u16(a + 0x16, 0); mem:write_u8(a + 0x4D, 0xFF)
end
FROGGER = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then manager.machine:load(os.getenv("STATE")) end
  if n < 5 then return end
  if not body then
    local e = mem:read_u32(0x102DDA)
    for a = 0x102DE4, 0x106564, 0x80 do
      if mem:read_u8(a) ~= 0 and mem:read_u8(a + 2) == 4 and mem:read_u32(a + 0x7C) == e then body = a; break end
    end
    if not body then return end
  end
  for i = 0, 15 do mem:write_u8(0x1015DA + i * 0x80, 0) end
  if not statue then
    for a = body + 0x80, 0x106564, 0x80 do if mem:read_u8(a) == 0 then statue = a; break end end
    for i = 0, 0x7F do mem:write_u8(statue + i, mem:read_u8(body + i)) end
    start(body, plan[1][1]); start(statue, plan[1][2])
  end
  mem:write_u16(P1 + 0x3C, 48); mem:write_u8(0x1013D2, 0x60)
  mem:write_u16(P1 + 0xA, X); mem:write_u16(P1 + 0xE, Y)
  for _, a in ipairs({body, statue}) do
    mem:write_u16(a + 0x1C, x); mem:write_u16(a + 0x20, Y); mem:write_u16(a + 0x24, 0)
    mem:write_u8(a + 0x4A, 0); mem:write_u8(a + 0x4B, 0x80)
  end
  mem:write_i16(statue + 0x46, mem:read_i16(body + 0x46) + depth)
  if n < 90 then return end                        -- the camera comes to the player
  if t == 0 then start(body, plan[step][1]); start(statue, plan[step][2]) end
  t = t + 1; x = x - plan[step][4]
  if t > 2 or step > 1 then
    if shot % 3 == 0 then scr:snapshot(string.format("f_%05d.png", shot)) end
    shot = shot + 1
  end
  if t == plan[step][3] then t = 0; step = step + 1 end
  if not plan[step] then print("steps done", #plan); manager.machine:exit() end
end)
