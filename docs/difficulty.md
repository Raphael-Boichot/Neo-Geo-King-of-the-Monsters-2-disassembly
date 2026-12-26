# Why the game is so hard: the numbers

The numbers behind the introduction of the [README](../README.md). Retail cartridge, difficulty level 4 (the MVS default), one player. C: read in the code or measured in MAME.
Measured from logs of seven battles, three runs each, played by a bot whose energy was put back (helped).

## Energy (C)
| | Points |
|---|---|
| Player, with 0 / 1 / 2 P items | 48 / 56 / 64 |
| Huge Frogger | 128 |
| Eifflelyte | 128, its head alone 32 |
| Clawhead, Aqua Slug | 192 |
| Beetle Master | 192, splits in two at 48 |
| Lavicus | 256 |
| Famardy | 320, then 15 parts of 1 point |

The energy of the bosses is the same at every difficulty; the damage they do rises with it.

## Damage (C)
| Player | Points | Bosses | Points |
|---|---|---|---|
| Punch | 1 | Punch | 2 to 3 |
| Kick | 3 (Super Geon), 2 (the others) | Throw | 22 (Clawhead, Huge Frogger), 23 (Aqua Slug, Beetle Master, Lavicus); Eifflelyte's not measured |
| Throw | 16 | Huge Frogger | leap 20, spit 24 |
| Special moves | 5 (first), 10 (second and third; Cyber Woo's third 5) | Clawhead | net 20, horns 24 |
| Flying attack | 3 (Super Geon), 2 (the others) | Aqua Slug / Beetle Master | shell 24 / coming out of the ground 32 |
| | | Lavicus / Famardy | dive 12 to 18 / shots 8 to 20 |

## Grapples (C)
The rules are in [grapples.md](grapples.md). Played 400,000 times outside the game with those rules, the player wins 46 % of the grapples at level 4 and 36 % at level 8.
Throws alone can't beat Huge Frogger: 8 throws won, never more than 2 in a row, mean at least 3 lost, so 3 x 22 = 66 points (without healing items).

## Special moves (C)
Shortest hold that works, found by trying in MAME with each monster: 116 frames (Super Geon), 117 (Atomic Guy, Cyber Woo), the same with 0, 1 or 2 P items. More: [special_moves.md](special_moves.md).

First shot of a boss, in frames after its action starts: Clawhead 24, Lavicus and Famardy eggs 30, Famardy balls 55, Huge Frogger spit 58, Lavicus bolts 58, Aqua Slug bubbles 59,
Famardy bolts 63. The slow one is the shell of Aqua Slug (197). The leap of Huge Frogger leaves the ground after 13.

Frames between two looks at the player: Lavicus and Famardy 1, Aqua Slug 2, Beetle Master 3, Clawhead 4, Eifflelyte 5, Huge Frogger 6.

## Speeds in pixels per frame (C)
| | Speed |
|---|---|
| Super Geon / Cyber Woo / Atomic Guy, walking | 2.1 / 2.2 / 2.6 (with P items 2.25 / 2.4 / 2.7) |
| Bosses, walking | 2.5 (Famardy) to 3.1; fast walk +0.5, run +1 |
| Leap of Huge Frogger | 5.5 |
| Dive of Lavicus | 7 to 8 |
| Shots of the bosses | 6 to 8: the 320 pixels of the screen in 40 to 53 frames |

## Other effects (C)
- Joystick turned round: 600 frames. Seen in the battles of Lavicus and Famardy; which attack does it is not settled (I).
- Monster slowed down: 240 frames (battle of Beetle Master).
- Helpers of the boss: first group after 1,800 frames (battles 1 and 3) or 2,100 (2 and 4); [prototype](prototype.md) 900 and 1,200.
