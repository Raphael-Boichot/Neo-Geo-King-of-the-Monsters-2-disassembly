# Undocumented contents (retail program)

Tags: C read in the code and seen in MAME, I inferred. "Forced" means that RAM was written from MAME: the game never sets
these switches itself in the code traced so far. Checked 2026-12-22 on the MVS driver, with the AES flag (`$10FD82` = 0) written where stated.

## 99 credits on the AES (C, no forced switch other than the AES flag)

During the intro (KING OF THE MONSTERS logo and story, screen mode 3), press **B, A, B, Up, B, A, B, Up** on either pad.
The game then starts with 99 credits for each player instead of 3 and 4. A sound confirms it (code read).

- `Intro_CheatCode` compares the buttons just pressed with `CheatCodeInputs`; a wrong button starts the code again.
- It is on the AES only: `bCheatState` is cleared on the MVS.
- Not tried on a real AES.

![Level select, then 99 credits](screens/credits_99.png)

## Hidden tools behind the pause (C, forced)

On the AES, Select pauses the game. If `$100000` (`bToolSelect`) is not zero, its lowest set bit opens a tool instead. The game only clears that byte.

| Bit of `$100000` | Tool | Controls (code read) |
|---|---|---|
| 0 | sound test: "Sound Code" and "Sound Mode" (Normal, PCM A 18, PCM A 1A, PCM B 19, Stop 14, Stop 15, Fade Out) | directions change the code, B the mode, A plays |
| 1 | palette editor ("PAL-00 CD-00 R-00 G-00 B-00") | not studied yet |
| 2 to 5 | empty (the routine is a bare `rts`) | |
| 6 | sprite viewer: any picture number | A next, B previous, C +16 |
| 7 | sprite viewer: frames of an existing sprite block | not studied yet |

The tools were opened by writing `bPauseState` directly; Select itself could not be reached on the MVS driver.
They draw over the paused game:

![Sound test, palette editor, sprite viewer](screens/hidden_tools.png)
