-- Makes MAME save states of a battle: one when the fight starts and one when its boss has arrived (tools/save_states.sh runs it for every battle).
-- Env: BATTLE (1 to 7, or 8 for the versus game), P2=1 (two players), NAME (states NAME_start and NAME_boss, in -state_directory), OUT (log of mame_battle.lua),
--      battle 7 also gives NAME_famardy, with the last boss: with WEAK=120 the bosses that come back before it are weakened,
--      MONSTER (0 Super Geon, the default, 1 Atomic Guy, 2 Cyber Woo: the choice of player 1 is moved to the right that many times),
--      BG (background of the battle, for mame_battle.lua).
-- Helped: the battle is chosen by writing the step of the game on the world map (docs/unibios_guide.md#level-select), then the bot of mame_battle.lua
-- plays with refilled energy up to the boss. Nothing else is written, and no debug switch is set in the states.
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local scr = manager.machine.screens[":screen"]
local F = {}
for _, p in pairs(manager.machine.ioport.ports) do for n, f in pairs(p.fields) do F[n] = f end end
local STEPS = {0x00, 0x03, 0x09, 0x0C, 0x0F, 0x15, 0x18}         -- wStep of the seven battles, as set on the map
local battle, two, name = tonumber(os.getenv("BATTLE")), os.getenv("P2") == "1", os.getenv("NAME")
local versus = battle == 8
local phase, chosen, calm, since, bot = "start", false, 0, 0, false
local moved, turning = 0, false
local function release() for n, x in pairs(F) do if n:match("^P[12] ") or n:match("Start") or n == "Coin 1" then x:set_value(0) end end end
local function tap(n, f, at) F[n]:set_value(f % 120 >= at and f % 120 < at + 5 and 1 or 0) end
local function save(what)
  manager.machine:save(name .. what); scr:snapshot(name .. what .. ".png")
  print(name .. what, "frame " .. scr:frame_number(), string.format("players %02X %02X timer %02X", mem:read_u8(0x1013B6), mem:read_u8(0x1013B7), mem:read_u8(0x1013D2)))
end
SAVER = emu.register_frame_done(function()
  local f = scr:frame_number()
  if f < 900 then return end
  if f > 60000 then print(name .. ": gave up in phase " .. phase); manager.machine:exit() end
  local mode, p1, p2 = mem:read_u16(0x101006), mem:read_u8(0x1013B6), mem:read_u8(0x1013B7)
  local plays = mode == 11 and mem:read_u8(0x10105C) == 0xFF and p1 == 0xFF and (not two or p2 == 0xFF)
  if phase == "start" then
    if f < 1500 then tap("Coin 1", f, 0); return end
    F["Coin 1"]:set_value(0)
    if mode == 11 and mem:read_u16(0x101014) == 0 and not chosen and not versus then mem:write_u16(0x101014, STEPS[battle]); chosen = true end
    if plays then
      release(); calm = calm + 1
      if calm == 20 then save("_start"); phase = "boss"; since = 0 end
      return
    end
    calm = 0
    if p1 == 0 then tap("1 Player Start", f, 0) else F["1 Player Start"]:set_value(0) end
    if two and p2 == 0 and p1 ~= 0 then tap("2 Players Start", f, 40) else F["2 Players Start"]:set_value(0) end
    if versus and mode ~= 11 then tap("P1 Left", f, 60) end        -- the choice "player against player"
    local right = tonumber(os.getenv("MONSTER") or "0")
    if mode ~= 11 and moved < right and mem:read_u16(0x101272) == 6 then     -- choice of the monster: no A before the cursor is there
      F["P1 A"]:set_value(0)
      if f % 120 == 30 then turning = true end                              -- a whole press only
      if turning then tap("P1 Right", f, 60) end
      if turning and f % 120 == 66 then moved = moved + 1 end
      return
    end
    tap("P1 A", f, 80); if two then tap("P2 A", f, 100) end
  elseif phase == "boss" or phase == "famardy" then
    since = since + 1
    if versus then if since > 10 then manager.machine:exit() end; return end
    if since == 5 and phase == "boss" then dofile("tools/mame_battle.lua") end
    local boss = mem:read_u32(0x102DDA)
    if plays and mem:read_u8(0x10B1DF) == 0xFF and boss >= 0x100000 and boss < 0x10F000 then
      calm = phase == "famardy" and mem:read_u8(boss + 2) ~= 9 and 0 or calm + 1
      if calm == 60 and phase == "boss" then release(); save("_boss"); phase, since, calm = battle == 7 and "famardy" or "end", 0, 0 end
      if calm == 60 and phase == "famardy" and mem:read_u8(boss + 2) == 9 then release(); save("_famardy"); phase = "end"; since = 0 end
    else calm = 0 end
  else
    since = since + 1
    if since > 10 then manager.machine:exit() end
  end
end)
