# Intake of King of the Monsters 2 - The Next Thing

Written by `tools/intake.py`. SHA-1 of every input: `roms.sha1` (`make roms-check`). The dumps match the list of MAME (W).
The table is written by the tool; the rest was read by hand (2026-12-22). CD files: `ngcd/files.csv` (`make ngcd-files`).

## Cartridge (MAME `kotm2`)

| ROM | Size | SHA-1 |
|---|---|---|
| `039-p1.p1` | 512 KB | `b70fc6f72e16a66b6e144cc01370548e3398b8b8` |
| `039-p2.p2` | 512 KB | `6c85ff6ab334b1ca744f726f42dac211537e7315` |
| `039-s1.s1` | 128 KB | `7d4b92bd022708975b1470e8f24d1f5a712e1b94` |
| `039-m1.m1` | 128 KB | `15eb5ea10fecdbdbcfd06225ae6d88bb239592e7` |
| `039-v2.v2` | 2048 KB | `89bdb614b0c63d678962da52e2f596750d20828c` |
| `039-v4.v4` | 1024 KB | `58ac2fdd73c542eb8178cfc4adfa0e5940183283` |
| `039-c1.c1` | 2048 KB | `4fbc9d7cb37522ec298eefbe38c75a2d050fbb4a` |
| `039-c2.c2` | 2048 KB | `4d85f85948c3e6ed38b0b0ccda79de3ce026e2d9` |
| `039-c3.c3` | 512 KB | `f4abe2b52882b966412f3b503b8f2c8f49b57968` |
| `039-c4.c4` | 512 KB | `e3a34ff69081a8681b5ca895915892dcdccfa7aa` |

## The three builds (MAME `kotm2`, `kotm2a`, `kotm2p`)

| Build | Program | Rest |
|---|---|---|
| Retail (`kotm2`) | `039-p1.p1` + `039-p2.p2`, 512 KB each, words byte-swapped | S1 128 KB, M1 128 KB, V2 2 MB, V4 1 MB, C1/C2 2 MB, C3/C4 512 KB |
| Older revision (`kotm2a`) | its own P1, same P2 | same as retail (W, MAME) |
| Prototype (`kotm2p`) | byte-interleaved: `proto_039-p2.p2` holds the even bytes, `proto_039-p1.p1` the odd bytes (C) | samples identical once joined; no sprite tile that retail lacks (C); changes in the program: [prototype.md](prototype.md) |

- P1 is mapped at `$000000` and P2 at `$080000`: 1 MB in a row, no bank switch (no access to `$2FFFF0` in the traced code, C).
- P1 is used up to `$05CDA5`, P2 up to `$0FEDAF`, then `$FF`. The first palettes are read at `$080000` (C, `$00093E`).
- Header (C for the bytes, W for the field names): NGH `$0039`, backup RAM block at `$100000`, `$1000` bytes, eyecatcher drawn
  by the system ROM (tile bank `$B3`), soft DIPs Japan `$040000`, USA `$0401AC`, Europe `$040358`; entries USER
  `$000400`, PLAYER_START `$000A66`, DEMO_END `$000432` (a bare `rts`), COIN_SOUND `$000434`.
- `a5` holds `$108000` for the whole program (C), as in Sengoku 2.
- The main loop calls one routine per screen mode through `Main_ScreenModeTable` (`$0004D8`), indexed by `wScreenMode` (`$101006`) (C, `$0004BA`).
- Sound driver: "Ver 3.0 by MAKOTO", the text of the M1 ROM (C), as in Sengoku 2.
- C1 and C2 are cut in two around C3 and C4: tiles 0 to 16,383 and 32,768 to 49,151, with a hole at 24,576 to 32,767. Compared with MAME's `:cslot1:sprites` region (C).

## Neo Geo CD

Track 1 only, MODE1/2352, 8,036 sectors, volume dates 1994.

- `IPL.TXT` loads `039_P1.PRG` at `$000000` and `039_P2.PRG` at `$080000`. `039_P3.PRG` is not in that list; who loads it is not known yet (?).
- The `.PRG` files are in 68000 order. About 58 % of the 16-byte blocks of `039_P1.PRG` are found in the retail program: a reworked build, not a patch (C for the count).
- `039_S1.FIX` is `039-s1.s1` byte for byte (C).
- Every sprite tile of the cartridge is on the CD: `make spr-map` finds all the 38,387 distinct tiles of the C ROMs in the `.SPR` files. 2,094 tiles are on
  the CD only, in `039_C2.SPR` (1,027) and `039_C5.SPR` (1,067) (C; what they show was not looked at).
