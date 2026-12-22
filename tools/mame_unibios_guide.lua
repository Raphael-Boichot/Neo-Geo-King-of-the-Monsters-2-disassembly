-- Plays a list of steps on MAME's AES driver with the Universe BIOS 4.0, with a picture where asked (docs/unibios_guide.md).
-- No RAM is written by this script: memory is only changed through the PATCH MEMORY menu of the Universe BIOS.
-- Run: mame aes -bios unibios40 -cart kotm2 -autoboot_script tools/mame_unibios_guide.lua
-- Env STEPS, words separated by spaces:
--   A  Down  Start+A+B+C  2.D  1.Start+2.Start   press these buttons for 4 frames, release for 26 (player 1 when no number is given)
--   A*20       hold for 20 frames instead of 4        w300       wait 300 frames
--   !name      picture name.png                       ?100001    print the byte at this address
--   #100001=10 the whole PATCH MEMORY entry (one byte), with the pictures PRE_1_menu, _2_patch, _3_value, _4_address, _5_written, _6_closed;
--   &2-1,2-7   the DEBUG DIP SETTINGS menu: sets these switches (1-1 to 1-8 = bits 0 to 7 of $100000, 2-1 to 2-8 = bits of $100001), with the
--              pictures PRE_1_menu, _2_dips, _3_set, _4_closed;  PRE is set by  =PRE  (no pictures without it)
local scr = manager.machine.screens[":screen"]
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local ports = manager.machine.ioport.ports
local function key(name)
  local p, n = name:match("^([12])%.(.+)$")
  p, n = p or "1", n or name
  local port = (n == "Start" or n == "Select") and "START_SELECT" or "JOY"
  return assert(ports[":ctrl" .. p .. ":joy:" .. port].fields["P" .. p .. " " .. n], name)
end
local queue, pre = {}, nil              -- each entry: {keys, frames} or {action = function}
local function press(names, hold)
  local keys = {}
  for n in names:gmatch("[^+]+") do keys[#keys + 1] = key(n) end
  queue[#queue + 1] = {keys, hold or 4}
  queue[#queue + 1] = {{}, 26}
end
local function snap(name) queue[#queue + 1] = {action = function() scr:snapshot(name .. ".png") end} end
local function patch(addr, val, name)
  local function pic(s) if name then snap(name .. s) end end
  press("Start+A+B+C"); pic("_1_menu")
  press("Down"); press("Down"); pic("_2_patch"); press("A")
  for i = 1, 2 do                       -- the value: high digit, then low digit
    for _ = 1, tonumber(val:sub(i, i), 16) do press("A") end
    press("Right")
    if i == 2 then pic("_3_value") end
  end
  for i = 1, 6 do                       -- the address, six digits
    for _ = 1, tonumber(addr:sub(i, i), 16) do press("A") end
    if i < 6 then press("Right") end
  end
  pic("_4_address")
  press("Right"); press("Right"); pic("_5_written")
  press("C"); press("C"); pic("_6_closed")
end
local function dips(list, name)
  local function pic(s) if name then snap(name .. s) end end
  press("Start+A+B+C"); press("Down"); pic("_1_menu"); press("A"); pic("_2_dips")
  local at = 0
  for a, b in list:gmatch("([12])%-([1-8])") do
    local to = (a - 1) * 8 + b - 1
    while at < to do press("Right"); at = at + 1 end
    press("A")
  end
  pic("_3_set"); press("C"); press("C"); pic("_4_closed")
end
for w in os.getenv("STEPS"):gmatch("%S+") do
  local c, rest = w:sub(1, 1), w:sub(2)
  if c == "!" then snap(rest)
  elseif c == "=" then pre = rest ~= "" and rest or nil
  elseif c == "?" then queue[#queue + 1] = {action = function() print(rest, string.format("%02X", mem:read_u8(tonumber(rest, 16)))) end}
  elseif c == "#" then local a, v = rest:match("^(%x+)=(%x%x)$"); patch(a, v, pre)
  elseif c == "&" then dips(rest, pre)
  elseif c == "w" then queue[#queue + 1] = {{}, tonumber(rest)}
  else local n, h = w:match("^(.-)%*(%d+)$"); press(n or w, tonumber(h)) end
end
local held, pos, left = {}, 0, 0
emu.register_frame_done(function()
  left = left - 1
  while left <= 0 do
    for _, k in ipairs(held) do k:set_value(0) end
    held, pos = {}, pos + 1
    local e = queue[pos]
    if not e then manager.machine:exit(); return end
    if e.action then e.action() else
      held, left = e[1], e[2]
      for _, k in ipairs(held) do k:set_value(1) end
    end
  end
end)
