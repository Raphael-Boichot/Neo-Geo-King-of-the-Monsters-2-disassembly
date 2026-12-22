# Debug switches at `$100001`

`bDebugSwitches` is cleared at start-up and only tested after that, as in Sengoku 2. Each bit below was read in the code;
the last column says what a forced MAME run showed (2026-12-22).

| Bit | Code | Effect | Forced run |
|---|---|---|---|
| 0 | `$002B1A` | D of player 2 ends the battle ("MYSTERY ZONE" bonus) and goes to the next map | seen |
| 1 | `$01127C` | keeps the player timer +$57 at $7F: temporary invincibility that never ends (I) | with bit 6: no energy lost |
| 2 | `$03B42C` | shows fields of the current enemies in hex | seen |
| 3 | `$002ACE` | D of player 1 sets the energy of the two current bosses to 1; `bBlowUpEnemies` is set too, for the enemies on screen | seen: energy `$80` became 1, and the boss left after one hit |
| 4 | `$00B2A4` | the demo reads the pad instead of the recorded inputs | seen |
| 5 | `$00B2F4` | the demo plays a second set of recorded inputs | seen |
| 6 | `$007562` | skips a sprite collision test (I) | with bit 1: no energy lost |
| 7 | `$00045C` | shows the free time of each frame, with a dark band as a load gauge | seen |

All of them can be set from the DEBUG DIP SETTINGS menu of the Universe BIOS (DIP2, switch 1 = bit 0): [guide with pictures](unibios_guide.md#debug-switches).

![Bit 0, bit 2, bit 7](screens/debug_switches.png)
