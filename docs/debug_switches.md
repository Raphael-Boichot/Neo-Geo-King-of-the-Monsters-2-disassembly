# Debug switches

RAM bytes that the finished game tests and never sets, in home (AES) and in arcade (MVS) mode. `bToolSelect` (`$100000`) and `bDebugSwitches` (`$100001`) are cleared at
start-up and only tested after that, as in Sengoku 2. Each bit was read in the code; the column "Forced run" says what MAME showed (2026-12-22).
Menus are in [menus](menus.md), button codes in [codes](codes.md).

| Address | Bit | Tested at | Effect (read in the code) | Forced run | Tag |
|---|---|---|---|---|---|
| `$100000` | 0 to 7 | `$000590` | Select opens a [hidden tool](undocumented.md#hidden-tools-c-forced) instead of the pause | seen: tools 1, 2, 7, 8 | C |
| `$100001` | 0 | `$002B1A` | D of player 2 ends the battle ("MYSTERY ZONE" bonus) and goes to the next map | seen | C |
| `$100001` | 1 | `$01127C` | keeps the player timer +$57 at $7F: temporary invincibility that never ends | with bit 6: no energy lost | I |
| `$100001` | 2 | `$03B42C` | shows fields of the current enemies in hex | seen | C |
| `$100001` | 3 | `$002ACE` | D of player 1 sets the energy of the two current bosses to 1; `bBlowUpEnemies` is set too, for the enemies on screen | seen: energy `$80` became 1, and the boss left after one hit | C |
| `$100001` | 4 | `$00B2A4` | the demo reads the pad instead of the recorded inputs | seen | C |
| `$100001` | 5 | `$00B2F4` | the demo plays a second set of recorded inputs | seen | C |
| `$100001` | 6 | `$007562` | skips a sprite collision test | with bit 1: no energy lost | I |
| `$100001` | 7 | `$00045C` | shows the free time of each frame, with a dark band as a load gauge | seen | C |

All the bits can be set from the DEBUG DIP SETTINGS menu of the Universe BIOS (DIP2, switch 1 = bit 0): [guide with pictures](unibios_guide.md#debug-switches).

![Bit 0, bit 2, bit 7](screens/debug_switches.png)
