# Animations the game never plays (retail program, 2026-12-22)

An animation is a pair (type, action) of a sprite block. `SpriteActionTables` (`$055358`) gives one table of picture numbers per type: 0 to 2 the
three monsters, 3 to 9 the bosses, $30 and more the buildings. `Sprite_SetAction` (`$006C9E`) reads it (C).

Three kinds of evidence are kept apart:

- **play**: seen in MAME without any RAM change;
- **helped**: the game asked for the animation by itself, but in a run with help: energy refill, power level, boss energy set to 1, battles skipped
  to reach a later one;
- **forced**: the action number itself was written in RAM, on the monster it belongs to and in its own battle where that worked. This shows what the
  picture looks like, not that the game can play it.

| | Count |
|---|---|
| animations asked for by the game in the runs | 1,743 (500 play, 1,243 helped), [list](actions_seen.csv) |
| animations with a frame that no run displayed | 74, [list](unused_actions.csv) |
| of which a building carried by a monster | 39 |
| others | 35 |

The runs (`tools/mame_battle.lua`): every battle with each monster, not cut short; all bosses beaten up to the ending with each monster; all special
moves at full power against each boss; versus game; two players; game over; attract mode; European and Japanese system ROM. An earlier count, made with
battles ended by the debug switch, was much too high: most of what looked unused does play in a full battle.

## The Statue of Liberty: finished but placed nowhere

![In the first city](../screens/statue_of_liberty.png)

*Top: the statue put in the list of the first city (emulated ROM patched), then its two pictures forced on a building: whole, and empty pedestal.
Bottom: three of the pictures in the set of Huge Frogger, forced on his sprite.*

- Element type 8 of `SceneryTypes` is the statue (sprite type $38). No list of any background uses type 8, in the cartridge, the prototype or the
  Neo Geo CD version (C).
- With the first element of the first city changed from type 9 to type 8 (`$04BA90`), the statue stands there (forced). It disappears and leaves its
  pedestal when the boss comes, but it can't be knocked down: its hit box is empty, so punches and walking go through it. Given a hit box, it explodes twice and leaves
  nothing (forced, right side of [this film](../screens/towers_statue.gif), `tools/collapse_gif.sh`).
- It is the only element with behaviour 6 (`$01DD90`): once a boss is on screen, it changes to the empty pedestal (C).
- Read in the code: when that happens it is also marked as hit, so the pedestal should explode at once and be gone.

### No frame of the collapse is missing (C)

Towers have rubble because their steps end with "fall" or "rubble". The statue has its own last step, $0D, which no other element uses: one more explosion, then everything is
removed. So the statue vanishes because the program says so. All the drawings that use its colours were looked for in the frame lists:

![Every drawing of the statue](statue_frames.png)

*Read from the ROM, size:frame.*

- eight drawings: whole, broken pedestal, two torn off and standing (71:9, 71:10), one lying (33:21), two halves of a swing (7:47, 33:15), and 11:33, whose tiles were replaced;
- none shows the statue breaking up. Nothing like it is in the tiles that no list uses, nor in the 2,094 tiles that only the CD has (by eye, I).

### What the other drawings are for: Huge Frogger fights with the statue

![Huge Frogger with the statue in his hand](../screens/frogger_statue.gif)

*Forced: his sprite and a second one with the statue, at the same place. The places in the hand come from the ROM, nothing was moved (`tools/mame_frogger_statue.lua`).*

The set of Huge Frogger, the boss of that city, holds nine animations of the statue without its pedestal and one of the whole statue ($40 to $44, $46 to $4A).
They are made to be shown over his own animations, with the same number of frames and the same speed (C):

| Statue | Huge Frogger | Frames x speed |
|---|---|---|
| $40 | $00 stands | 4 x 9 |
| $41 | $01 walks | 8 x 8 |
| $42 | $02 jumps | 2 x 5 |
| $48 | $18 strikes, never played either | 8 x 2 |
| $49, $4A | $2C, $2B turns round | 4 x 6 |

$43, $46 and $47 fit several of his animations. The gaps in the statue of $47 are where the hand would be (I). His strike $18 has the white arc of a blow,
and the statue $48 lies exactly under it: it was a club.
So the plan was: the boss comes, the statue is torn off its pedestal, and he fights with it. No code that starts this was found, in the cartridge or the prototype.

## Buildings carried by a monster (39): probably playable

A monster can pick up a building and throw it. The action is then $0C, $10 or $14 plus the number of the monster (code at `$0140A6` and `$0141BC`).
This was seen for many buildings but not for every pair of building and monster. The 39 left are the same code with another building, so they are not
unused (I).

## Not unused: Famardy swallows the monster (C, helped)

![Super Geon, Atomic Guy and Cyber Woo swallowed](../screens/famardy_swallow_three.png)

This is in the game and was listed here only because the first runs had shown it with Super Geon alone. It now played with the three monsters (Famardy $20, $3C and $3D, monster
$41). Help: the energy of the boss was kept at 20 and the one of the monster at 48; the boss chose the move by itself.

- It is behaviour $F7: he turns red, opens his mouth and throws a long arm. If it catches the monster, he pulls it in, shuts his mouth, and the program sets the energy to 0.
  In 9 catches out of 9 the monster lost a life with its 48 points of energy.
- The move is only in the sequences that open below 200 points of his 320 ([enemy_table.md](../enemy_table.md)). Above, he only has the twin $F8, which hurts little by little.

A second round of runs (50 more, with two players and with the bad ending) had played 16 animations that the first one had missed, this one included. Cyber Woo $28 and $61 and
Aqua Slug $2A played in the games with two players.

## The other animations not seen

![Forced on their own monster](../screens/unplayed_forced.png)

*Forced. Clawhead $24 and $2A, Aqua Slug $2A; Cyber Woo $28 and $61, Huge Frogger $18; Famardy $3C and $3D, Huge Frogger $0B. Those of Cyber Woo, Aqua Slug and Famardy
have played since.*

| Type | Actions | What is known |
|---|---|---|
| Clawhead | $24, $2A | $2A exists for the other bosses, where it plays; nothing found for $24 |
| Huge Frogger | $0B, $18, $19 | $18 is the strike with the statue (above); nothing found for the others |
| Beetle Master | $06, $11, $33 | $06 and $33 play for other bosses. Forced in his battle on the second try |
| small enemies and objects | $0C, $19, $1A, $1D, $23, $48 | not studied; some are asked for by code (`$021D22`, `$021DBA`) |
| panels | $29: $3C, $4F | "THE NEXT THING" in colour (its grey copy, $3D, is shown), a fireball |
| items | $2D: $0A, $40, $41 | $0A is the 1-up, seen in the earlier forced test |

These can still turn up in a situation that the runs did not reach. Only the statue and the pictures below are shown to be out of reach by the program itself.

## Pictures in no table

![Pictures in no table](unused/pictures_in_no_table.png)

The game only finds a picture through the tables above. 362 defined picture numbers are in none of them. Most repeat frames used elsewhere; the sheet shows
the frames that nothing else uses, drawn from the ROM: poses of Lavicus and Huge Frogger, red helicopters, an explosion in sequence, a wall of water.
Hidden tool 6 can show them, since it accepts any picture number.
