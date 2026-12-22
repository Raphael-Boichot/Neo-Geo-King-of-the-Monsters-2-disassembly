# Save states at every battle

To check something in a battle without playing up to it. `tools/save_states.sh` makes 31 MAME save states in about a minute:

| State | Moment |
|---|---|
| `battle1_1p_start` to `battle7_1p_start` | the fight starts, one player |
| `battle1_2p_start` to `battle7_2p_start` | the same with two players |
| `battle1_1p_boss` to `battle7_2p_boss` | one second after the boss has arrived (battle 7: the first of the bosses that come back) |
| `battle7_1p_famardy`, `battle7_2p_famardy` | battle 7, the last boss |
| `versus_2p_start` | versus game, first round |

Battles are numbered as [in the game](screens.md): 1 American city, 2 French city, 3 Grand Canyon, 4 desert, 5 sea bed, 6 lava zone, 7 hide-out. In battle 6 the boss
is there from the start. Player 1 is Super Geon, except in the versus game (Cyber Woo).

![Battles 1 to 7: start, boss, start with two players; then Famardy, 30 seconds after the load, and the versus game](screens/save_states.png)

## Making and checking them

```
tools/save_states.sh make build/states          # all of them; add battle numbers to make only some (8 = versus)
tools/save_states.sh check build/states         # loads each one, lets the bot play 30 seconds, takes a picture before and after
mame kotm2 -bios euro -rompath mame/roms -state_directory build/states/sta -state battle5_2p_start
```

The states are not in git: they only load in the MAME version, the ROM set (`kotm2`) and the system ROM (`-bios euro`) that made them, so everyone makes their own.

## What was changed to make them (helped)

- The battle was chosen by writing `wStep` (`$101014`) on the world map, as in the [level select](unibios_guide.md#level-select).
- The `boss` and `famardy` states were reached by the bot of `tools/mame_battle.lua`, with refilled energy and timer. In battle 7 the bosses before Famardy were weakened.
- No debug switch is set in any state. The players have the power level that they would have at the start of a game, plus what the bot picked up.

Checked 2026-12-22 with MAME 0.264: all 31 load with the right battle and number of players, and the game goes on for 1,800 frames. These runs displayed no tile that was new to the
[lists of unreached tiles](unreached/README.md).

## Using them in a script

`manager.machine:load("battle3_1p_boss")` on the second frame, with `-state_directory build/states/sta`. `tools/mame_force.lua`, `tools/mame_behaviour_view.lua` and
`tools/mame_type_view.lua` take the name in `STATE`.
