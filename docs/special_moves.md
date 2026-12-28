# Special moves

Tags: C read in the code and seen in MAME, I inferred. Checked 2026-12-22, one set of MAME runs per monster. The power level was
written to RAM ("forced"), with the invincibility switch on; inputs were normal. The official names come from
SNK's Japanese manual ([names](game_terms.md)).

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
| Super Geon (type 0) | Geo Sword: draws a sword and keeps it | Snake Fire: flames that run along the ground | Earthquake: turns red, leaps off the screen and lands on the enemy |
| Atomic Guy (type 1) | Atomi Cutter: throws a wave of energy | "Neo Geo beam": throws a giant face | Megaton Thunder: calls lightning on both sides |
| Cyber Woo (type 2) | Rocket Punch: fires both hands | "wave motion gun": shoulder cannon | Dual Attack: splits into parts that fly around |

![Super Geon](screens/moves_geon.png)
![Atomic Guy](screens/moves_atomic.png)
![Cyber Woo](screens/moves_woo.png)

- `Player_ChargeButtonMask` holds the buttons accepted at each level: A, then A + B, then A + B + C.
- After 8 frames of holding, action 4 (charge) starts. In the runs, a release after about 55 frames of charge did nothing, and one after about 130 frames gave the move.
- With the sword, Super Geon can walk; A and B are two different attacks (code read, only A seen; the manual says that B throws it) and C jumps out of the stance.

## Other moves

| Input | Result | Evidence |
|---|---|---|
| A / B / C | punch / kick / jump | C |
| C with a direction, then A in the air | Body Ball Bomb, a spinning ball (Super Geon); Elbow Saber (Atomic Guy); Heavy Hip Attack, a fall on its seat (Cyber Woo): action $16 | C |
| A or B again and again | after three hits in a row, each less than 15 frames after the last, the next one is action $0B or $0D | code read |
| A or B when a grapple is won | two different throws for each monster, actions $0E and $0F | code read |

![Jump attacks](screens/moves_jump.png)

## How it works

The action number of a player (word at +$04 of its object) selects a list of up to 8 steps: `Player_ActionLists` (one list per monster) points into `Player_ActionSteps`. Each step has
an init and a run routine (`StepInit_Table`, `StepRun_Table`). The special moves are actions $10, $12 and $14: level x 2 + $10 for A.

## Power level

Item 1 (P) raises the level and item 2 lowers it to 0: see [destructible elements and items](scenery.md). A spot in four stages also gives a
hidden 1-up: see [undocumented contents](undocumented.md).
