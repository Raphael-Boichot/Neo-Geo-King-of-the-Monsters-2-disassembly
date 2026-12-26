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
| animations asked for by the game in the runs | 1,741 (500 play, 1,241 helped), [list](actions_seen.csv) |
| animations with a frame that no run displayed | 76, [list](unused_actions.csv) |
| of which a building carried by a monster | 39 |
| others | 37 |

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
- The set of Huge Frogger, the boss of that city, holds nine more pictures of the statue, one with its pedestal and eight without, standing, tilted
  or lying (actions $40 to $4A). No code was found that asks for them.
- So the boss was probably meant to take the statue and use it (I).

## Buildings carried by a monster (39): probably playable

A monster can pick up a building and throw it. The action is then $0C, $10 or $14 plus the number of the monster (code at `$0140A6` and `$0141BC`).
This was seen for many buildings but not for every pair of building and monster. The 39 left are the same code with another building, so they are not
unused (I).

## Famardy swallows the monster (C, helped)

![Famardy swallows Super Geon](../screens/famardy_swallow.png)

A second round of runs (50 more, with two players and with the bad ending) played 16 animations that the first one had missed. The best one: the last boss opens its
mouth, closes it on the monster, and its hands stay out (Famardy $20, $3C and $3D, monster $41). Seen once, with Super Geon, in the last battle (boss energy set to 1); in another
run the mouth opened and Atomic Guy was not caught. Cyber Woo $28 and $61 and Aqua Slug $2A played in the games with two players.

## The other animations not seen

![Forced on their own monster](../screens/unplayed_forced.png)

*Forced. Clawhead $24 and $2A, Aqua Slug $2A; Cyber Woo $28 and $61, Huge Frogger $18; Famardy $3C and $3D, Huge Frogger $0B.*

| Type | Actions | What is known |
|---|---|---|
| Atomic Guy, Cyber Woo | $41 | player action $5C (`$015310`): Famardy swallows the monster. Seen with Super Geon only, see above |
| Clawhead | $24, $2A | $2A exists for the other bosses, where it plays; nothing found for $24 |
| Huge Frogger | $0B, $18, $19 | nothing found |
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
