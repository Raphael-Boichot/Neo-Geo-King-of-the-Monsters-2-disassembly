# Roadmap

Game: King of the Monsters 2 - The Next Thing (SNK 1992, NGH 039, MAME `kotm2`). Same order as the
[Sengoku 2 roadmap](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/ROADMAP.md): cartridge
first, then the CD. Levels L0-L6 and evidence tags (C read in code or seen in MAME, W public reference,
I inferred, ? doubt) are defined in that repository's
[SKILL.md](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/SKILL.md).

## Stage 0. Intake: done (2026-12-22)

- [x] Dumps identified against MAME's list ([docs/intake.md](docs/intake.md), `roms.sha1`)
- [x] CD data track extracted (`make ngcd-files`, `ngcd/files.csv`)
- [x] Tools copied from Sengoku 2 and adapted

## Stage 1. Retail P ROMs: rebuild and trace (L0-L2)

- [x] L0: `make source` + `make check` rebuild `039-p1.p1` and `039-p2.p2` byte for byte
- [x] Static trace: 0<!--f:unresolved--> unresolved computed jumps out of 68<!--f:computed_jumps-->;
      90<!--f:speculative--> speculative entries (code that follows a routine end but that nothing found so far
      refers to) and 399<!--f:raw_words--> instructions kept as raw words (GNU as encodes them differently)
- [x] First MAME coverage: attract mode and two bot games
- [x] Coverage of the 7 battles with each monster, the ending, two players, versus, game over, AES ([coverage](coverage/README.md))
- [x] Decide which speculative entries are really dead code: one was a table, the other 90 are dead ([docs/dead_code.md](docs/dead_code.md), `make dead-code`)

## Stage 2. Retail names, RAM map, editable tree (L3-L5)

- [x] Main loop, the 12 screen modes, VBlank, sound queue, palette effects, fix-layer tasks, object and sprite pools
- [x] Hidden tools and debug switches ([docs/undocumented.md](docs/undocumented.md), [docs/debug_switches.md](docs/debug_switches.md))
- [x] Soft DIPs and languages ([docs/languages.md](docs/languages.md)); behaviours of players, enemies, bosses and scenery by table number
- [x] What each numbered behaviour of enemies and bosses does, enemy records and waves ([docs/enemies.md](docs/enemies.md), `make enemies`)
- [x] Sprite drawing, backgrounds, camera, kinds of ground ([docs/drawing.md](docs/drawing.md)); behaviours of the scenery ([docs/scenery.md](docs/scenery.md))
- [x] Scripts of the scenes between the fights ([docs/stage_scripts.md](docs/stage_scripts.md), `make stage-scripts`)
- [x] Work RAM map (`make ram-access`), every address used by the code named
- [x] Fields of the [objects and sprites](docs/objects.md)
- [x] P ROM byte map ([docs/rom_map.png](docs/rom_map.png))
- [x] Source split into files (`symbols/modules.csv`), pointer tables (`symbols/pointers.csv`), moved build compared with the original (`make relocate`)
- [x] Animation, picture, background, scenery and enemy data written as tables (`symbols/data_layout.csv`), then the texts with their commands and the small tables: 100 % of the data bytes

## Stage 3. Other builds

- [x] Older revision (`kotm2a`) and prototype (`kotm2p`): list what changed ([docs/prototype.md](docs/prototype.md))
- [x] Older revision and prototype: byte for byte rebuild with the names of the retail program ([builds/](builds/README.md), `make builds-source`, `make builds-check`)
- [ ] NGCD program (`039_P1.PRG`, `039_P2.PRG`), then `039_P3.PRG`, which `IPL.TXT` does not load

## Stage 4. Sound and graphics

- [x] M1 (Z80) rebuild (`make m1-check`) and sound command map ([docs/sound.md](docs/sound.md))
- [x] M1: music data format and memory of the player ([docs/music.md](docs/music.md), `make music`)
- [ ] CD driver `SOUND3.Z80`
- [x] Unreached sprite tiles, from the tile lists of the program, in two lists: never seen, and seen only in forced runs ([docs/unreached](docs/unreached/README.md))
- [x] Animations never played, picture numbers in no table (`docs/unreached/unused_animations.md`)
- [x] S1 and C ROM tile sheets (`make gfx-source`, `make gfx-check`), V samples (`m1/samples.csv`, `make samples-source`, `make samples-check`)
