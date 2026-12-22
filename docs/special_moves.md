# Special moves

Tags: C read in the code and seen in MAME, I inferred. Checked 2026-12-22, one set of MAME runs per monster. The power level was
written to RAM ("forced"), with the invincibility switch on; inputs were normal. The names of the moves are descriptions, not official names.

## Which button gives which move (C)

Hold a button until the monster flashes, then release it. The power level (number of P items, 0 to 2) decides which buttons can be held.
The newest move is always on A, and the older ones shift to B and C:

| Power level | Hold A | Hold B | Hold C |
|---|---|---|---|
| 0 | move 1 | - | - |
| 1 (one P) | move 2 | move 1 | - |
| 2 (two P) | move 3 | move 2 | move 1 |

| Monster | Move 1 | Move 2 | Move 3 |
|---|---|---|---|
| Super Geon (type 0) | draws a sword and keeps it | flames that run along the ground | turns red, leaps off the screen and lands on the enemy |
| Atomic Guy (type 1) | throws a wave of energy | throws a giant face | calls lightning on both sides |
| Cyber Woo (type 2) | fires both hands | shoulder cannon | splits into parts that fly around |

![Super Geon](screens/moves_geon.png)
![Atomic Guy](screens/moves_atomic.png)
![Cyber Woo](screens/moves_woo.png)

- `ChargeButtonMask` holds the buttons accepted at each level: A, then A + B, then A + B + C.
- After 8 frames of holding, action 4 (charge) starts. In the runs, a release after about 55 frames of charge did nothing, and one after about 130 frames gave the move.
- With the sword, Super Geon can walk; A and B are two different attacks (code read, only A seen) and C jumps out of the stance.

## Other moves

| Input | Result | Evidence |
|---|---|---|
| A / B / C | punch / kick / jump | C |
| C with a direction, then A in the air | spinning ball (Super Geon), flying attack (Atomic Guy), flying punch (Cyber Woo): action $16 | C |
| A or B again and again | after three hits in a row, each less than 15 frames after the last, the next one is action $0B or $0D | code read |
| A or B when a grapple is won | two different throws for each monster, actions $0E and $0F | code read |

![Jump attacks](screens/moves_jump.png)

## How it works

The action number of a player (word at +$04 of its object) selects a list of up to 8 steps: `PlayerActionLists` (one list per monster) points into `ActionSteps`. Each step has
an init and a run routine (`StepInitTable`, `StepRunTable`). The special moves are actions $10, $12 and $14: level x 2 + $10 for A.

## Hidden item (code read)

`$015DC2`: one spot in some stages gives item $0A when a player with energy of 24 or less jumps straight up on it (within 8 pixels), once
(`HiddenItemSpots`). Not reproduced in MAME yet.

Published sources: the select screen of the game only says "Keep pressing A button: special attack". The
[neo-geo.com review](https://neo-geo.com/reviews/neo-reviews/kom2/kom2.html) mentions three charging moves unlocked by two power-ups,
which agrees with the table. No complete list for the Neo Geo version could be opened.
