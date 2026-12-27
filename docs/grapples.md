# How grapples are decided (retail program)

Tags: C read in the code and seen in MAME, I only read in the code. No random number is used: each "chance" is one bit of a 32-bit
mask, chosen by the frame counter.

1. **Who holds?** 16 frames out of 32 (mask `$041020`) (I).
2. **The holder presses A or B.** The throw works on some frames out of 32, set by the difficulty; otherwise the grapple is reversed (I).
3. **The held player presses A, B or C** (mask $70, `$017034`). Only the first press counts. It works on 8 frames out of 32 at any difficulty (I).

| Difficulty (1 to 8) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Clawhead, Eifflelyte, Beetle Master (types 3, 6, 7) | 28 | 26 | 24 | 24 | 23 | 22 | 17 | 12 |
| Huge Frogger (4) | 30 | 26 | 24 | 24 | 23 | 22 | 17 | 12 |
| Aqua Slug (5) | 24 | 23 | 23 | 23 | 22 | 17 | 12 | 12 |
| Lavicus (8) | 24 | 24 | 23 | 23 | 22 | 17 | 12 | 12 |

The boss names come from [screens.md](screens.md) (I). Enemy types 9 and above always use 24 out of 32. The difficulty is set when the game starts and does not rise later (I).

## The two counters

| Counter | Rule |
|---|---|
| `+$63`, throws in a row | at 2 or more, the player always loses the next grapple. A loss clears it. |
| `+$64`, losses in a row (one player only) | at 3 or more, the player always wins if a button is pressed. A win clears it. |

Checked in MAME with a player that walks into the enemies and taps A (stage 1, energy refilled):

| Runs | Grapples | Result |
|---|---|---|
| counters free | 43 | 19 won, 24 lost |
| throws forced to 2 | 30 | 30 lost (C, forced) |
| losses forced to 3 | 16 | 16 won (C, forced) |

Code: `Grapple_Chance` (`$0043AA`) and `Grapple_Reverse` (`$008136`).
