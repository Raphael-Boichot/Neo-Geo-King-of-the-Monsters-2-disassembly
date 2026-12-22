-- Forces a routine and shows that it ran, starting from a save state (the same method as in the Sengoku 2 repository).
-- Needs -debug -debugger none and -state_directory. Every run made with it is "forced".
-- Environment:
--   STATE    name of the save state to start from
--   CREATE   objects to make, "type:behaviour:x:y[:field=value...]" separated by commas, all in hexadecimal; x is measured from the left
--            of the screen, y is the world position; fields are 16-bit words, set before the set-up routine runs
--   NEXT     "frame:behaviour[:field=value...]": the objects made go on with that behaviour at that frame; for a behaviour that expects
--            the sprite its owner already has, CREATE starts another one that takes a sprite (06, the walker)
--   FORCE    debugger commands separated by "||" (breakpoints that change a register or a byte)
--   POKE     "address=value" bytes written every frame, separated by commas, in hexadecimal
--   WATCH    addresses to watch, separated by commas: the first hit is logged with its frame, and a snapshot is taken
--   SNAPS    frames to save as pictures; LAST: last frame (default 1500); OUT: log; TILELOG: see mame_tiles.lua
local m = manager.machine
local cpu, screen, dbg = m.devices[":maincpu"], m.screens[":screen"], m.debugger
local s = cpu.spaces["program"]
dofile((debug.getinfo(1, "S").source:match("^@(.*[/\\])") or "") .. "mame_tiles.lua")
local out = assert(io.open(os.getenv("OUT"), "w"))
local last = tonumber(os.getenv("LAST") or "1500")
local snaps, pokes, watch, hits = {}, {}, {}, {}
for x in (os.getenv("SNAPS") or ""):gmatch("%d+") do snaps[tonumber(x)] = true end
for a, v in (os.getenv("POKE") or ""):gmatch("(%x+)=(%x+)") do pokes[tonumber(a, 16)] = tonumber(v, 16) end
local n, made = 0, {}

local function create(spec)
  local t, b, x, y, rest = spec:match("^(%x+):(%x+):(%x+):(%x+)(.*)$")
  for i = 0, 15 do
    local a = 0x1015DA + i * 0x80
    if s:read_u8(a) == 0 then
      for j = 0, 0x7F do s:write_u8(a + j, 0) end
      for j = 0x30, 0x37 do s:write_u8(a + j, 0xFF) end
      s:write_u16(a + 0xA, (s:read_u16(0x1080EC) + tonumber(x, 16)) & 0xFFFF)
      s:write_u16(a + 0xE, tonumber(y, 16))
      s:write_u8(a + 1, 4); s:write_u8(a + 2, tonumber(t, 16)); s:write_u16(a + 0x3C, 1); s:write_u16(a + 0x5A, 1)
      for f, v in rest:gmatch(":(%x+)=(%x+)") do s:write_u16(a + tonumber(f, 16), tonumber(v, 16)) end
      s:write_u8(a + 0x51, 0xFF); s:write_u8(a + 0x52, tonumber(b, 16)); s:write_u8(a, 0xFF)
      made[#made + 1] = a
      out:write(string.format("%d created %s at %06X\n", n, spec, a))
      return
    end
  end
  out:write(string.format("%d no free object for %s\n", n, spec))
end

local function commands()
  for c in ((os.getenv("FORCE") or "") .. "||"):gmatch("(.-)||") do if c ~= "" then dbg:command(c) end end
  for a in (os.getenv("WATCH") or ""):gmatch("%x+") do watch[tonumber(a, 16)] = cpu.debug:bpset(tonumber(a, 16), "1", "") end
end
local pc = cpu.state["CURPC"]
FORCE_PERIODIC = emu.register_periodic(function()
  if dbg.execution_state == "stop" then
    local a = pc.value & 0xFFFFFF
    if watch[a] and not hits[a] then
      hits[a] = n; cpu.debug:bpclear(watch[a])
      out:write(string.format("%d ran %06X\n", n, a)); out:flush()
      snaps[n + 1] = true
    end
    dbg.execution_state = "run"
  end
end)
FORCE_FRAME = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then m:load(os.getenv("STATE")); return end
  if n < 8 then return end
  if n == 8 then
    commands()
    for c in (os.getenv("CREATE") or ""):gmatch("[^,]+") do create(c) end
  end
  local at, b, rest = (os.getenv("NEXT") or ""):match("^(%d+):(%x+)(.*)$")
  for _, a in ipairs(made) do
    if tonumber(at) == n and s:read_u8(a) ~= 0 then
      for f, v in rest:gmatch(":(%x+)=(%x+)") do s:write_u16(a + tonumber(f, 16), tonumber(v, 16)) end
      s:write_u8(a + 0x52, tonumber(b, 16)); s:write_u8(a + 0x51, 0xFF); s:write_u16(a + 0x74, 0)
    end
    if n % 60 == 0 and s:read_u8(a) ~= 0 then
      out:write(string.format("%d   %06X behaviour %02X x %d (screen %d) y %d height %d\n", n, a, s:read_u8(a + 0x52), s:read_u16(a + 0xA),
        s:read_i16(a + 0xA) - s:read_i16(0x1080EC), s:read_u16(a + 0xE), s:read_i16(a + 0x12)))
    end
  end
  s:write_u16(0x1013DA + 0x3C, 48)          -- energy of player 1
  for a, v in pairs(pokes) do s:write_u8(a, v) end
  if snaps[n] then screen:snapshot(string.format("f_%05d.png", n)) end
  if n >= last then
    for a in pairs(watch) do if not hits[a] then out:write(string.format("never ran %06X\n", a)) end end
    out:close(); m:exit()
  end
end)
dbg.execution_state = "run"
