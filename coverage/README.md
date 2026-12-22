# Code that ran in MAME

One address per line: every traced instruction that ran at least once. Each file merges the runs of one kind (recorded 2026-12-22 with
`tools/mame_blockcov.lua`, 41 runs in all).

| File | Runs |
|---|---|
| `attract.txt` | attract mode with the European, Asian and Japanese system ROMs |
| `battles.txt` | the 7 battles with each of the 3 monsters, not cut short (`tools/mame_battle.lua`); starting battle chosen by RAM, energy refilled |
| `ending_languages.txt` | last battle to the ending in Spanish, Japanese and USA English; first battle in Spanish (language and battle set by RAM, weakened bosses) |
| `bad_ending.txt` | last battle lost to the timer with Famardy in 15 parts, then the bad ending ([endings](../docs/endings.md)); bosses weakened, no button pressed at the end |
| `game_over.txt` | lost battles, continue and game over |
| `two_players.txt` | two players together |
| `versus_coop.txt` | versus and two-player games chosen from the menu (same bot) |
| `aes.txt` | home console (AES) system ROM |

Code that is in no file has not been seen, which does not mean it is unused.
