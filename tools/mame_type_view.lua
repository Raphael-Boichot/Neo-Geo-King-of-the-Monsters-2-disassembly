-- Every animation of a sprite type in the game's own hidden viewer by type and action (tool 7 of docs/undocumented.md), one still each.
-- Forced: starts from a save state taken in a battle (for its palettes), writes bPauseState = $C8 as Select does on the AES with bit 7 of
-- bToolSelect, then writes type and action into the sprite of the viewer. To leave the monster alone on the screen, the other sprite blocks
-- are emptied, the background columns get the height 0 and the text layer is cleared once; the numbers at the bottom are the viewer's.
-- Environment: STATE (save state), LIST ("type:palette:action.frame,action.frame;type:..." in hexadecimal; palette is added to the colours, as object
-- +$03 does), X, Y (place of the origin from the left and the bottom, default 160 and 56), TILELOG as in mame_tiles.lua.
-- With PICS ("5FC.7,351.1", picture.frame) instead of LIST, the viewer by picture number is used (tool 6, bPauseState = $C7) and the files are P_NNN.png.
-- Pictures: TT_AA.png, at the frame asked for. Never leave the viewer after it: the battle has lost its sprites.
local m = manager.machine
local s, screen = m.devices[":maincpu"].spaces["program"], m.screens[":screen"]
if os.getenv("TILELOG") then dofile("tools/mame_tiles.lua") end
local TOOL, SPRITE = 0x101002, 0x102DE4
local x, y = tonumber(os.getenv("X") or "160"), tonumber(os.getenv("Y") or "56")
local jobs, i, t, n, held = {}, 0, 0, 0, nil
local pics = os.getenv("PICS")
for p, f in (pics or ""):gmatch("(%x+)%.(%x+)") do jobs[#jobs + 1] = {0, 0, tonumber(p, 16), tonumber(f, 16)} end
for typ, pal, acts in (os.getenv("LIST") or ""):gmatch("(%x+):(%x+):([^;]+)") do
  for a, f in acts:gmatch("(%x+)%.(%x+)") do
    jobs[#jobs + 1] = {tonumber(typ, 16), tonumber(pal, 16), tonumber(a, 16), tonumber(f, 16)}
  end
end
local function clean()
  for k = 0, 63 do s:write_u8(0x10B0FC + k, 0) end      -- aBgHeights
  for k = 0, 31 do s:write_u8(0x10B13C + k, 0) end      -- aBg2Heights
  s:write_u8(0x107CE2, s:read_u8(0x107CE2) | 0xF0)      -- bBgRedraw
  s:write_u16(0x401FFE, 0x5686)                         -- backdrop colour
  s:write_u16(0x400022, 0x7FFF); s:write_u16(0x400024, 0)   -- the viewer's numbers in white on black
end
VIEW = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then m:load(os.getenv("STATE")); return end
  if n == 10 then s:write_u8(TOOL, pics and 0xC7 or 0xC8); return end
  if n < 14 then return end
  if n == 14 then
    for k = 1, 111 do s:write_u8(SPRITE + k * 0x80, 0) end
    for a = 0x7000, 0x74FF do s:write_u16(0x3C0000, a); s:write_u16(0x3C0002, 0x00FF) end
  end
  clean()
  if n < 20 then return end
  local j = jobs[i]
  if TILE_FLUSH then _G.TILE_LABEL = j and string.format("%X:%X", j[1], j[3]) or nil; TILE_FLUSH() end
  t = t + 1
  if j then
    if not held and (s:read_u16(SPRITE + 0xC) == j[4] or t > 400) then held = t end
    if held and t == held + 4 then
      screen:snapshot(pics and string.format("P_%03X.png", j[3]) or string.format("%02X_%02X.png", j[1], j[3]))
      if s:read_u16(SPRITE + 0xC) ~= j[4] then print("frame not reached", j[1], j[3], s:read_u16(SPRITE + 0xC)) end
    end
  end
  if not j or held and t > held + 4 then
    i, t, held = i + 1, 0, nil
    j = jobs[i]
    if not j then m:exit(); return end
    s:write_u8(SPRITE + 2, j[1]); s:write_u16(SPRITE + 4, j[3]); s:write_u16(SPRITE + 0x44, j[2])
    s:write_u16(SPRITE + 0xC, 0); s:write_u16(SPRITE + 0xE, 0); s:write_u8(SPRITE + 0x4D, 0xFF)
  end
  s:write_u16(SPRITE + 0x10, held and 0x7FFF or 3)
  s:write_u16(SPRITE + 0x1C, s:read_u16(0x1080EC) + x)
  s:write_u16(SPRITE + 0x20, s:read_u16(0x1080F0) + y)
end)
