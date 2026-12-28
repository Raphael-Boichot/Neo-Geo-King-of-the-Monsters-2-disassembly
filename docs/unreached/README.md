# Unreached sprite tiles (retail program)

Same idea as in the [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/tree/main/docs/unreached): two lists,
kept up to date after every verification pass. Of the 40,639 sprite tiles that are not blank:

| List | Tiles | |
|---|---:|---|
| **never seen** in any MAME run | 1,497 <!--f:tiles_never--> | [list](unreached_labels.csv), drawn on the two sheets below |
| **seen only in forced runs** | 1,172 <!--f:tiles_forced--> | [sheet](../pictures/unreached_forced_only.png), [list](forced_only.csv) |

The [character sheets](../characters.md) (44 types filmed in the hidden viewer) added nothing to either list.

All the others were displayed in 182 runs where nothing was forced on the screen (normal play, or helped: energy refilled, weaker bosses, battle chosen):
every battle fought in full with each monster, one and two players, all bosses, both endings, the versus game, the attract mode and the Japanese system ROM.

### The two sheets of the unused graphics

`make unused` draws them outside the game, so that no background or other sprite hides anything:

- [raw](../pictures/unused_raw.png): the tiles in the order of the ROM, in grey;
- [in colour](../pictures/unused_colour.png): the same graphics assembled as the frames of the program say.

![Unused graphics in colour](../pictures/unused_colour.png)

They hold what the program itself shows to be out of reach: the pictures that no action asks for, the Statue of Liberty, the frames that no picture shows, then the tiles that nothing refers to
(titles in hexadecimal). The 39 tiles `not seen` below are not there, since the game uses them. What each picture shows was named by eye (I).

**Palettes:** a frame gives the hardware palette of each tile (C), but its 16 colours change with the screen. The most frequent ones are drawn, so every palette is marked inferred (I).
Tiles without a frame have no palette at all: they take the one of the used tile with the nearest number, which is only a guess.

### Never seen (C)

The tile lists of the program are all known, so it also tells why:

| `why` in the list | Tiles | |
|---|---:|---|
| `no list` | 914 | nothing in the program refers to them |
| `unused frame` | 537 | in frames that no picture shows ([in context](unreached_in_context_1.png), red frames) |
| `unused background block` | 7 | in blocks that no map uses |
| `not seen` | 39 | used by the program: 31 are crushed ground at places where no monster stepped, 8 are a skipped first frame (below) |

The first three lines (1,458 tiles) cannot appear without a change of the ROM, so they were not forced.

- **A skipped first frame**: a picture whose speed is 1 goes to its second frame before the first one is drawn (`Sprite_Animate`, `$006B70`). Pictures `$19F`, `$334` and `$335`
  start with a frame that nothing else shows, so its 8 tiles never appear, although the pictures play in every battle.
- **Ground crushed twice**: crushed ground is the same tile + 1. Once in the first 161 runs, a tile was crushed again and became tile + 2 (`$00D76`), which no list holds.
  `Bg_QueueCrush` (`$0054B2`) only looks for the same place in the short queue of changes not yet drawn (I for the cause).

### Seen only in forced runs (C, forced)

| How | Tiles |
|---|---:|
| the action was written on its own monster, in its own battle (`tools/mame_force_action.lua`) | 407 |
| the picture was chosen in the game's hidden sprite viewer (`tools/mame_picture_view.lua`, [hidden tools](../undocumented.md)) | 765 |

326 of them belong to pictures that no action asks for (below). The others have an action that did not play in the runs: some are certainly playable, such as buildings carried
by a monster. See [animations never played](unused_animations.md).

