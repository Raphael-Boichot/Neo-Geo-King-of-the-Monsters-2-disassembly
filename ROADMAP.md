# Roadmap

Plan for the disassembly of **King of the Monsters 2 - The Next Thing** (SNK 1992, NGH 039, MAME set `kotm2`): first the MVS cartridge, then the
Neo Geo CD release. Same sections and same stages as the
[Sengoku 2 roadmap](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/ROADMAP.md). The practical guide is
[HOW_TO_DISASSEMBLE.md](HOW_TO_DISASSEMBLE.md); the levels L0-L6 and the working rules are in [SKILL.md](SKILL.md).

Tags: **C** confirmed (read in the code or seen in MAME), **W** public reference, **I** inferred, **?** doubt.

## Sources this plan is built on

| Repository | What it gives this project |
|---|---|
| [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly) | the model: tools, method, structure of the repository; checked for news before each new stage |
| [SP-S2 BIOS disassembly](https://github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly) | names of the BIOS RAM, calls and registers |

## What King of the Monsters 2 is made of

Measured at intake: [docs/intake.md](docs/intake.md) has the sizes, the header and the CD file list; `roms.sha1` and `ngcd/files.csv` hold the SHA-1s. In short (C):

- MVS: P1 and P2 512 KB each (1 MB in a row, no bank switch), S1 and M1 128 KB, V2 2 MB, V4 1 MB, C1/C2 2 MB, C3/C4 512 KB. An older revision and a
  prototype also exist.
- NGCD track 1: `039_P1.PRG` and `039_P2.PRG` are a reworked build of the program. `039_S1.FIX` is the S1 byte for byte. All the cartridge tiles are in the
  `.SPR` files, with 2,094 more.

## Levels, with their evidence

The levels are defined in [SKILL.md](SKILL.md). `done` only when the test holds in full; otherwise what is left, with a count.

| ROM | L0 identical | L1 bytes typed | L2 traced and run | L3 names | L4 RAM and fields | L5 can be moved | L6 reference |
|---|---|---|---|---|---|---|---|
| P1, P2, retail | done: `make source check` | done: 0 bytes untyped (`make stats`) | partial: 0 unresolved jumps, 7,543 of the 56,061 traced instructions never seen running | done: no routine without a name | done: every address used, except the base of `a5` | done: moved build played like the original in MAME (2026-12-22) | partial: see "Left on purpose" |
| P1, P2, older revision and prototype | done: `make builds-source builds-check` | done, from the retail tables | partial: 0 unresolved jumps, not run as a whole | done, the retail names | done, the retail names | not tried | [what changed](docs/prototype.md) |
| M1 (Z80) | done: `make m1-source m1-check` | partial: [the music data](docs/music.md) is decoded, not every table has its rows | code traced; [the sound codes](docs/sound.md) played in MAME | partial: 103 names, 3 of them inferred | partial: memory of the music player | not tried | sound codes, music, samples never played |
| S1, C (graphics) | done: `make gfx-source gfx-check` | done: [tiles](docs/graphics.md) | | | | | partial: 1,498 tiles never seen, [listed](docs/unreached/README.md) |
| V (samples) | done: `make samples-source samples-check` | done: every sample has its bounds (`m1/samples.csv`) | | | | | [three never played](docs/sound.md) |
| Neo Geo CD | waits for the owner's go; the files are extracted | | | | | | |

## Left on purpose

Closed subjects: nobody goes back to them without a question from the owner.

- **Code never seen running** (7,543 instructions): the [hidden tools](docs/undocumented.md), [dead code](docs/dead_code.md) and rare branches. Read, not played.
- **27 behaviours, 14 pictures and 1,498 tiles that no run showed**: listed with pictures. Why they were dropped is not in the program.
- **3 names of the sound program tagged I**: two vibrato switches and one that clears the effect channels.
- **What SNK's manual says and the program does not do**: written side by side in [names](docs/game_terms.md).
- **The older revision and the prototype** have no moved build of their own: their differences from retail are listed line by line.

## Stages

Each stage ends with a measurable result and a status line in the README. Levels are per component: never one percentage for the whole game.

### Stage 0. Intake and skeleton: done (2026-12-22)

- [x] Dumps identified against MAME's list ([docs/intake.md](docs/intake.md), `roms.sha1`)
- [x] CD data track extracted (`make ngcd-files`, `ngcd/files.csv`)
- [x] Tools copied from Sengoku 2 and adapted; since 2026-12-28 they are those of the kit shared by the series, plus the ones of this game ([tools](tools/README.md))
- [x] Every sprite tile of the CD compared with the cartridge (`make spr-map`)

### Stage 1. MVS P ROM: rebuild and trace (L0-L2): done (2026-12-22)

- [x] L0: `make source` + `make check` rebuild `039-p1.p1` and `039-p2.p2` byte for byte
- [x] Static trace: 0<!--f:unresolved--> unresolved computed jumps out of 68<!--f:computed_jumps-->;
      90<!--f:speculative--> speculative entries (code that follows a routine end but that nothing found so far
      refers to) and 399<!--f:raw_words--> instructions kept as raw words (GNU as encodes them differently)
- [x] First MAME coverage: attract mode and two bot games
- [x] Coverage of the 7 battles with each monster, the ending, two players, versus, game over, AES ([coverage](coverage/README.md))
- [x] Decide which speculative entries are really dead code: one was a table, the other 90 are dead ([docs/dead_code.md](docs/dead_code.md), `make dead-code`)

### Stage 2. MVS P ROM: names, RAM, editable tree (L3-L5): done (2026-12-22)

- [x] Main loop, the 12 screen modes, VBlank, sound queue, palette effects, fix-layer tasks, object and sprite pools
- [x] Hidden tools and debug switches ([docs/undocumented.md](docs/undocumented.md), [docs/debug_switches.md](docs/debug_switches.md)); genuine [menus](docs/menus.md) and [codes](docs/codes.md) apart
- [x] Soft DIPs and languages ([docs/languages.md](docs/languages.md)); behaviours of players, enemies, bosses and scenery by table number
- [x] What each numbered behaviour of enemies and bosses does, enemy records and waves ([docs/enemies.md](docs/enemies.md), `make enemies`)
- [x] Sprite drawing, backgrounds, camera, kinds of ground ([docs/drawing.md](docs/drawing.md)); behaviours of the scenery ([docs/scenery.md](docs/scenery.md))
- [x] Scripts of the scenes between the fights ([docs/stage_scripts.md](docs/stage_scripts.md), `make stage-scripts`)
- [x] Work RAM map (`make ram-access`), every address used by the code named
- [x] Fields of the [objects and sprites](docs/objects.md)
- [x] P ROM byte map ([docs/rom_map.png](docs/rom_map.png))
- [x] Source split into files (`symbols/modules.csv`), pointer tables (`symbols/pointers.csv`), moved build compared with the original (`make relocate-mame`)
- [x] Animation, picture, background, scenery and enemy data written as tables (`symbols/data_layout.csv`), then the texts with their commands and the small tables: 100 % of the data bytes

### Stage 3. MVS other ROMs, other builds and understanding: done

- [x] M1 (Z80) rebuild (`make m1-check`) and sound command map ([docs/sound.md](docs/sound.md))
- [x] M1: music data format and memory of the player ([docs/music.md](docs/music.md), `make music`)
- [x] Unreached sprite tiles, from the tile lists of the program, in two lists: never seen, and seen only in forced runs ([docs/unreached](docs/unreached/README.md))
- [x] Animations never played, picture numbers in no table (`docs/unreached/unused_animations.md`)
- [x] S1 and C ROM tile sheets (`make gfx-source`, `make gfx-check`), V samples (`m1/samples.csv`, `make samples-source`, `make samples-check`)
- [x] Older revision (`kotm2a`) and prototype (`kotm2p`): list what changed ([docs/prototype.md](docs/prototype.md))
- [x] Older revision and prototype: byte for byte rebuild with the names of the retail program ([builds/](builds/README.md), `make builds-source`, `make builds-check`)

### Stage 4. NGCD: extract, rebuild, port the names: not started (waits for the owner)

- [x] Extract the track 1 files (done in Stage 0)
- [ ] NGCD program (`039_P1.PRG`, `039_P2.PRG`), then `039_P3.PRG`, which `IPL.TXT` does not load
- [ ] CD driver `SOUND3.Z80`

### Stage 5 (optional). MVS -> NGCD conversion guide

Planned in the [Sengoku 2 roadmap](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/ROADMAP.md); this game can be a second example.

## Next steps

Done since the stages above: lists of unreached tiles, forced checks, [sheets of frames](docs/characters.md), [Universe BIOS guides](docs/unibios_guide.md),
[save states](docs/save_states.md), the owner's verdicts ([owner_verdicts.csv](docs/unreached/owner_verdicts.csv)), and on 2026-12-28 the alignment with the shared kit of the
series: same tools, same pages, same style of names, [genuine](docs/menus.md) apart from [hidden](docs/undocumented.md).

Next: the Neo Geo CD version (Stage 4).

## Open questions for the owner

- When to start the Neo Geo CD version.

## Rules

- No ROM, no extracted file, no rebuilt image in git (SNK's); `make check` works from the SHA-1s.
- Every claim tagged C / W / I / ?; forced runs said to be forced; recompute a number before quoting it.
- Regenerate, rebuild and `make consistency` before every commit; this file and the README status table move together.
- Public references only (SNK ROMs, NeoGeoDev wiki, MAME, the owner's repositories). No disassembly of the Universe BIOS.
- Common structure with the other games of the series: a page or a tool that several repositories have keeps the same name and place.
