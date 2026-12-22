# Memory card

Tags: C read in the code and seen in MAME, I inferred. Checked 2026-12-22 with the European MVS system ROM and a blank 2 KB card. Not tried on a real card.

## Saving and loading (C)

- **Save:** when the game is lost and not continued, "MEMORY CARD DATA SAVE OK?" appears. NO is selected; Left chooses YES, A confirms.
  A blank card is formatted first (code read, and seen with the blank card).
- **Load:** with a save on the card, "MEMORY CARD CONTINUE" appears after the monster is chosen, with YES selected. The game starts at the
  saved battle. Only the battle is kept: not the score, the monster, the lives or the power level.

![Save, saving, continue](screens/card_save.png)

## The save (C)

64 bytes under the game number `$0039`, written by `Card_Save` (`$00B19E`) and read by `Card_Load` (`$00B140`):

| Offset | Size | Content |
|---|---|---|
| 0 | 16 | `KING MONSTERS 2 ` (one text per country, all the same) |
| 16 | 4 | spaces |
| 20 | 2 | battle, 0 to 6 (`wBackground`) |
| 22 | 40 | `NEXT` ten times: filler |
| 62 | 2 | checksum: minus the sum of the first 62 bytes, then the sum |

## The card as a level select (C, edited card)

The game checks the sum but not the battle number, so an edited save starts any battle. A wrong sum is ignored and the game starts at battle 1.
**Battle 7 (one more than the last) goes straight to the ending.** Value 9 started battle 2; other values were not tried.

![Battle 7 from the card, then the ending with value 7](screens/card_stage.png)

`python3 tools/card_stage.py card.neo new.neo 7` changes a card image that already holds a save; MAME loads it with `-memc new.neo`.
