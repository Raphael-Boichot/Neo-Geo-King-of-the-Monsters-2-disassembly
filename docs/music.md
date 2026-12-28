# The format of the music

Tags: C read in the code or seen in MAME, I inferred. The player is `PlayMusic` and `Track_ReadByte` in [m1/m1.asm](../m1/m1.asm). The list of the tunes is in
[music_table.md](music_table.md) (`make music`). No note is stored in this repository; `python3 tools/music.py roms/mvs/039-m1.m1 --dump 21` prints a tune from your dump.

**How it was checked (C):** all 35 tunes and the tune `$5F` (jingle of the NEO-GEO logo, asked for by the system ROM) can be walked to their end without one byte that the format does not explain. The tunes `$20` to `$49` were
then played in MAME for 25 seconds each, alone after a reset: 14,480 of the 14,493 notes that the sound chip received fall at the computed time (within 0.03 s), and 6,172 of
6,175 drum samples are the computed ones. 9 of the 13 misses are one leftover note of the reset on FM channel 4; the other 4 (tune `$2B`) are not explained. After a change of tempo the times were not compared.

## Is there hidden music?

**No (C).** Every byte from `$6A37` to the end of the ROM is read by a tune, except short endings behind a jump and empty areas ([list](music_table.md#bytes-that-no-tune-reads)).
There is no tune missing from the table and no leftover pattern. What is unused:

- A **leftover text, `ABCDEFGHOJKLMNOPQRSTU`** (with an O for the I), at `$FEDE` of the ROM, followed by `$FF`. The Z80 cannot read it: its RAM is at that address.
  It looks like a developer's test of the memory (I).
- **66 of the 101 FM instruments** (`FmPatches`, `$2C50`) are in no tune. The set was probably shared between games of the same driver (I).
- **29 of the 42 commands** below are in no tune. Some serve the SSG effects and the ADPCM-A sequences, which are written in the same language and were
  not counted. One of the unused commands stops the sound processor.
- Tune `$28` is not unused: the program never asks for it, but tune `$27` starts it when it ends.

## A tune

`MusicTable` (`$40D4`) gives the address for code `$20` + n. `MusicBanks` (`$2C10`) says which half of the ROM is behind `$8000-$FFFF`: 0 for file offsets `$8000-$FFFF`,
1 for `$10000-$17FFF`. The header has 49 bytes:

| Offset | Meaning |
|---:|---|
| 0 | not read |
| 1 to 22 | addresses of the 11 tracks, low byte first: FM 1 to 4, ADPCM-A 1 to 6 (drums and short samples), ADPCM-B (one sample played at different pitches) |
| 23 | tempo: timer B of the YM2610. One tick lasts (256 - tempo) x 0.288 ms |
| 24, 26 | levels of ADPCM-B and FM (kept at `$FABF` and `$FAC5`) (I for which is which) |
| 25 | level of ADPCM-A (register `$101`) |
| 27, 29 ... 47 | one byte per track: bit 0 = the track is used |

## A track

| First byte | Meaning |
|---|---|
| `$01` to `$30` | a note: the byte is its length in ticks; `$00` puts a longer length in the next byte. Then two bytes, volume and note |
| `$31` to `$5F` | a command |
| `$60` to `$7F` | never used |
| `$80` and up | instrument number + `$80`, then up to three bytes from `$80`: volume, detune, fine tuning |

Volume byte: bits 0 to 5 are the volume, bit 6 makes a rest, bit 7 starts a new note (when it is 0 the note before goes on). Note byte: octave in the high half and
semitone in the low half for FM and ADPCM-B; number of a sample in `EffectBank18` for ADPCM-A.

## The commands

`MusicOpcodeTable` (`$2510`), byte - `$30`. "Uses" counts the places in the data of the tunes.

| Byte | Bytes after it | What it does | Uses |
|---|---:|---|---:|
| `$31` | 1 | start of a passage played n times | 481 |
| `$32` | 1 | same | 0 |
| `$33` | 1 | tempo | 15 |
| `$34` | 0 | end of the passage | 481 |
| `$35` | 2 | play the passage at this address | 234 |
| `$36` | 0 | back from it | 130 |
| `$37` | 2 | timer A of the chip | 0 |
| `$38` | 0 | end of a passage started with `$32` | 0 |
| `$39` | 2 | jump to this address (how most tunes loop) | 146 |
| `$3A` | 1 | transpose | 0 |
| `$3B` | 1 | play an effect of `EffectBank18` | 0 |
| `$3D` | 1 | row of `GateTable`: how early notes are cut | 0 |
| `$3F` | 1 | fade out | 0 |
| `$40` | 0 | end of the tune | 125 |
| `$41` | 0 | stop the Z80 (`di`, `halt`): the sound is dead until a reset | 0 |
| `$42` | 0 | start the track again | 46 |
| `$43` | 1 | play a voice of `VoiceBank19` | 0 |
| `$44` | 1 | side: left, right or both | 786 |
| `$45` | 0 | clear `$FC41` | 0 |
| `$46` | 1 | sample used by the ADPCM-B notes | 210 |
| `$47` | 1 | start another tune | 12 |
| `$4B` | 8 | vibrato of ADPCM-B | 0 |
| `$4C` | 1 | switch it on for the music | 7 |
| `$4D` | 0 | clear the six effect blocks at `$FC0A` | 0 |
| `$4E` | 1 | FM vibrato (register `$22`) | 10 |
| `$4F` | 1 | switch of the track at `$FC3D` | 0 |
| `$50` | 2 | write a register of the chip | 0 |
| `$51` | 1 | mixer value of the SSG (`$FE1E`) | 0 |
| `$52` | 1 | switch the ADPCM-B vibrato on for the effects | 0 |
| `$53` | 3 | envelope of the SSG | 0 |
| `$54` | 1 | play an SSG effect | 0 |
| `$55` | 0 | end of an SSG effect | 0 |
| `$56` | 1 | volume of the instrument | 0 |
| `$57` | 5 | volume slide of ADPCM-B | 0 |
| `$58` | 1 | its mode | 0 |
| `$59` | 0 | stop ADPCM-B | 0 |
| `$5A` | 0 | end of an ADPCM-A sequence | 0 |
| `$5B` | 1 | switch the slide on for the music | 0 |
| `$5C` | 1 | same for the effects | 0 |
| `$5D` | 1 | same as `$52` | 0 |
| `$5E` | 1 | speed of the fade | 0 |
| `$5F` | 1 | pitch slide of an SSG track | 0 |

`$30`, `$3C`, `$3E`, `$48`, `$49` and `$4A` do nothing.

## Memory of the player

One block of 16 bytes per track: FM 1 to 4 at `$FCEC`, `$FCFC`, `$FD0C`, `$FD1C`, ADPCM-A 1 to 6 from `$FD2C`, ADPCM-B at `$FD8C`. The effects have their own blocks: SSG at
`$FD9C`, `$FDAC`, `$FDBC` (noise `$FDCC`), ADPCM-B at `$FDDC`, three ADPCM-A sequences from `$FDEC`.

| Offset | Meaning |
|---:|---|
| 0 | flags: bit 0 note on, bit 1 short note finished, bit 2 rest, bit 3 the note before goes on |
| 1 | side of the sound (bits 6 and 7), bit 0 = track used |
| 2, 3 | volume of the instrument, volume of the note |
| 4, 5 | ticks before the note is cut, ticks before the next byte |
| 6, 13 | semitone, octave; 13 is the sample number for ADPCM-A |
| 7 | transposition |
| 8 | mode |
| 9-10, 11-12 | address of the next byte, address of the first byte |
| 14, 15 | detune, fine tuning |

| Address | Meaning |
|---|---|
| `$F827` | 16 bytes per track: open repeats (count, address) |
| `$F957` | 16 bytes per track: return addresses of the calls |
| `$FACE` | FM volumes and timer values |
| `$FC83` | values of the ADPCM-B registers |
| `$FCDD` | 1 byte per track: row of `GateTable` |
| `$FE27` | a fade is running |
| `$FE2F` | tempo |
| `$FE3C` | number of the track being read (1 to 4, 8 to 13, 14) |
| `$FE3D`, `$FE3E` | code received |
