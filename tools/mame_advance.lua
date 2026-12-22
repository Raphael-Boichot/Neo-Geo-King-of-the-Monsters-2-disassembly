-- Plays the whole game with the debug switches: invincible, and D of player 2 ends the battle EVERY frames after
-- its background appears. Logs the screen mode and background (OUT) and saves pictures. TILELOG as in mame_tiles.lua.
dofile("tools/mame_run.lua")
if os.getenv("TILELOG") then dofile("tools/mame_tiles.lua") end
local s=manager.machine.devices[":maincpu"].spaces["program"]
local F={} for _,p in pairs(manager.machine.ioport.ports) do for n,f in pairs(p.fields) do F[n]=f end end
local every=tonumber(os.getenv("EVERY") or "1500"); local o=io.open(os.getenv("OUT"),"w"); local last="";local since=0
H=emu.register_frame_done(function()
  local f=manager.machine.screens[":screen"]:frame_number(); if f<2600 then return end
  s:write_u8(0x100001,0x03)
  since=since+1
  local k=string.format("mode%d bg%d",s:read_u16(0x101006),s:read_u16(0x107CE6))
  if k~=last then o:write(f," ",k,"\n");o:flush();last=k;since=0 end
  if since==300 or since==340 or since==700 then manager.machine.screens[":screen"]:snapshot(string.format("adv_%05d_bg%d.png",f,s:read_u16(0x107CE6))) end
  F["P2 D"]:set_value((since>every and since%60<4) and 1 or 0)
  F["P1 A"]:set_value((f%40<3) and 1 or 0); F["P1 Right"]:set_value((f%300<200) and 1 or 0)
end)
