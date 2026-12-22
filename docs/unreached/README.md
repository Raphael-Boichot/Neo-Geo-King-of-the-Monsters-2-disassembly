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

## Pictures that no action asks for (C)

![Frames that no used picture shows](unused_pictures_1.png)

*Read from the ROM, not forced in MAME. The label is the picture number, then its frames.*

A sprite can only show the pictures of the lists behind `SpriteActionTables`: `Sprite_SetAction` (`$006C9E`) is the only place that loads them. Of the 1,584 picture
numbers, 73 have valid frames but are in none of these lists ([list](unused_pictures.csv), `make unused-pictures`). 59 of them only repeat frames that are used. The other 14
hold 326 tiles that no used picture and no background shows; these tiles are not in the 1,459 above, since a picture refers to them.

| Picture | What it shows (by eye, I) | Tiles of its own |
|---|---|---:|
| `$5FC` | a chain of explosions, 19 frames | 188 |
| `$351` | a strip of water spray, 4 frames | 48 |
| `$65` | a firework burst | 38 |
| `$17F` | Lavicus bent forward, a pose between two used ones | 28 |
| `$2B5` | a yellow flash in the shape of a star | 14 |
| `$230` | a green splash | 4 |
| `$248` to `$24A` | more frames of the enemy helicopter | 2 |
| `$1E3` | Huge Frogger, almost the used picture `$1E2` | 0 |
| `$10D`, `$10E`, `$266`, `$531` | mixed pieces: their tiles were replaced later | 4 |

A picture that is in a list, but whose action never plays, is not counted here: see [animations never played](unused_animations.md).

## 34 KB of an older build (C)

`$0CD94C` to `$0D5FFF` of the program is read by nothing. The prototype holds the same bytes at the same place, and the lists
are the ones the prototype itself uses (at `$054D1C` in its program, equal except for the addresses). So they come from a build close to the prototype:

- `$0CE000`: the picture speeds and the picture lists by action, as at `$054D28`. Their addresses are written for `$2CE000`, so in that build the P2 data were at `$200000`;
- before and after: 4,672 tiles of the tile lists, all still found `$BFC0` bytes lower in the current lists.

19 pictures of the old lists are different: the monsters' actions `$34`, `$3C` and `$3D` had other pictures, and those of today's `$3C` and `$3D` were at `$6E` and `$6F`.
One boss action (Famardy, `$26`) and one speed changed too. No picture of the old lists is missing from the current program.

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
