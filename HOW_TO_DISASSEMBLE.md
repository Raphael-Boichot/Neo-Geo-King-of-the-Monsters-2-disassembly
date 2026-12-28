# How to disassemble a Neo Geo game (worked example: King of the Monsters 2)

Same sections as the [Sengoku 2 guide](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/HOW_TO_DISASSEMBLE.md), which has the
general explanations and more MAME traps. This page has the commands and what is particular to this game. The method is in [SKILL.md](SKILL.md), the plan in
[ROADMAP.md](ROADMAP.md).

## 1. Install

```sh
sudo apt-get install -y binutils-m68k-linux-gnu mame python3-pil python3-numpy z80asm
pip install capstone
```

## 2. Dumps (never in git)

Use your own dumps. `game.json` says which file is what; `python3 tools/intake.py` wrote its first version. `roms/`, `build/` and `mame/` are git-ignored; `make roms-check` compares every file with `roms.sha1`.

| Where | What |
|---|---|
| `roms/mvs/` | the MAME `kotm2` set unzipped, with `kotm2a/` and `kotm2p/` as sub-folders |
| `roms/ngcd/track01.bin` | the data track of the CD image |
| `mame/roms/kotm2/`, `mame/roms/neogeo/` | the set and `sp-s2.sp1`, `sfix.sfix`, `sm1.sm1`, `000-lo.lo` for MAME |

## 3. Rebuild the P ROM (L0)

| Command | What it does |
|---|---|
| `make source` | trace, label, write `src/` (overwrites it) and loop until the image is identical (about 10 s) |
| `make check` | assemble, link, split into the two P ROMs and compare the SHA-1s |

Never edit `src/` by hand: names go in `symbols/*.csv`, tracer corrections in `tools/hints.txt`, one reason per line.

`symbols/data_layout.csv` says how each data table is read (bytes, words, signed numbers, lists, tile lists; format in `tools/layout.py`). The generator then
writes one record per line, with its number, and the meaning of the fields above the table.

The other ROMs and the other builds:

| Command | What it does |
|---|---|
| `make m1-source`, `make m1-check` | the same for the Z80 sound program, `m1/m1.asm` |
| `make gfx-source`, `make gfx-check` | graphics as PNG sheets in `build/gfx`, and back to the same ROMs |
| `make samples-source`, `make samples-check` | the same for the samples, in `build/samples` |
| `make builds-source` | regenerate `builds/` (older revision and prototype) from the names in `symbols/`: run it after `make source` |
| `make builds-check` | rebuild both and compare with the SHA-1 of the dumps |

## 4. Trace (L2 static)

| Command | What it does |
|---|---|
| `make stats` / `make missed` | counts behind the status table / code that ran in MAME but was not traced |
| `make doubtful` | numbers that could be addresses: 0 left to read |
| `make hidden` | what looks like a switch or a tool nobody reaches, in `build/hidden.md` |

- Dispatch is by tables of routine addresses whose base register is chosen by one or two `lea`; four tables hold pointers to other tables (`longtable2` hints).
- Long immediates such as `#$2000` are speeds, not addresses: only `movea.l #` counts as a code pointer in the trace. The text tasks store data addresses with `move.l #`: each one has an `address` hint.

## 5. MAME harness (L2 observed)

| Command | What it does |
|---|---|
| `tools/mame_coverage.sh NAME kotm2 BOT=1 SEED=1 LAST=4800` | traced run into `coverage/NAME.txt` (`MAME=/usr/games/mame`) |

- `tools/mame_blockcov.lua` gives the same result as the traced run about 40 times faster ([coverage](coverage/README.md)).
- `tools/mame_battle.lua` fights the battles to the end: battle, monster, seed, one or two players, with or without help.
- Animations, tiles and pictures: `ACTLOG=`, `TILELOG=`, `tools/mame_force_action.lua`, `tools/mame_picture_view.lua` ([list of the tools](tools/README.md)).

## 6. Maps for people

| Command | Output |
|---|---|
| `make rom-map` | [byte map of the program](docs/rom_map.png) |
| `make unused` | [the two sheets of unused graphics](docs/unreached/README.md), raw and in colour |
| `make unused-tiles`, `make unused-pictures`, `make unused-actions` | [what the game never shows](docs/unreached/README.md) |
| `make enemies`, `make scenery`, `make stage-scripts`, `make music`, `make dead-code` | the tables generated in `docs/` |
| `make compare-builds` | what the older revision and the prototype have different |

## 7. Neo Geo CD

`make ngcd-files` extracts the files of track 1 and `make spr-map` compares the sprite tiles with the cartridge. The program is not started.

## 8. Traps (each one cost time here)

- Runs of 52 to 64 `$FF` bytes are entries of tables, not free space.
- The code keeps zero displacements (`0(a0)` as a 16-bit offset). GNU as drops them unless the size is written: `(0.w,a0)`.
- Some byte immediates carry `$FF` in the unused high byte. GNU as writes `$00`, so these instructions stay `dc.w` with the instruction in a comment.

## 9. What not to publish

No ROM, no extracted CD file, no memory card image, no audio. Pictures in the docs are MAME frames at full 320x224, at most 3 side by side
(`tools/merge_shots.py`). Before every push:

| Command | What it does |
|---|---|
| `make consistency` | figures quoted in the docs, links, no SNK file tracked, fresh source |

## 10. Can the program be moved?

| Command | What it does |
|---|---|
| `make relocate-mame` | test build with every file moved by 16 bytes, as a MAME set in `build/reloc/roms/kotm2` |

`make relocate-mame` puts 16 bytes in front of every source file, so code and data all change place. Run it in MAME with
`-rompath "build/reloc/roms;mame/roms"` and the same inputs as the original: any address still written as a number shows up as a
broken picture or a different fight. Checked 2026-12-22 (`tools/mame_battle.lua`, same seeds): the pictures (one every 100 to 900 frames) and
the fight logs were identical in the 7 battles, the run to the ending, the attract mode, a two-player game, and the Japanese and Spanish versions.
Code that did not run (15 % of the instructions) is not covered by this test.

What it found: data tables of addresses (`symbols/pointers.csv`), addresses in immediates (`address` hints), and numbers that only
looked like addresses (`number` hints), such as part of the cartridge security code.
