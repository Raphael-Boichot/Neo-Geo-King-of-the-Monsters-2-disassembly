# Prototype and older revision

The prototype (`kotm2p`) and the older revision (`kotm2a`) against the retail program (`kotm2`), compared on 2026-12-22.
Addresses are those of the retail program, with the prototype's in brackets. Tags: C read in the code or seen in MAME, I inferred.

Every changed line is in [builds/kotm2a/changes.diff](../builds/kotm2a/changes.diff) and [builds/kotm2p/changes.diff](../builds/kotm2p/changes.diff);
both programs have their own source, with the same names ([builds/](../builds/README.md)).

**In short:** the prototype is almost the final game. Its texts, sprites, samples and backgrounds are the same; only the code
and the stage data differ. In the final game the bosses of battles 1 to 4 get help less often, Eifflelyte's second form has half
the energy, and the hidden 1-ups need low energy.

## What is the same (C)

- `P2` (palettes, pictures, backgrounds) and every text string.
- The sprite tiles (same set, other chip layout) and the samples. The dump has no text tiles or sound program of its own: MAME uses the retail `S1` and `M1` (W).
- The grapple odds, the energy of the bosses and enemies, the hidden 1-up spots, the destructible elements and the points of the items.
- The attract mode: 66 pictures out of 66 are identical in MAME (one every 100 frames).
- No text, picture or element was found that only the prototype has.

## What the player can notice

| Change | Prototype | Older revision and retail | Tag |
|---|---|---|---|
| First group of enemies sent during the boss, battles 1 and 3 | after 900 frames (15 s) | 1800 (30 s) | C, seen in MAME |
| Same, battles 2 and 4 | 1200 (20 s) | 2100 (35 s) | C for the data |
| Next groups, battles 1 to 4 | mostly every 1200 or 1500 frames | 2100 or 2400 instead | C, seen in MAME for battles 1 and 3 |
| Energy of Eifflelyte's second form (`$02856E` [`$028250`]) | 64, half of the first | 32, a quarter | C, seen in MAME |
| Hidden 1-up (`$015DD2` [`$015BA0`]) | at any energy | with 24 energy or less | C, seen in MAME (forced) |
| Item dropped by seven kinds of enemies | see below | see below | C for the data |
| Struggle of the player at `$01526C` | no time limit | ends after 80 frames | C for the code, I for the meaning |
| Joining and continuing | tests only the player's object | also the BIOS state of each player (`$10FDB6`, `$10FDB7`) | C for the code |

![Hidden 1-up with full energy: prototype on the left, retail on the right](screens/prototype_1up.png)

The same jump on the same frame with full energy (forced: spot moved under the player, energy and boss flag written). The prototype
gives the 1-up, retail does not. With 16 energy both give it.

The delays were read in RAM (`$101068`) in runs with the same inputs on both builds, energy refilled, no battle cut short.
For Eifflelyte the bot had help (boss energy written to 1 at intervals): on the same frame the second form
started with 64 energy in the prototype and 32 in the older revision and retail.

## Other changes in the code

- The title screen clears the hidden tool selector and the debug switches (`$0011B6`) in all but the prototype. No use was seen: in MAME they were already 0 when the title appeared, in both builds (C).
- Pause, and with it the hidden tools, now needs a player in the game (`$00057A`, `$0005C4`, `$000630`) (C for the code).
- The [scenes between the fights](stage_scripts.md) have 24 commands instead of 25: command `$18` (`StageCmd_18_WaitTimer`) and its only line (battle 1, line 3) are not there. Eighteen more lines lock the monster choice of a second player in the later builds, plus one line that starts an effect (C for the data).
- Two scenery events wait for step `$16` of the scene script (`$021ADC`, `$021FC8`) (C for the code).
- The end of a boss, a floating enemy (`$037690` to `$0377B8`) and an enemy that reacts to grabs (`$036696`) were reworked (I).
- Several animations of the three monsters moved to other action numbers, for example `$6E` to `$3C` (C).

## Older revision to retail

Much closer: the stage data are the same, one picture speed differs (`$054F94`), and the code changes are small (C for the code).

- `$013234` and `$013278`: `move.w #$3C,$4(a1)` became `cmpi.w #$3C,$4(a1)`. The next instruction is a test, so this was a typing mistake.
  The prototype has a correct `cmpi` there, with action `$6E`: the mistake came with the renumbering of the animations.
- `$021130` to `$021278`: retail checks that a sprite was available before using it.
- `$00A7F2`: no "continue" text from game step `$1A` on.
- `$01177C`: the limit of the player's walk after a battle follows the scroll instead of a fixed position.
- `$004292` and `$01D678`: special cases for the hide-out (background 6) and Famardy.
- `$0025E4`: when no player is left, the older revision skips `Battle_Update` for that step.
- `$001784` to `$001D98`: retail also clears `bBossFight` when a game starts, and freezes the action during the game over.
- `Fx_0D_Init` (`$02048C`): retail sets the timer again.

The prototype has none of the other changes either, so the order is prototype, older revision, retail (I).

## The changed stage data

From `make compare-builds`. Items: `$04` energy +24, `$06` to `$08` points, `$0B` and above random boxes ([scenery.md](scenery.md)).

| Where | Before | Retail |
|---|---|---|
| scroll list 0, step 99 | delay 900 | delay 1800 |
| scroll list 2, step 99 | delay 1200 | delay 2100 |
| scroll list 3, step 99 | delay 900 | delay 1800 |
| scroll list 4, step 80 | delay 1200 | delay 2100 |
| group list 34, step 0 | enemy $0D6 at 0, 0 | enemy $0D6 at -16, 80 |
| group list 34, step 0 | delay 1500 | delay 2400 |
| group list 34, step 1 | delay 1200 | delay 2100 |
| group list 34, step 2 | delay 1500 | delay 2400 |
| group list 34, step 4 | delay 1200 | delay 2100 |
| group list 34, step 5 | delay 1500 | delay 2400 |
| group list 34, step 6 | enemy $0E0 at 0, 0 | enemy $0E0 at -16, 80 |
| group list 35, step 0 | delay 1500 | delay 2400 |
| group list 36, step 0 | delay 1500 | delay 2400 |
| group list 36, step 3 | delay 1500 | delay 2400 |
| group list 36, step 4 | delay 1500 | delay 2400 |
| group list 36, step 5 | delay 1500 | delay 2400 |
| group list 36, step 6 | delay 1500 | delay 2400 |
| group list 36, step 7 | delay 1500 | delay 2400 |
| group list 37, step 0 | delay 1500 | delay 2400 |
| group list 37, step 2 | delay 1500 | delay 2400 |
| group list 38, step 3 | enemy $076 at -16, 32 | enemy $076 at -36, 32 |
| item of enemy $0D9 | $08 | $0C |
| item of enemy $0EF | $07 | $0C |
| item of enemy $0F3 | $08 | $04 |
| item of enemy $102 | $0E | $0C |
| item of enemy $105 | $06 | $0C |
| item of enemy $10D | $0F | $0C |
| item of enemy $141 | $08 | $11 |

Same tables: Grapple_MaskByDifficulty, Grapple_Masks, boss and enemy settings, HiddenItem_Spots, Scenery_Types, Item_Scores
Different tables: none
