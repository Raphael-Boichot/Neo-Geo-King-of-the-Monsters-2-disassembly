# Objects and sprites (first notes, 2026-12-22)

Objects (players, enemies, shots) and sprite blocks are two sets of pools (C, `ObjPoolTable`, `SpritePoolTable`):

| Object pool | Address | Count | | Sprite pool | Address | Count |
|---|---|---|---|---|---|---|
| 0 | `$1013DA` (player 1) | 2 | | 0 | `$102DE4` | 8 |
| 1 | `$1014DA` (player 2) | 2 | | 1 | `$1031E4` | 8 |
| 2 | `$1015DA` | 16 | | 2 | `$1035E4` | 32 |
| 3 | `$101DDA` | 16 | | 3 | `$1045E4` | 32 |
| 4 to 7 | `$1025DA` | 16 | | 4 to 7 | `$1055E4` | 32 |

Both kinds are $80 bytes; the first byte is not zero when the block is in use.

| Object field | Meaning |
|---|---|
| +$01 / +$02 | side (1 player 1) / type (I) |
| +$04 | action (players) or state |
| +$08 | power level of a player, 0 to 2 |
| +$0A, +$0E, +$12 | x, y, height (16.16) |
| +$16, +$1A, +$1E | speeds (16.16) |
| +$03 | added to the palette number (players) |
| +$23 | $FF looks to the right (players, C) |
| +$24, +$25 | angle, speed used by `Obj_SetVelocity` |
| +$30 to +$37 | index of up to 8 sprite blocks, $FF = none |
| +$26 | not 0: the action has just been chosen, its set-up routine runs (C) |
| +$27 | step inside the action or behaviour |
| +$3C | energy |
| +$3F, +$57 | cannot be hit; frames left of it (players, C) |

| Sprite field | Meaning |
|---|---|
| +$1C, +$20, +$24 | x, y, height copied from the object |
| +$7C | address of the owner object |
