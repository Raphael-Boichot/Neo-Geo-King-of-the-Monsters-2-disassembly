# Tunes of the sound ROM

Written by `tools/music.py` (`make music`) from the M1 ROM; the format is explained in [music.md](music.md). No note is copied here.

"Asked by" says who requests the tune: `seen` = seen in a MAME run, `in the code` = found in the 68000 program.
The length is that of one pass, and "loops to" is the time where the tune starts again. Notes count one pass, tied notes left out.

| Code | Address | Asked by | Length | Ends with | Channels | FM notes | Drum hits | ADPCM-B notes | Instruments | Samples |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|
| `$20` | `$06A37` | seen | 0 s | silence | none | 0 | 0 | 0 | 0 | 0 |
| `$21` | `$06AC1` | seen | 113.4 s | loops to 0.1 s | FM 4, A 3, B | 1355 | 1462 | 497 | 3 | 23 |
| `$22` | `$07470` | seen | 74.3 s | loops to 7.6 s | FM 4, A 3, B | 1188 | 701 | 86 | 3 | 31 |
| `$23` | `$07C21` | in the code | 9.4 s | end of tune | FM 4, A 6, B | 256 | 26 | 3 | 2 | 6 |
| `$24` | `$07DDA` | in the code | 43.2 s | end of tune | FM 4, A 3, B | 417 | 403 | 160 | 4 | 11 |
| `$25` | `$08303` | seen | 7.5 s | loops to 1.0 s | FM 4, A 3, B | 38 | 75 | 28 | 2 | 7 |
| `$26` | `$10000` | in the code | 15.8 s | end of tune | FM 4, A 6, B | 336 | 80 | 13 | 2 | 13 |
| `$27` | `$10311` | in the code | 13.8 s | starts tune `$28` | FM 4, A 6, B | 32 | 102 | 11 | 2 | 12 |
| `$28` | `$10523` | by tune $27 | 52.9 s | end of tune | FM 4, A 6, B | 556 | 869 | 51 | 3 | 23 |
| `$2A` | `$1348E` | in the code | 10.6 s | loops to 1.4 s | FM 4, A 5, B | 208 | 97 | 9 | 2 | 12 |
| `$2B` | `$1372F` | in the code | 8.0 s | end of tune | A 3 | 0 | 14 | 0 | 0 | 3 |
| `$2C` | `$10C81` | in the code | 11.7 s | end of tune | A 3 | 0 | 3 | 0 | 0 | 1 |
| `$2D` | `$10D95` | in the code | 14.9 s | end of tune | A 4 | 0 | 52 | 0 | 0 | 2 |
| `$2E` | `$10F35` | in the code | 17.3 s | end of tune | A 6 | 0 | 11 | 0 | 0 | 1 |
| `$2F` | `$08518` | seen | 12.0 s | end of tune | A 6, B | 0 | 24 | 3 | 0 | 5 |
| `$30` | `$08676` | seen | 40.5 s | loops to 3.4 s | FM 4, A 3, B | 907 | 333 | 52 | 5 | 10 |
| `$31` | `$08E20` | seen | 51.0 s | loops to 3.9 s | FM 4, A 3, B | 1118 | 658 | 29 | 4 | 6 |
| `$32` | `$093A0` | seen | 43.2 s | loops to 3.9 s | FM 4, A 3, B | 849 | 669 | 39 | 5 | 14 |
| `$33` | `$09C93` | seen | 44.4 s | loops to 4.0 s | FM 4, A 3, B | 558 | 364 | 57 | 5 | 15 |
| `$34` | `$0A40A` | seen | 10.6 s | loops to 5.3 s | FM 4, A 3, B | 338 | 104 | 9 | 4 | 7 |
| `$35` | `$1103D` | in the code | 73.8 s | loops to 3.2 s | FM 4, A 3, B | 284 | 1168 | 89 | 5 | 18 |
| `$36` | `$115FF` | in the code | 57.4 s | loops to 3.4 s | FM 4, A 3, B | 940 | 718 | 348 | 3 | 8 |
| `$37` | `$0A6FF` | seen | 4.8 s | end of tune | FM 4, A 6, B | 28 | 32 | 6 | 3 | 10 |
| `$38` | `$0A8F5` | seen | 10.0 s | loops to 3.3 s | FM 4, A 3, B | 64 | 64 | 6 | 3 | 5 |
| `$39` | `$0AAD9` | in the code | 3.3 s | end of tune | FM 4, A 6, B | 32 | 48 | 9 | 2 | 5 |
| `$40` | `$0B39A` | seen | 55.5 s | loops to 8.3 s | FM 4, A 3, B | 271 | 866 | 89 | 3 | 15 |
| `$41` | `$0BBD1` | seen | 90.5 s | loops to 15.3 s | FM 4, A 3, B | 687 | 1195 | 122 | 2 | 15 |
| `$42` | `$0DDB6` | seen | 8.9 s | end of tune | FM 4, A 3, B | 59 | 45 | 18 | 2 | 4 |
| `$43` | `$0E059` | seen | 5.9 s | end of tune | FM 4, A 2, B | 83 | 20 | 23 | 2 | 3 |
| `$44` | `$0C891` | seen | 124.9 s | loops to 25.4 s | FM 4, A 3, B | 1431 | 1747 | 70 | 6 | 17 |
| `$45` | `$0D3CB` | seen | 107.2 s | loops to 0.0 s | FM 4, A 3, B | 770 | 1611 | 94 | 3 | 18 |
| `$46` | `$0AC94` | seen | 40.1 s | loops to 1.6 s | FM 4, A 3, B | 486 | 543 | 77 | 4 | 23 |
| `$47` | `$0E329` | seen | 25.3 s | loops to 1.7 s | FM 4, A 3, B | 394 | 375 | 97 | 2 | 5 |
| `$48` | `$1307E` | in the code | 10.9 s | end of tune | FM 4, A 6, B | 149 | 221 | 12 | 3 | 18 |
| `$49` | `$0DBCC` | in the code | 9.8 s | loops to 0.3 s | FM 4, A 3, B | 124 | 68 | 4 | 2 | 9 |
| `$5F` | `$0EE0A` | driver only | 7.1 s | end of tune | FM 4 | 144 | 0 | 0 | 2 | 0 |

## Bytes that no tune reads

The tunes read 48,502 different bytes from `$6A37`. The rest of the ROM is:

- 63 endings of 4 bytes (a rest and "end of tune") behind a jump, that the player never reaches
- `$0F0A3-$0FEDD`: empty ($00)
- `$0FEDE-$0FEF2`: the text `ABCDEFGHOJKLMNOPQRSTU`
- `$0FEF3-$0FFFF`: empty ($FF)
- `$13806-$1FFFF`: empty ($FF)
