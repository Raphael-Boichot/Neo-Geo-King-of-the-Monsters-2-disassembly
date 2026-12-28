# Objects and sprites

Players, enemies, scenery and effects are objects of $80 bytes; each picture they show is a sprite block of $80 bytes. Both come from pools
(`Obj_PoolTable`, `Sprite_PoolTable`); the first byte is not zero when a block is in use. Tags: C read in the code (the lines marked with "MAME"
were also checked while the game ran), I inferred. How the pictures reach the screen: [drawing.md](drawing.md).

| Object pool | Address | Count | | Sprite pool | Address | Count |
|---|---|---|---|---|---|---|
| 0 player 1 and its double | `$1013DA` | 2 | | 0 | `$102DE4` | 8 |
| 1 player 2 and its double | `$1014DA` | 2 | | 1 | `$1031E4` | 8 |
| 2 enemies, bosses, shots, items | `$1015DA` | 16 | | 2 | `$1035E4` | 32 |
| 3 scenery | `$101DDA` | 16 | | 3 | `$1045E4` | 32 |
| 4 to 7 effects | `$1025DA` | 16 | | 4 to 7 | `$1055E4` | 32 |

## Objects: fields of all kinds (C)

| Field | Meaning |
|---|---|
| +$01 | side: bit 0 player 1, 1 player 2, 2 enemy, 3 boss, 4 scenery |
| +$02 | type inside the side; for the sprites it is the number of the table of pictures |
| +$03 | added to the palette number |
| +$04 | action (players), effect number (effects) |
| +$0A, +$0E, +$12 | x, y, height; words with a fraction word after them. y and height go up |
| +$16, +$1A, +$1E | speeds of the three |
| +$22 | what happened to its sprites: bit 0 has hit, 1 was hit, 2 holds, 3 is held, 4 hit with a boss, 6 touched, 7 off the screen |
| +$23 | $FF looks to the right |
| +$24, +$25 | angle (256 steps) and speed, used by `Obj_SetVelocity` |
| +$26, +$27 | the action has just been chosen ($FF) or its next step ($0F); step number |
| +$28 to +$2F | up to 8 numbers: steps of the action, or sequence of behaviours |
| +$30 to +$37 | index of up to 8 sprite blocks, $FF = none |
| +$38 | the other object: last one hit, or target of a boss |
| +$3C | energy |
| +$3F | low half: cannot be grappled; high half: cannot be hit |
| +$6A to +$7F | variables of the current action or behaviour; each one uses them its own way |

## Players (C)

| Field | Meaning |
|---|---|
| +$08 | power level, 0 to 2 |
| +$3E | a grapple has just started, no result yet |
| +$50, +$51 | blows with A in a row (after three, A gives action $0B instead of $0A), frames left to press again |
| +$52, +$53 | the same for B (action $0D instead of $0C) |
| +$54 | frames a special move button has been held, up to 8, then action 4 |
| +$55 | frames before it can be grappled again (16 after a grapple) |
| +$57 | frames of invincibility left; the player blinks |
| +$58 | frames left with the **joystick turned round** (up is down, left is right): 600 after some blows of Lavicus and Famardy (I for who) |
| +$5A | frames left with other colours, slower in some actions: 240 after some shots and a hold of Beetle Master |
| +$5C | frames before lava takes the next point: 240 (MAME) |
| +$5E | frames left of the 1P or 2P sign over the head |
| +$60 | carried by the vertical scroll, actions $2F and $30 |
| +$61, +$62, +$63, +$64 | grapple: advantage, role (0 holds, $FF is held), times won, times lost in a row ([grapples](grapples.md)) |
| +$6C | the other object of the pair: the double of the monster (I) |

## Enemies and bosses (C)

| Field | Meaning |
|---|---|
| +$40, +$42 | boss: picture, picture to put back after turning round |
| +$44 | number of the running sequence (`Behaviour_Sequences`) |
| +$46, +$5A | set of moves; second set, used by the head of Eifflelyte and by Famardy (+$5A is the item for the others) |
| +$48 | boss: set of answers to what the player does (`Boss_Reactions`) |
| +$4A | way-in script (`Enemy_EntryScripts`) |
| +$4C | $FF until the way in is over: not in the way of the camera, cannot be hit |
| +$4D, +$50 | ask for the next sequence, for the next behaviour of the sequence |
| +$4E | boss: already answering |
| +$4F | place in the sequence |
| +$51, +$52 | the behaviour has just changed (its set-up runs); behaviour number |
| +$53 | the boss does not answer during this behaviour |
| +$56 | frames to stay down after a hit |
| +$58 | Beetle Master has already split |
| +$59 | second form: head of Eifflelyte, Famardy in parts |
| +$5E, +$6F | Eifflelyte: head already doubled; steps of growth left |
| +$64 | frames out of the screen: an enemy is removed after 300 |
| +$66, +$67, +$68, +$69 | hit to be dealt with, type of the attacker, kind of hit, attacker of a hit of kind 8 |
| +$6A, +$6C, +$70 | boss: frames since it came, answers looked for, frames between two of them |
| +$6E | boss: window of its moves, from the energy |
| +$74 | frames to wait before the behaviour goes on |
| +$79 | boss: $FE while it turns round |

The table at `$03DADA` was named "hit reactions" in the first notes. It holds the 41 **ways in** (`Entry_00_Init` to `Entry_28_Run`): how a boss or an
enemy arrives. The behaviours after a hit are normal behaviours, from `Enemy_HitReactions` and `Boss_HitReactions`.

## Scenery (C)

| Field | Meaning |
|---|---|
| +$46, +$4A | behaviour script, set-up script |
| +$4C, +$4D, +$4F to +$52 | as for the enemies, for the set-up then the behaviours |
| +$6E | item it holds |
| +$78, +$7A, +$7C | type, x and y of its list, to put it back when it leaves the screen |

## Sprite blocks (C)

| Field | Meaning |
|---|---|
| +$01, +$02, +$7C | side and type of the owner, address of the owner |
| +$03 | frames of tiles still to write: 2, one for each bank of hardware sprites |
| +$04, +$08 | picture asked for, table of pictures of the type |
| +$06, +$07, +$48 | width - 1, height - 1, height, in tiles |
| +$0C, +$0E, +$10 | frame number, frames since it is shown, duration |
| +$12 | first hardware sprite, $FFFF when it is not drawn |
| +$14, +$18 | bytes of one frame in the tile list, address of the lists |
| +$16 | flags of the frame: bit 15 mirrored, 14 last frame then again, 13 attack box, 12 last frame then stop; low 12 bits frame number |
| +$1C, +$20, +$24 | x, y, height |
| +$28, +$2A | horizontal and vertical zoom, $FF full size, never under $0F |
| +$2C to +$32 | origin of the picture, then with the offset of the frame |
| +$34, +$38, +$3C | speeds, for the pieces that fly |
| +$44 | added to the palette |
| +$46 | added to the depth |
| +$49 | bit 0: palette 0 for one frame (white flash), 1: not shown this frame, 7: not cut by the ground |
| +$4A | mirrored |
| +$4B | what it can touch: bit 0 players, 1 enemies, 2 bosses, 3 scenery, 4 whole screen, 5 cannot be damaged, 6 can grapple, 7 nothing |
| +$4C | results, same bits as object +$22 |
| +$4D | a new picture was asked for |
| +$4E to +$58, +$5A to +$64 | attack box, body box: x, y and height, two words each |
| +$66, +$67, +$68 | last zooms and side, to see a change |
| +$76, +$77 | player that pushes on it, number of frames |
