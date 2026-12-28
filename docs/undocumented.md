# Undocumented contents (retail program)

Tags: C read in the code and seen in MAME, I inferred. "Forced" means that RAM was written from MAME: the game never sets
these switches itself in the code traced so far. Checked 2026-12-22 on the MVS driver, with the AES flag (`$10FD82` = 0) written where stated.

## 99 credits on the AES (C, no forced switch other than the AES flag)

During the intro (KING OF THE MONSTERS logo and story, screen mode 3), press **B, A, B, Up, B, A, B, Up** on either pad.
The game then starts with 99 credits for each player instead of 3 and 4. A sound confirms it (code read).

- `Intro_CheatCode` compares the buttons just pressed with `Intro_CheatCodeInputs`; a wrong button starts the code again.
- It is on the AES only: `bCheatState` is cleared on the MVS.
- Seen too on MAME's AES driver with nothing forced ([guide](unibios_guide.md#99-credits)). Not tried on a real AES.

![Level select, then 99 credits](screens/credits_99.png)

## Inflated monster during the fall (C)

Hold **Down + A + B + C + D**, and nothing else, during the fall at the start of the hide-out (battle 7). The monster inflates like a balloon, with sound $1A23.

- `Step_48_Run` (`$013866`) reads the pad once, when the falling monster passes a fixed height: it must be exactly $F2. Without Down or without D, nothing happens.
- Seen in MAME with real inputs for Super Geon, from a save state. Atomic Guy and Cyber Woo inflate too (forced: monster number written in RAM).
- The same code runs for the fall in the desert (read only, not played). It leaves out the water stage.
- The picture is not special to this code: it is the one of a monster hit by a bubble ($CC, Aqua Slug and Famardy; seen in MAME with Famardy, forced).

![Super Geon inflates during the fall](screens/fall_inflated.png)

## A bad ending (C, helped)

Let the time run out while the last boss is in 15 parts, and the Earth is lost: "PEACE EXISTS AT LAST. THE END?" See [the two endings](endings.md).

## Hidden tools behind the pause (C, forced)

On the AES, Select pauses the game. If `$100000` (`bToolSelect`) is not zero, its lowest set bit opens a tool instead. The game only clears that byte.

| Bit of `$100000` | Tool | Controls (tools 1 and 7: tried in MAME, forced) |
|---|---|---|
| 0 | sound test: "Sound Code" and "Sound Mode" (Normal, PCM A 18, PCM A 1A, PCM B 19, Stop 14, Stop 15, Fade Out). "PCM B 19" plays nothing: the driver has no such sounds here ([sound](sound.md)) | directions change the code, B the mode, A plays |
| 1 | palette editor ("PAL-00 CD-00 R-00 G-00 B-00") | Left / Right choose the field (palette, colour, red, green, blue); A +1, B -1, C +16, D -16 |
| 2 to 5 | empty (the routine is a bare `rts`) | |
| 6 | sprite viewer: any picture number | A next, B previous, C +16 |
| 7 | sprite viewer by object type and action (two numbers, 0 to $7F) | A / B next and previous action, C / D animation speed; player 2: A / B type, C next of the 8 sprite blocks |

The pictures below were made on the MVS driver by writing `bPauseState`. On MAME's AES driver, Select opens the tools once `$100000` is set, which the
Universe BIOS does from its menu: [guide with a picture of each step](unibios_guide.md#hidden-tools).
They draw over the paused game:

![Sound test, palette editor, sprite viewer](screens/hidden_tools.png)

The palette editor after some presses, and the viewer by type and action with the second type (player 1 moves the picture with the joystick):

![Palette editor, viewer by type](screens/hidden_tools_2.png)

## Level select

Writing one byte on the world map starts any battle ([guide](unibios_guide.md#level-select), C, forced).

An edited save starts any battle, or the ending: see [memory card](memory_card.md).

## Graphics that no action uses, and an older build in the ROM (C)

14 pictures are in the program but no action asks for them: a chain of explosions, water spray, a pose of Lavicus and others. 34 KB of tables from an older build are
also still in the P2 ROM. See [unreached graphics](unreached/README.md#pictures-that-no-action-asks-for-c).

## A text left in the sound ROM (C)

The M1 ROM holds `ABCDEFGHOJKLMNOPQRSTU` (an O for the I) at `$FEDE`, where the sound processor cannot read it. There is no hidden tune: see [the music](music.md#is-there-hidden-music).

## Hidden portraits (C, forced)

Backgrounds 0 to 6 each have one secret spot, 8 pixels wide and high (`HiddenPortrait_Spots`, `$042594`). A player in the victory pose (action
$33, taken after some attacks that hit) on that spot makes a small face appear, once per stage. The face depends on the stage and on the monster:
item $20 + 4 x background + monster. They give 1 point or nothing, except (code read) $2C (666 points and energy), $2D (69 points) and $32
(1 point and energy).

| Background | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| Spot (x, y) | 1408, 160 | 1560, 240 | 1416, 32 | 1072, 72 | 1808, 96 | 840, 176 | 72, 168 |

One row per background, one column per monster (Super Geon, Atomic Guy, Cyber Woo). Who is drawn is not known; caricatures of the developers
are only a guess. Forced here: the spot was moved under the player, the pose was written in RAM and the background number changed in the ROM image
in memory. The real spots were not reached in play.

![The 21 hidden portraits](screens/hidden_portraits.png)

## Hidden 1-ups (C, forced)

In four backgrounds (American city, French city, desert, lava zone), a player who jumps straight up within 8 pixels of a spot (`HiddenItem_Spots`, `$040976`) during the boss, with 24 energy
or less, gets a 1-up, once.

| Background | 0 | 2 | 4 | 5 |
|---|---|---|---|---|
| Spot (x, y) | 1824, 42 | 1856, 122 | 1392, 66 | 480, 32 |

Forced here on background 0: spot moved under the player, energy and boss flag written.

![The hidden 1-up](screens/hidden_1up.png)

## Moves of bosses and enemies that the game never starts

Twenty-seven complete behaviours have no way to start, among them Eifflelyte taking its head off and growing a new body: see
[enemies.md](enemies.md#never-used), with pictures (forced in MAME).
