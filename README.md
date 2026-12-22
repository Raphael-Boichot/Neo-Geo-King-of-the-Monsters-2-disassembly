# Neo-Geo-King-of-the-Monsters-2-disassembly
Disassembly of King of the Monsters 2 Neo Geo game, AES/MVS and NGCD versions, work in progress.

Everything below is machine generated. The layout, tools and method are those of the
[Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly); the plan is in
[ROADMAP.md](ROADMAP.md), the practical guide in [HOW_TO_DISASSEMBLE.md](HOW_TO_DISASSEMBLE.md), what the
dumps are in [docs/intake.md](docs/intake.md).

## Status

| Level | Retail P ROMs (`039-p1.p1`, `039-p2.p2`) | Older revision, prototype | M1, S1, C, V ROMs | NGCD |
|---|---|---|---|---|
| L0 identical rebuild | done: `make check` gives both SHA-1s | not started | not started | not started (files extracted) |
| L1 every byte typed | partial: code, data, free split; data not typed by reader | not started | not started | not started |
| L2 trace + observed | partial: 0<!--f:unresolved--> unresolved jumps; 17,767<!--f:covered--> addresses run in 3<!--f:coverage_runs--> MAME runs (31.7<!--f:coverage_pct--> % of the traced instructions) | not started | not started | not started |
| L3 names | not started | not started | not started | not started |
| L4 RAM names applied | not started (BIOS RAM and registers only) | not started | not started | not started |
| L5 editable tree | not started (single `src/p1.s`) | not started | not started | not started |
| L6 understanding | not started | not started | not started | not started |

Every address that ran in MAME was already in the static trace made without the MAME logs (2026-12-22).

The retail program is 55,980<!--f:instructions--> instructions with 8,462<!--f:labels--> labels, all automatic for now.
Each byte is code (237,010<!--f:bytes_code-->), data (657,384<!--f:bytes_data-->) or free `$FF` fill
(154,182<!--f:bytes_free-->).

No ROM, CD file or extracted asset is in this repository: they are SNK's. Use your own dumps.

## Sources and thanks

- [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly) and
  [SP-S2 BIOS disassembly](https://github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly): tools, method, BIOS names.
- [NeoGeoDev wiki](https://wiki.neogeodev.org/): hardware registers, BIOS calls, cartridge header.
- [MAME](https://www.mamedev.org/): emulation, and the checksums the dumps were compared with.
