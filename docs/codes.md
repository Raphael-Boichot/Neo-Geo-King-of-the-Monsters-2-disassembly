# Codes that a player can enter

Button sequences and combinations, entered with the pad only. Neither is in [SNK's manual](game_terms.md). Tags: C read in the code and seen in MAME.

| Code | Where and when | Effect | Table and reader | Tag |
|---|---|---|---|---|
| B, A, B, Up, B, A, B, Up | AES only, intro | [99 credits](#99-credits-on-the-aes) | `Intro_CheatCodeInputs` (`$001266`), `Intro_CheatCode` (`$001212`) | C |
| Down + A + B + C + D | fall at the start of battle 7 (and of the desert, read only) | [inflated monster](#inflated-monster-during-the-fall) | value $F2 in `Step_48_Run` (`$013866`) | C |

A press of A, B or C at the right moment of the same fall drops a 1-up: [landing](scenery.md#press-the-button-in-a-timely-manner-when-landing-c).

## 99 credits on the AES

During the intro (KING OF THE MONSTERS logo and story, screen mode 3), press **B, A, B, Up, B, A, B, Up** on either pad.
The game then starts with 99 credits for each player instead of 3 and 4. A sound confirms it (code read).

- `Intro_CheatCode` compares the buttons just pressed with `Intro_CheatCodeInputs`; a wrong button starts the code again.
- It is on the AES only: `bCheatState` is cleared on the MVS.
- Seen too on MAME's AES driver with nothing forced ([guide](unibios_guide.md#99-credits)). Not tried on a real AES.

![Level select, then 99 credits](screens/credits_99.png)

## Inflated monster during the fall

Hold **Down + A + B + C + D**, and nothing else, during the fall at the start of the hide-out (battle 7). The monster inflates like a balloon, with sound $1A23.

- `Step_48_Run` (`$013866`) reads the pad once, when the falling monster passes a fixed height: it must be exactly $F2. Without Down or without D, nothing happens.
- Seen in MAME with real inputs for Super Geon, from a save state. Atomic Guy and Cyber Woo inflate too (forced: monster number written in RAM).
- The same code runs for the fall in the desert (read only, not played). It leaves out the water stage.
- The picture is not special to this code: it is the one of a monster hit by a bubble ($CC, Aqua Slug and Famardy; seen in MAME with Famardy, forced).

![Super Geon inflates during the fall](screens/fall_inflated.png)
