-- Shows pictures one after the other in the game's own sprite viewer (hidden tool 7, docs/undocumented.md), over the paused first battle.
-- Forced: bPauseState ($101002) is set to $C7, as Select does on the AES with bit 6 of bToolSelect, and the picture number of the viewer's
-- sprite ($102DE4 +$04, with +$4D = $FF) is written, as button A does; each frame lasts 2 screens (+$10 = 2).
-- Environment: PICS ("65,17F,351-353", hexadecimal; undefined numbers are skipped), VIEW_AT (first frame, default 4000), TILELOG (tile,palette,frames,picture),
-- SHOTS_OF=1 (a screenshot of every frame), X and Y (place on the screen, default 160 and 60), and those of mame_run.lua.
dofile("tools/mame_run.lua")
if os.getenv("TILELOG") then dofile("tools/mame_tiles.lua") end
local m = manager.machine
local s, screen = m.devices[":maincpu"].spaces["program"], m.screens[":screen"]
local TOOL, SPRITE, PLAYER = 0x101002, 0x102DE4, 0x1013DA
local first, shoot = tonumber(os.getenv("VIEW_AT") or "4000"), os.getenv("SHOTS_OF") == "1"
local x, y = tonumber(os.getenv("X") or "160"), tonumber(os.getenv("Y") or "60")
local list, i, t, length = {}, 0, 0, 0
for a, b in os.getenv("PICS"):gmatch("(%x+)%-?(%x*)") do
  for p = tonumber(a, 16), tonumber(b ~= "" and b or a, 16) do list[#list + 1] = p end
end
-- number of frames, or nil when the list is not one (undefined picture number); it ends at flag $1000 or $4000
local function frames(p)
  local a, n = 0x0F5000 + s:read_u16(0x086000 + 2 * p) * 16, 0
  while n < 64 do
    local flags, w, h = s:read_u16(a), s:read_u8(a + 2), s:read_u8(a + 3)
    if w > 15 or h > 15 then return nil end
    local size = s:read_u8(0x0549AC + (w << 4 | h))
    if size >= 106 or s:read_u16(0x054AAC + 2 * size) ~= (w + 1) * (h + 1) * 4 then return nil end
    a = a + 4; n = n + 1
    if flags & 0x5000 ~= 0 then return n end
  end
end
VIEW = emu.register_frame_done(function()
  local f = screen:frame_number()
  if f < first then
    if f > 2600 then s:write_u16(PLAYER + 0x3C, 48) end
    return
  end
  if f == first then s:write_u8(TOOL, 0xC7); return end
  if f < first + 5 then return end
  if TILE_FLUSH then                    -- _G: MAME gives this script its own environment
    _G.TILE_LABEL = list[i] and string.format("%X", list[i]) or nil; TILE_FLUSH()
  end
  if shoot and list[i] and t > 0 then     -- the last picture of a frame stays
    screen:snapshot(string.format("%03X_%02d.png", list[i], s:read_u16(SPRITE + 0xC)))
  end
  t = t + 1
  if i == 0 or t > 2 * length + 8 then
    repeat i = i + 1 until not list[i] or frames(list[i])
    t = 0
    if not list[i] then m:exit(); return end
    length = frames(list[i])
    s:write_u16(SPRITE + 4, list[i]); s:write_u8(SPRITE + 0x4D, 0xFF)
  end
  s:write_u16(SPRITE + 0x10, 2)
  s:write_u16(SPRITE + 0x1C, s:read_u16(0x1080EC) + x)
  s:write_u16(SPRITE + 0x20, s:read_u16(0x1080F0) + y)
end)
