# Destructible elements and items (retail program)

Tags: C read in the code and seen in MAME, I inferred or only read in the code. Full lists: [scenery_table.md](scenery_table.md) (`make scenery`).

## The lists (C)

- `Scenery_Lists` (`$04BA28`): for each of the 9 backgrounds, an index and a data block. The index has one word per 16-pixel step of the
  scroll (`$101060`): the offset of the list to load at that step.
- A list is a run of 6-byte records (type, x, y), ended by `$FFFF`. Bit 15 of the type keeps the element until it is behind the scroll (I).
- `Scenery_Types` (`$052A22`): 85 types of 4 bytes: owner, picture, setup script, behaviour script.
- The setup script gives the item (value minus 3), the behaviour script gives the event.

Checked in four random runs with invincibility on (12,000 frames each): every item that came from scenery, on backgrounds 0 and 7, was the item
and the position of the table. The other backgrounds are only read in the code.

## How an element works (C)

An element that comes near the screen (`Scenery_PlaceNear`) becomes an object of pool 3. It runs its setup script, then its behaviour script. Once hit, it
takes the steps of its picture in `Scenery_BuildingSteps` instead. When it leaves the screen it goes back to the waiting list.

| $ | Behaviour | What the code does |
|---|---|---|
| 00 | none | waits to be hit |
| 01 | jet of fire | burns for 1 second every 7 seconds; gone once Famardy is in parts |
| 02 | hatch | during a boss battle, every 25 seconds: opens, lets 3 enemies out one second apart, closes |
| 03 | turret | during a boss battle, every 35 seconds: comes up and fires at a player, faster at the higher difficulties |
| 04 | cliff | three parts that break one by one, with items 7, 8 and 7; the background and the [high ground](drawing.md) change |
| 05 | bubbles | on the sea bed, at random every 8 to 10 seconds |
| 06 | broken pedestal | once a boss is there, the statue changes to its pedestal and explodes; only the [unplaced statue](unreached/unused_animations.md) has it |
| 07 | column of smoke | lava zone, every 10 seconds: shakes the screen and throws 5 balls of fire, which fall on marks on the ground |
| 08 | explosions | three explosions, then the next step |
| 09 | rubble | explosion, rubble, the item, four pieces of debris that bounce once |
| 0A | fall | the building goes down, then rubble, item and debris |
| 0B | part by part | bridges: up to four parts explode one after the other, then the item |
| 0C | gripped building | started by a monster that grips the building (player step $4D): explosions, rubble when it lets go, the item |
| 0D | nothing left | one explosion and no rubble; only the unplaced statue has it |

All of them ran in MAME, $06 and $0D only in forced runs: they belong to the unplaced statue.

## Items

`Item_EffectTable` (`$02FF04`) gives the routine of each item and `Item_Scores` (`$03015C`) its points.

| Item | Effect (I) |
|---|---|
| 1 | P: power level +1, up to 2; 1000 points if already at 2 |
| 2 | power down: back to level 0; already at level 0, it becomes item 9 |
| 3, 4, 5 | energy +8, +24, +40 (500 points if the energy is full) |
| 6, 7, 8 | 100, 500, 1000 points |
| 9 | bomb: the item explodes several times (`Item_09_Effect`, `$03686C`: behaviour $0F). The manual calls it a bomb too and speaks of large damage, which was not measured |
| $0A | 1-up (picture C) |
| $0B to $1A | random box: one of 16 items from a table |
| $20 to $34 | the hidden portraits, see [undocumented contents](undocumented.md) |

The maximum energy is 48, 56 or 64 at power level 0, 1 or 2 (`Player_EnergyMaxByLevel`, `$04CE06`).

Enemies have the same kind of lists (`Enemy_Lists`, `$049CF8`); byte 6 of their type (`Enemy_Types`, `$04CE0E`) is the item they drop.

## "Press the button in a timely manner when landing" (C)

At the end of the fall in the hide-out, the moment of the press decides what drops (`Step_48_Run`, `$013902` to `$013A10`). Tested frame by frame in
MAME with real inputs:

| First press of A, B or C | Result |
|---|---|
| in the last 2 frames before the ground | lands on its feet, and a 1-up drops ($0A) |
| in the 4 frames before those | falls on its back, and a 1000-point item drops ($08) |
| earlier, later or never | falls on its back, no item |

Only the first press below height $80 counts (about the last 11 frames); presses before that are ignored. D does nothing. The desert fall
runs the same code (read only, not played); the water stage has no reward.

![Press in the last 2 frames (top), just before (bottom)](screens/landing_1up.png)
