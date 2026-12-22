# Destructible elements and items (retail program)

Tags: C read in the code and seen in MAME, I inferred or only read in the code. Full lists: [scenery_table.md](scenery_table.md) (`make scenery`).

## The lists (C)

- `SceneryLists` (`$04BA28`): for each of the 9 backgrounds, an index and a data block. The index has one word per 16-pixel step of the
  scroll (`$101060`): the offset of the list to load at that step.
- A list is a run of 6-byte records (type, x, y), ended by `$FFFF`. Bit 15 of the type keeps the element until it is behind the scroll (I).
- `SceneryTypes` (`$052A22`): 85 types of 4 bytes: owner, picture, setup script, behaviour script.
- The setup script gives the item (value minus 3), the behaviour script gives the event.

Checked in four random runs with invincibility on (12,000 frames each): every item that came from scenery, on backgrounds 0 and 7, was the item
and the position of the table. The other backgrounds are only read in the code.

## Events (I)

| Behaviour | What the code does |
|---|---|
| 1 | timed animation, 420 frames |
| 2, 3 | shoots at the player during the boss, 1500 or 2100 frames |
| 4 | three parts that drop items 7, 8 and 7, then the background map changes |
| 5 | effect repeated every 480 to 607 frames |
| 6 | appears with the boss |
| 7 | countdown of 600 frames, sound `$DE`, then the screen shakes |

## Items

`ItemEffects` (`$02FF04`) gives the routine of each item and `ItemScores` (`$03015C`) its points.

| Item | Effect (I) |
|---|---|
| 1 | P: power level +1, up to 2; 1000 points if already at 2 |
| 2 | power down: back to level 0 |
| 3, 4, 5 | energy +8, +24, +40 (500 points if the energy is full) |
| 6, 7, 8 | 100, 500, 1000 points |
| 9 | not understood yet |
| $0A | 1-up (picture C) |
| $0B to $1A | random box: one of 16 items from a table |
| $20 to $34 | the hidden portraits, see [undocumented contents](undocumented.md) |

The maximum energy is 48, 56 or 64 at power level 0, 1 or 2 (`EnergyMaxByLevel`, `$04CE06`).

Enemies have the same kind of lists (`EnemyLists`, `$049CF8`); byte 6 of their type (`EnemyTypes`, `$04CE0E`) is the item they drop.