**Numbers above the ROM** (checked 2026-12-28, 21 runs): the video chip ignores the bits of a tile number above the C ROMs, and the tile logs now do the same. The program's own lists
never use such bits (C). They only appear for a few frames when the screen changes (when a battle is set up, for example), in left-over data of the video RAM: no tile of the two lists is among them. The same left-over data holds
`$0AAA0` to `$0AAA2` when Cyber Woo is chosen: not counted as seen. The new seeds showed one more crushed ground tile and 79 tiles that had only been seen forced
(the 1-up, a building, monsters in Famardy's mouth).

Which code can show each group: [callers.md](callers.md). The owner's verdicts on unclear content go in [owner_verdicts.csv](owner_verdicts.csv).

### Updating the lists

`make unused-tiles` writes everything here. After a verification pass, give it the new tile logs (`TILELOG=`):

```
make unused-tiles LOGS="--play run1.txt run2.txt --forced 'how it was forced' run3.txt"
```

A tile seen in a normal or helped run leaves both lists; a tile seen in a forced run moves from the first to the second.

## What is there (by eye, I)

- frames of the first pages that never play: a brain with an eye, a rolling eye, a butterfly creature, a small robot, submarines, waves, flames;
- "P1" and "P2" markers;
- pieces of the title logo ("KING OF THE MONSTERS", "NEXT THING") and a panel with a repeated "NEXT THING" text;
- empty tiles that carry their own number in hexadecimal, left by the drawing tool;
- water, ground and jellyfish-like tiles that no list uses.

Some frames mix tiles of unrelated pictures (12:76, 43:5, 50:4, 58:2): their tiles were probably replaced after the list was made.

## Pictures that no action asks for (C)

![Frames that no used picture shows](unused/unused_pictures_1.png)

*Read from the ROM. The label is the picture number, then its frames.*

![In the hidden sprite viewer](../screens/unused_pictures_forced.png)

*Forced: chosen in the hidden sprite viewer over the paused first battle. `$5FC`, `$351`, `$65`; `$17F`, `$2B5`, `$230`.*

A sprite can only show the pictures of the lists behind `Sprite_ActionTables`: `Sprite_SetAction` (`$006C9E`) is the only place that loads them. Of the 1,584 picture
numbers, 73 have valid frames but are in none of these lists ([list](unused_pictures.csv), `make unused-pictures`). 59 of them only repeat frames that are used. The other 14
hold 326 tiles that no used picture and no background shows; these tiles are in the forced list, since the hidden viewer can show them.

| Picture | What it shows (by eye, I; the first six agreed by the owner) | Tiles of its own |
|---|---|---:|
| `$5FC` | a chain of explosions, 19 frames | 188 |
| `$351` | a strip of water spray, 4 frames | 48 |
| `$65` | a firework burst | 38 |
| `$17F` | Lavicus lying after a slam, a second drawing of the used picture `$164` ([below](#unclear-pictures-the-owners-opinion)) | 28 |
| `$2B5` | a yellow flash in the shape of a star | 14 |
| `$230` | a green splash | 4 |
| `$248` to `$24A` | more frames of the enemy helicopter | 2 |
| `$1E3` | Huge Frogger, almost the used picture `$1E2` | 0 |
| `$10D`, `$10E`, `$266`, `$531` | mixed pieces: their tiles were replaced later | 4 |

A picture that is in a list, but whose action never plays, is not counted here: see [animations never played](unused_animations.md).

## Unclear pictures: the owner's opinion

![1 explosions, 2 water spray, 3 firework, 4 Lavicus, 5 yellow flash, 6 green splash, 7 THE NEXT THING, 8 fireball](../screens/unclear_pictures.png)

*Forced, in the hidden viewers. 1 to 6 are asked for by no action; 7 and 8 have an action that no run displayed.* Shown to the owner with these
descriptions, who first answered for all eight at once: "yeah, looks OK" (2026-12-22). So the descriptions are agreed. The owner then said more about two of them, and
both remarks were right about what the player sees. The record is [owner_verdicts.csv](owner_verdicts.csv). What the other six were made for was not said and stays unknown.

### Picture 4, Lavicus: "pretty sure Lavicus bent forward is used, like after a slam for example"

![Lavicus slammed by Super Geon, the picture used there, the unused picture](../screens/lavicus_slammed.png)

*1: helped (grapple won by `tools/mame_grapple.lua`). 2 and 3: forced, in the hidden viewers.*

The pose is used: after a slam by any of the three monsters, Lavicus lies like this, with action `$2D`, picture `$164` (2). Picture `$17F` (3) is a second drawing of it, with
the arms and the fin hanging down, perhaps meant for the fall (I). Nothing asks for it (C): throws only choose an action, and no action of any type holds `$17F`. In 206 throws in
MAME, with both throws of the three monsters, none of its 28 tiles was displayed.

### Picture 7, THE NEXT THING: "the next thing is the main spalsh screen of the game..."

![The coloured panel, then the choice of the game with two players, twice](../screens/game_choice_two_players.png)

*1: forced, in the hidden viewer. 2 and 3: normal play, both players in before the choice of the game.*

The title screen shows the same words, but as another graphic: none of the 30 tiles of the panel is displayed there. The panel belongs to the choice of the game. When both
players are in, the one-player game cannot be chosen, and a grey THE NEXT THING takes its place (action `$3D`, `Select_GameTypePictures`). The coloured panel (action `$3C`) would
be its chosen look, but `Select_GameTypeMark` skips that place, so only its colours are never shown (C).

### Same drawing, other tile number (C)

The lists count tile numbers, not drawings. All 30 tiles of the coloured panel are exact copies of those of the grey one. The other entries were checked for the same cause: 411
of the 2,749 listed tiles are copies of a displayed tile (mirrored ones included), 343 of the never seen and 68 of the forced ones. The panel is the only group that is a copy as
a whole. The other pictures above are not: `$5FC` has 4 such tiles of 188, and `$17F` none.

## 34 KB of an older build (C)

`$0CD94C` to `$0D5FFF` of the program is read by nothing. The prototype holds the same bytes at the same place, and the lists
are the ones the prototype itself uses (at `$054D1C` in its program, equal except for the addresses). So they come from a build close to the prototype:

- `$0CE000`: the picture speeds and the picture lists by action, as at `$054D28`. Their addresses are written for `$2CE000`, so in that build the P2 data were at `$200000`;
- before and after: 4,672 tiles of the tile lists, all still found `$BFC0` bytes lower in the current lists.

19 pictures of the old lists are different: the monsters' actions `$34`, `$3C` and `$3D` had other pictures, and those of today's `$3C` and `$3D` were at `$6E` and `$6F`.
One boss action (Famardy, `$26`) and one speed changed too. No picture of the old lists is missing from the current program.

## How the lists work (C)

- `Sprite_PictureTable` (`$086000`): 2,048 picture numbers, each the start of a list of frames at `Sprite_PictureFrames` (`$0F5000`, offset x 16). A frame
  is 4 bytes: flags and frame number, then width - 1 and height - 1. The list ends at flag `$1000` (stop) or `$4000` (loop).
- Width and height give a size number (`Sprite_FrameSizeIndex`, `$0549AC`); each of the 106 sizes has its own block of tile lists (`Sprite_FrameSizeData`,
  `$054B80`), 4 bytes per tile, by columns.
- 2,134 frames are shown by a picture and 687 are not; most of those 687 only reuse tiles seen elsewhere ([list](unused_frames.csv)).
- Backgrounds are blocks of 20 x 16 tiles at `Bg_Blocks` (`$0D6000`), placed by two maps (`$052EDC`, `$053ADC`). Crushed ground is the same
  tile + 1. 16 parts are replaced after an event (`Bg_Patches`, `$05C912`).

A picture number that the program defines but never asks for still counts as reached here: see [animations never played](unused_animations.md).
