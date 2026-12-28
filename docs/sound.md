# Sound: the driver, the codes and what the game never plays

Tags: C read in the code or seen in MAME, I inferred. Measured on 2026-12-22 with `tools/mame_sound_test.lua`: the game's own sound writes were
blocked and each code was sent alone after a reset (`$07`), while every write to the sound chip was logged. The reset does not stop looping effects,
so the effects were played twice in different orders and only the samples common to both runs were kept. Full list:
[sound_commands.csv](sound_commands.csv).

## Never played

- **No hidden tune (C):** every byte of the music area is read by a tune that the game can start ([music.md](music.md#is-there-hidden-music)). Tune `$28`, 52 seconds long, is
  never requested by the 68000 program, but tune `$27` starts it when it ends (seen in MAME). `$27` is requested at `$00FC80`, for the last of the seven scenes of `tbl_00F02E`.
- **66 of the 101 FM instruments (C)** are in no tune.
- **Three samples (C):** `$16D0-$16FF` (1.3 s), `$25E2-$25FF` (0.8 s) and `$2704-$2719` (0.6 s), in units of 256 bytes of the V ROMs.
  They decode as normal ADPCM-A sounds and lie between used samples. No code plays them, and they are in no note of any tune (all the music was decoded). Two still have a record in
  the driver (`EffectBank18`, numbers `$B3` and `$15`) that the driver refuses from the 68000. The third has none.
- **34 effect codes (C)** are accepted by the driver but not requested by the game. They bring nothing new: 31 repeat samples used elsewhere, with another side,
  volume or priority, and `$F7` to `$F9` are 0.03 s blanks.
- **20 test records (I):** numbers `$B4` to `$C7` of `EffectBank18` cut the sample ROM in blocks of 128 KB, as if to listen to it from end to end.
  No code reaches them (C).

How "no request" was decided: every immediate value and every table that feeds `Sound_Request` was read, and the codes sent were logged in
21 runs (7 battles with 3 monsters, fought with help). A code computed in a way not understood would escape this.

## The 68000 side (C)

`Sound_Request` (`$00B0D6`) puts `wSoundCode` in a queue, high byte first when it is not 0. `Sound_SendNext` (`$00B118`) sends one byte per VBlank to `$320000`.

## The Z80 driver (C)

`039-m1.m1` starts with `Ver 3.0 by MAKOTO.04/03/10`, as in Sengoku 2. [m1/m1.asm](../m1/m1.asm) rebuilds it byte for byte (`make m1-source`, `make m1-check`);
the music data from `$6A37` on are read from your own dump. The kind of each code comes from `CommandKinds` (`$6836`):

| Codes | What they do |
|---|---|
| `$00` to `$1B` | system: stop, fade, restart, two-byte codes |
| `$20` to `$49` | music, 35 codes (`$20` is silence); address in `MusicTable` (`$40D4`) |
| `$5F` | the jingle of the NEO-GEO logo, played for code `$02`, which the system ROM sends for its logo screen (W, SP-S2 BIOS disassembly, `$C1802E`): genuine, not a hidden tune |
| `$60` to `$6B`, `$7F` | 13 SSG effects |
| `$C0` to `$F9` | 57 ADPCM-A effects |
| `$18` then `$20` to `$59` | 58 ADPCM-A effects, `EffectBank18` (`$5411`) |
| `$1A` then `$11` to `$8B` | 123 ADPCM-A effects, `EffectBank1A` (`$5CE0`) |
| `$14`, `$15` then a number | stops that effect of bank `$18`, `$1A` |
| `$0A` then a speed | fade out |

Codes `$19` and `$1B` play long ADPCM-B voices in other games. Their lists are empty here, so the "PCM B 19" mode of the
[hidden sound test](undocumented.md) can play nothing.

## Music by place

From the tables at `$004C0E` (stage), `$004C16` (boss) and `$004C1E` (boss in the hide-out) (C):

| Background | Stage | Boss |
|---|---|---|
| 0 American city | `$21` | `$22` Huge Frogger |
| 1 sea bed | `$44` | `$45` Aqua Slug |
| 2 French city | `$32` | `$33` Eifflelyte |
| 3 Grand Canyon | `$41` | `$40` Clawhead |
| 4 desert | `$30` | `$31` Beetle Master |
| 5 lava zone | `$46` | `$46` Lavicus |
| 6 hide-out | `$38` | `$35` Famardy, the others keep their own |
| 7 versus game | `$36` | `$36` |

Also seen: `$25` title, `$34` monster select, `$42`, `$43` and `$47` around the battles and the bonus rounds.

## The table

[sound_commands.csv](sound_commands.csv), one row per code. `requested`: `seen` = sent during the 21 runs, `in the code` = a request was read but not seen,
`none` = no request found. `length_s`: for music, time of the last note (`loops` = still playing after 4.5 minutes); for effects, length of the sample at
18.5 kHz. `samples`: ADPCM-A, start and end in units of 256 bytes.

## The music data

Format, commands, memory of the player and the check against MAME: [music.md](music.md). The 35 tunes with their length, loop and channels: [music_table.md](music_table.md).

## Not done

Names of the effects by ear, the data of the SSG effects, and the CD version of the driver.
