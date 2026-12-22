-- Shows chosen animations on the monster they belong to, in its own battle (forced: the action number of the sprite
-- block is written, +$04, with +$4D = $FF so that the game reloads it). Same variables as mame_battle.lua, plus
-- FORCE="type:action,action;type:action..." (hexadecimal; for type 0 to 2 the sprite of player 1, for others the first
-- sprite block of that type, or for $30 and more any building, whose type is changed), HOLDFOR (frames each, default 150),
-- FORCE_AT (first frame, default: 200 frames after the boss is there).
dofile("tools/mame_battle.lua")
local s = manager.machine.devices[":maincpu"].spaces["program"]
local hold = tonumber(os.getenv("HOLDFOR") or "150")
local list = {}
for t, acts in os.getenv("FORCE"):gmatch("(%x+):([%x,]+)") do
  for a in acts:gmatch("%x+") do list[#list + 1] = {tonumber(t, 16), tonumber(a, 16)} end
end
local first, start, wait = tonumber(os.getenv("FORCE_AT") or "0"), nil, 0
local target
local function find(t)
  for a = 0x102DE4, 0x102DE4 + 111 * 0x80, 0x80 do
    if s:read_u8(a) ~= 0 then
      local x = s:read_u8(a + 2)
      if x == t or (t >= 0x30 and x >= 0x30 and s:read_u16(a + 4) == 0) then
        if t >= 0x30 or s:read_u32(a + 0x7C) & 0xFFFF0000 == 0x100000 then return a end
      end
    end
  end
end
FORCE_SUB = emu.register_frame_done(function()
  local f = manager.machine.screens[":screen"]:frame_number()
  if #list == 0 or f < 2600 then return end
  if not start then
    if first > 0 then if f >= first then start = f end
    else
      local e = s:read_u32(0x102DDA)
      local there = e >= 0x100000 and e < 0x10F000
      if there and list[1][1] >= 3 and list[1][1] < 0x30 then there = s:read_u8(e + 2) == list[1][1] end
      wait = there and wait + 1 or 0
      if wait > 200 then start = f end
    end
    return
  end
  local n = f - start
  local item = list[n // hold + 1]
  if not item then return end
  if n % hold == 0 or not target then target = find(item[1]) end
  if not target then return end
  if n % hold == 0 or s:read_u16(target + 4) & 0x7F ~= item[2] or s:read_u8(target + 2) ~= item[1] then
    if item[1] >= 0x30 then s:write_u8(target + 2, item[1]) end
    s:write_u16(target + 4, item[2]); s:write_u16(target + 0x16, 0); s:write_u8(target + 0x4D, 0xFF)
  end
  if n % hold == 20 or n % hold == 50 or n % hold == 100 then
    manager.machine.screens[":screen"]:snapshot(string.format("force_%02X%02X_%03d.png", item[1], item[2], n % hold))
  end
end)
