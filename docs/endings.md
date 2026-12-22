# The two endings

Tags: C read in the code and seen in MAME, I inferred or only read in the code.

## Bad ending: time over against Famardy (C, helped)

When its energy is gone, the last boss, Famardy, breaks into 15 parts ([enemies](enemies.md)) and the battle timer starts again. If the timer
reaches 0 while parts are left, the game does not take a monster away as in the other battles. It shows TIME OVER, everything explodes, and
another ending follows, without the staff roll: only the initials, GAME OVER and the ranking.

> THE EARTH RUMBLED AND EVERYTHING SUNK INTO THE GROUND! THEN THE EARTH WAS SILENT... PEACE EXISTS AT LAST. THE END?

![Time over, explosions, the four pages of the bad ending](screens/bad_ending.png)

How it was reached: battle 7 chosen by RAM, energy of the player refilled, bosses weakened, then no button pressed once Famardy was in parts. The timer
ran down by itself, and it happened in both runs. To see it on a real machine, beat Famardy and leave one of its parts alive until the time is over.

In the code:

- The timer (`TextUpdate_0B`, `$00A080`) at 0 in battle 7 looks at the boss: type 9 (Famardy) with +$59 set (in parts). Then it goes to game step
  `$1A` directly and shows text `$5D`. With Famardy still whole, or another boss, the time over only sends HURRY UP and the column of light
  (seen in MAME). A second way in, `bEnemyWaves` = 0, was read but not seen (I).
- `bFinalBoss` (`$10126F`) is set by the last part destroyed (`Boss_Unregister`, `$00436E`). `Ending_Choose` (`$00EA70`) reads it: `$FF` good ending
  (`EndA_...` labels), 0 bad ending (`EndB_...` and `Ending_00_Setup` to `Ending_09_Update`).
- The text is taken from a table by language (`$044006`), with the time of each page (`$041802`). Seen in English only.

## Good ending (C, helped)

All parts destroyed in time: a volcano throws the monsters out, they fall through the clouds, FINAL BATTLE COMPLETED! with the special bonus, a walk in the ruins at
sunset, the staff roll with the height and weight of each boss, and THANK YOU FOR PLAYING with the initials.

![Volcano, clouds, special bonus, sunset, staff roll](screens/good_ending.png)

An edited memory card goes straight to this ending: see [memory card](memory_card.md).
