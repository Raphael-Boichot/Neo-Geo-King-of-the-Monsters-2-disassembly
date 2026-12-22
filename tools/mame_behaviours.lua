-- Behaviours used during a battle: BEHLOG=<file> gets one line "pool side type behaviour" (hex) per combination seen in the
-- object pools 2, 3 and 4 (behaviour = +$52 of the object). Plays with tools/mame_battle.lua and takes its settings.
dofile("tools/mame_battle.lua")
local s = manager.machine.devices[":maincpu"].spaces["program"]
local seen, o = {}, assert(io.open(os.getenv("BEHLOG"), "w"))
BEH = emu.register_frame_done(function()
  for p, base in pairs({[2] = 0x1015DA, [3] = 0x101DDA, [4] = 0x1025DA}) do
    for i = 0, 15 do
      local a = base + i * 0x80
      if s:read_u8(a) ~= 0 then
        local k = string.format("%d %02X %02X %02X", p, s:read_u8(a + 1), s:read_u8(a + 2), s:read_u8(a + 0x52))
        if not seen[k] then seen[k] = true; o:write(k, " ", s:read_u16(0x107CE6), "\n"); o:flush() end
      end
    end
  end
end)
