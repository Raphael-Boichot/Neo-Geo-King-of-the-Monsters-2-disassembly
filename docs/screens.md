# Battles and backgrounds (retail program)

Seen in MAME with `tools/mame_advance.lua` (forced: invincible, each battle ended by the debug switch, bit 0 of `$100001`), with the three
monsters. The background number is `wBackground` (`$107CE6`).

| Battle | Place | Boss | Background | Enemy type of the boss (I) |
|---|---|---|---|---|
| 1 | AMERICAN CITY | HUGE FROGGER | 0 | 4 |
| 2 | FRENCH CITY | EIFFLELYTE | 2 | 6 |
| bonus | grapple contest on a rock | - | 12 | - |
| 3 | GRAND CANYON | CLAWHEAD | 3 | 3 |
| 4 | DESERT | BEETLE MASTER | 4 | 7 |
| 5 | SEA BED | AQUA SLUG | 1 | 5 |
| bonus | hits under water | - | 9 | - |
| 6 | LAVA ZONE | LAVICUS | 5 | 8 |
| 7 | HIDE-OUT | FAMARDY ("UNKNOWN") | 6 | 9 |
| versus game | city by the sea | - | 7 | - |

Backgrounds 8, 10 and 11 appear in the attract mode. The enemy types come from the boss music: `$004B96` picks it by type in the hide-out,
where the bosses come back, and by background elsewhere, and the sound codes match.

![Bosses, then the ending](screens/bosses.png)

![Battles in order](screens/battles.png)
