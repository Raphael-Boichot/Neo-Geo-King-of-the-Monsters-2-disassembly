-- Starts from a save state of tools/save_states.sh and lets the bot play, to see that the game goes on from it.
-- Env: STATE, FRAMES (default 1800), OUT, BG and P2 as in mame_battle.lua. Pictures: STATE_0.png just after the load, STATE_1.png at the end.
-- Prints: state, players, step, background, then hits of the pad: how far player 1 and the current enemy moved.
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local scr = manager.machine.screens[":screen"]
local name, last = os.getenv("STATE"), tonumber(os.getenv("FRAMES") or "1800")
local n, x0, lo, hi, exceptions = 0, nil, 99999, -99999, 0
CHECKER = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then manager.machine:load(name) end
  if n == 6 then
    scr:snapshot(name .. "_0.png")
    print(name, string.format("loaded: players %02X %02X step %02X background %d fight %02X boss fight %02X switches %02X", mem:read_u8(0x1013B6), mem:read_u8(0x1013B7),
      mem:read_u16(0x101014), mem:read_u16(0x107CE6), mem:read_u8(0x10105C), mem:read_u8(0x10B1DF), mem:read_u8(0x100001)))
    dofile("tools/mame_battle.lua")
  end
  if n > 6 then local x = mem:read_i16(0x1013DA + 0xA); lo = math.min(lo, x); hi = math.max(hi, x) end
  if n == last then
    scr:snapshot(name .. "_1.png")
    print(name, string.format("after %d frames: mode %d step %02X, player 1 moved over %d pixels", last, mem:read_u16(0x101006), mem:read_u16(0x101014), hi - lo))
    manager.machine:exit()
  end
end)
