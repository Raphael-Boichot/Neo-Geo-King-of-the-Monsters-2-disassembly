# How to rebuild and trace

The full guide, with the MAME traps, is the
[Sengoku 2 one](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/HOW_TO_DISASSEMBLE.md).
This page lists what is specific here.

```sh
sudo apt-get install -y binutils-m68k-linux-gnu mame python3-pil python3-numpy z80asm
pip install capstone
```

| Where | What |
|---|---|
| `roms/mvs/` | the MAME `kotm2` set unzipped, with `kotm2a/` and `kotm2p/` as sub-folders |
| `roms/ngcd/track01.bin` | the data track of the CD image |
| `mame/roms/kotm2/`, `mame/roms/neogeo/` | the set and `sp-s2.sp1`, `sfix.sfix`, `sm1.sm1`, `000-lo.lo` for MAME |

| Command | What it does |
|---|---|
| `make source` | trace, label, write `src/` (overwrites it) and loop until the image is identical (about 10 s) |
| `make check` | assemble, link, split into the two P ROMs and compare the SHA-1s |
| `make gfx-source`, `make gfx-check` | graphics as PNG sheets in `build/gfx`, and back to the same ROMs |
| `make samples-source`, `make samples-check` | the same for the samples, in `build/samples` |
| `make m1-source`, `make m1-check` | the same for the Z80 sound program, `m1/m1.asm` |
| `make stats` / `make missed` | counts behind the status table / code that ran in MAME but was not traced |
| `tools/mame_coverage.sh NAME kotm2 BOT=1 SEED=1 LAST=4800` | traced run into `coverage/NAME.txt` (`MAME=/usr/games/mame`) |
| `make consistency` | figures quoted in the docs, links, no SNK file tracked, fresh source |

Never edit `src/` by hand: names go in `symbols/*.csv`, tracer corrections in `tools/hints.txt`, one reason per line.

## Specific to this game

- Dispatch is by tables of routine addresses whose base register is chosen by one or two `lea`; four tables hold pointers to other tables (`longtable2` hints).
- Long immediates such as `#$2000` are speeds, not addresses: only `movea.l #` counts as a code pointer.
- The code keeps zero displacements (`0(a0)` as a 16-bit offset). GNU as drops them unless the size is written: `(0.w,a0)`.
- Some byte immediates carry `$FF` in the unused high byte. GNU as writes `$00`, so these instructions stay `dc.w` with the instruction in a comment.
