# Menus and screens that can be reached

The rule of this series: what a player or an operator can reach in at least one mode, home (AES) or arcade (MVS), is genuine, even when the other mode never
shows it. Only what neither mode can reach is hidden. Everything here is genuine; what is hidden is in [undocumented](undocumented.md), the button codes are in [codes](codes.md).
Tags: C read in the code and seen in MAME, I only read in the code.

| Screen | Mode | How to reach it | Code | Tag |
|---|---|---|---|---|
| Title | both | after the intro | `Mode07_Title` (`$0011A0`) | C |
| Level: EASY, NORMAL, HARD, MVS | AES | Start on the title | `Mode09_Select` (`$00134A`), `Select_LevelPad` (`$00E73A`) | C, forced |
| Choice of the game: one player, two together, versus | both | after the level, or after a credit | `Select_GameTypePad` (`$00E26A`) | C |
| Choice of the monster | both | after the game | `Select_ReadPad` (`$00DEC2`) | C |
| MEMORY CARD CONTINUE | both | a [card](memory_card.md) with a save, after the monster | `Card_AskContinue` (`$00E920`) | C |
| MEMORY CARD DATA SAVE | both | game lost and not continued, with a card | `Card_Save` (`$00B19E`) | C |
| Pause | AES | Select during the fight | `Pause_Update` (`$00052E`), `Pause_Tool0` (`$00061A`) | C, forced |
| Initials and ranking | both | end of a game with a good score | `NameEntry_Start` (`$010F90`), `Ranking_Insert` (`$00ACD2`) | C |
| Operator settings, two pages with a European system ROM | MVS | SETTING UP THE SOFT DIP | tables at `$040000`, `$0401AC`, `$040358` ([settings](languages.md#operator-settings-c)) | C |
| Spanish texts | MVS, Europe | LANGUAGE on the second page | `Country_Read` (`$0011B6`), [languages](languages.md) | C |
| Japanese texts and names of the bosses | both | Japanese machine | the same | C |
| Two endings | both | beat Famardy, or let the time run out while it is in parts | `Ending_Choose` (`$00EA70`), [endings](endings.md) | C, helped |

"Forced" means that the AES flag (`$10FD82` = 0) was written on the MVS driver. The level, the pause and the versus choice were then seen on MAME's AES driver with nothing
forced ([guide](unibios_guide.md)). What else changes between the two machines: [MVS and AES paths](mvs_aes.md).
