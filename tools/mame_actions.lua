-- Animations played during a run: ACTLOG=<file> gets one line "type,action,frames" per pair seen in the 112 sprite
-- blocks at $102DE4 (type +$02, action +$04, both masked by $7F as the game does), written when MAME stops.
-- ENELOG=<file>: the same for "type,routine,frames" of the enemy objects (pool 2, $1015DA; routine +$52, in the table at
-- $03D2DA / $03D6DA).
local path = os.getenv("ACTLOG")
if not path then return end
local space = manager.machine.devices[":maincpu"].spaces["program"]
local seen, enemies = {}, {}
ACT_FRAME = emu.register_frame_done(function()
  if manager.machine.screens[":screen"]:frame_number() < 300 then return end
  for a = 0x102DE4, 0x102DE4 + 111 * 0x80, 0x80 do
    if space:read_u8(a) ~= 0 then
      local k = (space:read_u8(a + 2) & 0x7F) << 8 | (space:read_u16(a + 4) & 0x7F)
      seen[k] = (seen[k] or 0) + 1
    end
  end
  for a = 0x1015DA, 0x1015DA + 15 * 0x80, 0x80 do
    if space:read_u8(a) ~= 0 then
      local k = space:read_u8(a + 2) << 8 | space:read_u8(a + 0x52)
      enemies[k] = (enemies[k] or 0) + 1
    end
  end
end)
ACT_STOP = emu.add_machine_stop_notifier(function()
  local f = io.open(path, "w")
  for k, n in pairs(seen) do f:write(string.format("%02X,%02X,%d\n", k >> 8, k & 0x7F, n)) end
  f:close()
  if not os.getenv("ENELOG") then return end
  f = io.open(os.getenv("ENELOG"), "w")
  for k, n in pairs(enemies) do f:write(string.format("%02X,%02X,%d\n", k >> 8, k & 0xFF, n)) end
  f:close()
end)
