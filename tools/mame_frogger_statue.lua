-- Films Huge Frogger with the Statue of Liberty, for docs/screens/frogger_statue.gif. The table Boss_PartPictures of the program gives his second sprite the
-- pictures of the statue that go with his own (stands $00: $40, walks $01: $41, ...), but the game never gives him a second sprite.
-- Forced: this script takes a free sprite block for it, once (+$31 of the boss = its number, as for the bosses that have one). From then on, only the program chooses the
-- pictures, the places and the depth. Helped: the other enemies are taken away, energy and timer are put back, the player only walks to one line.
-- Env: STATE (battle1_1p_boss), FROM and LAST (frames after the start), LOG=1 (prints every pair of actions). One picture every 3 frames.
local mem, scr = manager.machine.devices[":maincpu"].spaces["program"], manager.machine.screens[":screen"]
local F = {}
for _, p in pairs(manager.machine.ioport.ports) do for n, f in pairs(p.fields) do F[n] = f end end
local P1, SPRITES = 0x1013DA, 0x1035E4
local from, last = tonumber(os.getenv("FROM") or "895"), tonumber(os.getenv("LAST") or "1150")
local n, body, statue, pair = 0, nil, nil, nil
FROGGER = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then manager.machine:load(os.getenv("STATE")) end
  if n < 5 then return end
  local boss = mem:read_u32(0x102DDA)
  mem:write_u16(P1 + 0x3C, 48); mem:write_u8(0x1013D2, 0x60)
  for i = 0, 15 do
    local a = 0x1015DA + i * 0x80
    if a ~= boss then mem:write_u8(a, 0) end
  end
  if not statue then
    body = SPRITES + mem:read_u8(boss + 0x30) * 0x80
    for i = 0, 31 do
      local a = SPRITES + i * 0x80
      if mem:read_u8(a) == 0 then
        for j = 0, 0x7F do mem:write_u8(a + j, mem:read_u8(body + j)) end
        mem:write_u16(a + 4, 0x45); mem:write_u8(a + 0x4D, 0xFF)      -- $45: the empty picture, until the program sets another
        mem:write_u8(boss + 0x31, i)
        statue = a
        break
      end
    end
  end
  local dy = mem:read_i16(P1 + 0xE) - 128
  F["P1 Up"]:set_value(dy > 3 and 1 or 0); F["P1 Down"]:set_value(dy < -3 and 1 or 0)
  local now = string.format("%02X %02X", mem:read_u16(body + 4), mem:read_u16(statue + 4))
  if os.getenv("LOG") and now ~= pair then print("PAIR", n, now, "part", mem:read_u8(boss + 0x31)); pair = now end
  if n >= from and (n - from) % 3 == 0 then scr:snapshot(string.format("f_%05d.png", (n - from) // 3)) end
  if n >= last then manager.machine:exit() end
end)
