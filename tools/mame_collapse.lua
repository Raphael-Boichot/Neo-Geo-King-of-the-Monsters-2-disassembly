-- Films a building that the monster of player 1 knocks down, for docs/screens/towers_statue.gif (tools/collapse_gif.sh makes both sides and the GIF).
-- Helped: starts from a save state of tools/save_states.sh, enemies and bosses are taken away, energy and timer are put back.
-- Env: WHAT=towers (state battle1_1p_boss: the two grey towers as the game places them), or
--      WHAT=make_statue (first run: the first element of the first city becomes the statue in the emulated ROM, then tools/mame_save_states.lua saves the start of the battle), or
--      WHAT=statue (from that state; the statue has an empty hit box, so it is given one: forced).
--      STATE (name of the save state). One picture every 3 frames.
local what = os.getenv("WHAT")
if what == "make_statue" then
  local rom = manager.machine.memory.regions[":cslot1:maincpu"]
  assert(rom:read_u16(0x4BA90) == 9, "not the retail program")
  rom:write_u16(0x4BA90, 8)
  dofile("tools/mame_save_states.lua")
  return
end
local mem, scr = manager.machine.devices[":maincpu"].spaces["program"], manager.machine.screens[":screen"]
local F = {}
for _, p in pairs(manager.machine.ioport.ports) do for n, f in pairs(p.fields) do F[n] = f end end
local P1, SCENERY, SPRITES = 0x1013DA, 0x101DDA, 0x102DE4
-- steps: go to x, y; "kill": press A there until that type is hit; "hold": wait; the pictures start at step "film"
local plans = {
  towers = {film = 3, {1660, 60}, {1660, 118}, {hold = 30}, {1672, 143, kill = 0x3A}, {1704, 152, kill = 0x3B}, {hold = 200}},
  statue = {film = 4, {112, 60}, {112, 104}, {hold = 130}, {hold = 70}, {132, 104, kill = 0x38}, {hold = 190}},
}
local plan = plans[what]
local n, shot, step, since = 0, -1, 1, 0
local function set(k, v) F["P1 " .. k]:set_value(v and 1 or 0) end
local function stands(t)                                             -- its steps start with $08 once it is hit
  for i = 0, 15 do
    local a = SCENERY + i * 0x80
    if mem:read_u8(a) ~= 0 and mem:read_u8(a + 2) == t and mem:read_u8(a + 0x28) ~= 8 then return true end
  end
end
local function hit_box()
  for i = 0, 110 do
    local a = SPRITES + i * 0x80
    if mem:read_u8(a) ~= 0 and mem:read_u8(a + 1) == 0x10 and mem:read_u8(a + 2) == 0x38 and mem:read_u16(a + 0x5C) == 0 then
      for j, v in ipairs({-20, 20, -8, 16, 0, 90}) do mem:write_u16(a + 0x58 + 2 * j, v & 0xFFFF) end
      mem:write_u8(a + 0x4B, mem:read_u8(a + 0x4B) & 0x7F)
      return true
    end
  end
end
local boxed = what ~= "statue"
COLLAPSE = emu.register_frame_done(function()
  n = n + 1
  if n == 2 then manager.machine:load(os.getenv("STATE")) end
  if n < 5 then return end
  for i = 0, 15 do mem:write_u8(0x1015DA + i * 0x80, 0) end          -- enemies, bosses and shots
  if n < 40 then
    for i = 0, 31 do                                                 -- and the sprites they leave
      local a = 0x1035E4 + i * 0x80
      if mem:read_u8(a) ~= 0 and mem:read_u8(a + 1) >= 4 then
        mem:write_u16(a + 0x16, 0); mem:write_u8(a + 0x48, 0); mem:write_u8(a, 0)
      end
    end
  end
  mem:write_u16(P1 + 0x3C, 48); mem:write_u8(0x1013D2, 0x60)
  local s = plan[step]
  if not boxed and s.kill then boxed = hit_box() end
  for _, k in ipairs({"Right", "Left", "Up", "Down", "A"}) do set(k, false) end
  if s.hold then
    if n - since >= s.hold then step = step + 1; since = n end
  else
    local x, y = mem:read_i16(P1 + 0xA), mem:read_i16(P1 + 0xE)
    local near = math.abs(x - s[1]) <= 3 and math.abs(y - s[2]) <= 3
    if not near then set("Right", x < s[1] - 3); set("Left", x > s[1] + 3); set("Up", y < s[2] - 3); set("Down", y > s[2] + 3) end
    if s.kill and near then set("A", n % 24 < 5) end
    if s.kill and not stands(s.kill) or not s.kill and near then step = step + 1; since = n end
  end
  if step >= plan.film then
    shot = shot + 1
    if shot % 3 == 0 then scr:snapshot(string.format("f_%05d.png", shot)) end
  end
  if step > #plan or n > 1500 then print(what, "steps done", step - 1, "of", #plan); manager.machine:exit() end
end)
