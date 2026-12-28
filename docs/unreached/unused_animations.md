# Animations the game never plays (retail program, 2026-12-22)

An animation is a pair (type, action) of a sprite block. `Sprite_ActionTables` (`$055358`) gives one table of picture numbers per type: 0 to 2 the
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

*Top: the statue put in the list of the first city (emulated ROM patched), then its two pictures forced on a building: whole, and broken pedestal.
Bottom: three of the pictures in the set of Huge Frogger, forced on his sprite.*

- Element type 8 of `Scenery_Types` is the statue (sprite type $38). No list of any background uses type 8, in the cartridge, the prototype or the
  Neo Geo CD version (C).
- With the first element of the first city changed from type 9 to type 8 (`$04BA90`), the statue stands there (forced). It can't be knocked down: its hit box is empty, so
  punches and walking go through it.
- It is the only element with behaviour 6 (`$01DD90`): once a boss is on screen, it changes to the broken pedestal and is marked as hit (C).

### How it ends (C, forced)

| | Twin Towers | Statue |
|---|---|---|
| steps once hit (`Scenery_BuildingSteps`) | $08, $0A | $08, $0D; nothing else uses $0D |
| what they show | three explosions, the tower sinks in dust, fire, four blocks fly off | three explosions, one more, then nothing left |
| pictures of the blocks (actions $06, $07) | drawn for the two towers only | the empty picture |

Seen in MAME by marking the statue as hit, and by putting an idle stand-in for a boss: then the broken pedestal shows first, under the explosions, and is gone too.
Giving it a hit box and punching it ends the same way (`tools/collapse_gif.sh statue`).

No other drawing of its collapse was found. All the frames that use its colours:

![Every drawing of the statue](statue_frames.png)

*Read from the ROM, size:frame. 11:33 is not a picture: its tiles were replaced.*

Nothing like a collapse is in the tiles that no list uses, nor in the 2,094 tiles that only the CD has (by eye, I).

### Huge Frogger with the statue in his hand

![Huge Frogger with the statue](../screens/frogger_statue.gif)

*Forced: he was given a second sprite, once. The program does the rest. Other enemies removed, energy and timer put back (`tools/mame_frogger_statue.lua`).*

Read in the code and seen in MAME (C):

- the set of Huge Frogger, the boss of the first city, holds pictures of the statue without its pedestal ($40 to $43, $46 to $4A), and one of the whole statue ($44);
- a boss can have a second sprite. `Boss_SetPicture` gives it the picture that `Boss_PartPictures` (`$03B514`) lists for the picture of the body. For Huge Frogger, these are
  the pictures of the statue, or the empty picture $45:

| Huge Frogger | Statue |
|---|---|
| $00 stands, $01 walks, $02 and $03 jumps and lands | $40, $41, $42, $43 |
| $18, $19: two blows that never played | $48, $47 |
| $2B, $2C turns round | $49, $4A |
| $2F | $46 |

- `Enemy_StartEntry` (`$01C0F8`) makes this second sprite for Aqua Slug, Beetle Master and Lavicus, not for Huge Frogger. No other code that makes it for him was found, so the
  statue never shows. The table is the same in the prototype;
- with a second sprite, he carries the statue when he stands, walks, jumps and turns, and it is gone during his other moves, as the table says.

Not known: why it was left out, and how he was to get the statue. That he was to take it from the pedestal when he arrives, and to strike with it, is a guess from the
pictures and from behaviour 6 (I).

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
| Huge Frogger | $0B, $18, $19 | $18 and $19 have a picture of the statue that goes with them (above); nothing found for $0B |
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
