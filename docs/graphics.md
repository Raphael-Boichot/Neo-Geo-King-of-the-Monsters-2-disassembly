# Graphics

Tags: C read in the code or seen in MAME, W public reference, I inferred.

| ROM | Content | Tools |
|---|---|---|
| S1, 128 KB | 4,096 fix tiles of 8 x 8 pixels: texts, panels, life bars | `make gfx-source`, `make gfx-check` |
| C1 to C4, 5 MB | 40,960 sprite tiles of 16 x 16 pixels, 40,639 not blank: monsters, bosses, buildings and the backgrounds too | the same |

`make gfx-source` writes every tile as PNG sheets in `build/gfx`, and `make gfx-check` turns them back into ROMs identical to the dumps (C). The sheets are SNK's work: they stay out of
the repository.

- **Tile numbers** are those of the hardware: 0 to 16,383 in the first half of C1 and C2, 16,384 to 24,575 in C3 and C4, nothing from 24,576 to 32,767, then 32,768 to 49,151 in the second half
  of C1 and C2 (C, compared with the sprite region of MAME).
- **Palettes**: 512 sets of 16 colours at `Palette_Data` (`$080000`). `Palette_SetTable` (`$042960`) says which ones each screen uses, 256 numbers a screen (C).
- **Pictures and frames**: 1,584 picture numbers, each a list of frames, each frame a list of tiles by columns with its palette and flips (C): [how the lists work](unreached/README.md#how-the-lists-work-c).
- **Backgrounds**: blocks of 20 x 16 tiles placed by two maps (C).

| Page | What it holds |
|---|---|
| [How the picture is made](drawing.md) | sprites, two backgrounds, camera, kinds of ground |
| [Characters](characters.md) | a sheet of frames for each monster, boss and enemy |
| [Unreached tiles](unreached/README.md) | the unused graphics, [raw](pictures/unused_raw.png) and [in colour](pictures/unused_colour.png) |
| [Animations never played](unreached/unused_animations.md) | the Statue of Liberty and others |
| [Battles and backgrounds](screens.md) | which background belongs to which battle |
