# Unreached sprite tiles (retail program)

Same idea as in the [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/tree/main/docs/unreached),
but read from the program instead of from MAME runs: all tile lists of this game are in known tables. `make unused-tiles` writes everything here.

| | Tiles |
|---|---|
| not blank in the C ROMs | 40,639 |
| never referenced by a picture or a background | 1,459 ([all of them](../Unreached_tiles.png), [list](unreached_labels.csv)) |
| of which in frames that no picture shows | 537 ([in context](unreached_in_context_1.png), red frames) |
| of which in background blocks that no map uses | 7 |
| of which in no list at all | 915 |

Checked against 77 MAME runs, among them every battle fought in full with each monster, all bosses up to the ending, the versus game, the attract mode and the
Japanese system ROM (`tools/mame_battle.lua`, [conditions](unused_animations.md)). 37,427 tile numbers were displayed and none of them is in the list.

## What is there (by eye, I)

- frames of the first pages that never play: a brain with an eye, a rolling eye, a butterfly creature, a small robot, submarines, waves, flames;
- "P1" and "P2" markers;
- pieces of the title logo ("KING OF THE MONSTERS", "NEXT THING") and a panel with a repeated "NEXT THING" text;
- empty tiles that carry their own number in hexadecimal, left by the drawing tool;
- water, ground and jellyfish-like tiles that no list uses.

Some frames mix tiles of unrelated pictures (12:76, 43:5, 50:4, 58:2): their tiles were probably replaced after the list was made.

## How the lists work (C)

- `PictureTable` (`$086000`): 2,048 picture numbers, each the start of a list of frames at `PictureFrames` (`$0F5000`, offset x 16). A frame
  is 4 bytes: flags and frame number, then width - 1 and height - 1. The list ends at flag `$1000` (stop) or `$4000` (loop).
- Width and height give a size number (`FrameSizeIndex`, `$0549AC`); each of the 106 sizes has its own block of tile lists (`FrameSizeData`,
  `$054B80`), 4 bytes per tile, by columns.
- 2,134 frames are shown by a picture and 687 are not; most of those 687 only reuse tiles seen elsewhere ([list](unused_frames.csv)).
- Backgrounds are blocks of 20 x 16 tiles at `BgBlocks` (`$0D6000`), placed by two maps (`$052EDC`, `$053ADC`). Crushed ground is the same
  tile + 1. 16 parts are replaced after an event (`BgPatches`, `$05C912`).

A picture number that the program defines but never asks for still counts as reached here: see [animations never played](unused_animations.md).
The unused blocks and frames were not forced in MAME.
