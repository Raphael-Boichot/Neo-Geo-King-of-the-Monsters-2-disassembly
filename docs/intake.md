# Intake (Stage 0, 2026-12-22)

SHA-1 of every input: `roms.sha1` (`make roms-check`); CD files: `ngcd/files.csv` (`make ngcd-files`).
The cartridge checksums match MAME's `hash/neogeo.xml` (W).

## MVS cartridge (MAME `kotm2`, `kotm2a`, `kotm2p`)

| Build | Program | Rest |
|---|---|---|
| Retail (`kotm2`) | `039-p1.p1` + `039-p2.p2`, 512 KB each, words byte-swapped | S1 128 KB, M1 128 KB, V2 2 MB, V4 1 MB, C1/C2 2 MB, C3/C4 512 KB |
| Older revision (`kotm2a`) | its own P1, same P2 | same as retail (W, MAME) |
| Prototype (`kotm2p`) | byte-interleaved: `proto_039-p2.p2` holds the even bytes, `proto_039-p1.p1` the odd bytes (C) | samples identical once joined; no sprite tile that retail lacks (C); changes in the program: [prototype.md](prototype.md) |

- P1 is mapped at `$000000` and P2 at `$080000`: 1 MB in a row, no bank switch (no access to `$2FFFF0` in the traced code, C).
- P1 is used up to `$05CDA5`, then `$FF`. The first palettes are read at `$080000` (C, `$00093E`).
- Header (C for the bytes, W for the field names): NGH `$0039`, backup RAM block at `$100000`, `$1000` bytes, eyecatcher drawn
  by the system ROM (tile bank `$B3`), soft DIPs Japan `$040000`, USA `$0401AC`, Europe `$040358`; entries USER
  `$000400`, PLAYER_START `$000A66`, DEMO_END `$000432` (a bare `rts`), COIN_SOUND `$000434`.
- `a5` holds `$108000` for the whole program (C), as in Sengoku 2.
- The main loop calls one routine per screen mode through `ScreenModeTable` (`$0004D8`), indexed by `wScreenMode` (`$101006`) (C, `$0004BA`).

## Neo Geo CD

Track 1 only, MODE1/2352, 8,036 sectors, volume dates 1994.

- `IPL.TXT` loads `039_P1.PRG` at `$000000` and `039_P2.PRG` at `$080000`. `039_P3.PRG` is not in that list; who loads it is not known yet (?).
- The `.PRG` files are in 68000 order. About 58 % of the 16-byte blocks of `039_P1.PRG` are found in the retail program: a reworked build, not a patch (C for the count).
- `039_S1.FIX` is `039-s1.s1` byte for byte (C).
- Every sprite tile of the cartridge is on the CD: `make spr-map` finds all the 38,387 distinct tiles of the C ROMs in the `.SPR` files. 2,094 tiles are on
  the CD only, in `039_C2.SPR` (1,027) and `039_C5.SPR` (1,067) (C; what they show was not looked at).
