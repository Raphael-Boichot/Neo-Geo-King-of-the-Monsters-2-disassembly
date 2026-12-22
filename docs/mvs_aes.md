# MVS and AES paths

The same program runs on the MVS and on the AES. It reads the system ROM's flag `BIOS_MVS_FLAG` (`$10FD82`, 0 = AES) where it needs it
(also copied to `$101270`). Tags: C read in the code and seen in MAME, I only read in the code. The AES paths were run on the MVS driver
with the flag written to 0: "forced". The pause, the hidden tools, the 99-credit code and the level select were then
seen on MAME's AES driver with nothing forced but the tool byte ([guide](unibios_guide.md)).

| Address | What changes | Tag |
|---|---|---|
| `$000590` | AES only: Select pauses the game, or opens a [hidden tool](undocumented.md) if `$100000` is set | C, forced |
| `$001040`, `$001164` | intro and title: the 99-credit code works on the AES only; the MVS can turn the attract sound off | C, forced |
| `$00134A` | AES only: level select EASY, NORMAL, HARD or MVS before the monster select | C, forced |
| `$001A74` | continue: the MVS asks the system ROM for a credit, the AES uses its own counters | I |
| `$002F50` | difficulty: 8 levels from the MVS settings; on the AES EASY is level 2, NORMAL and MVS level 4, HARD level 7 (table `$040972`) | I |
| `$002FA6` | AES: 4 credits per player, minus the one in use; 99 with the code | C, forced |
| `$002FFC` | AES: the credits are drawn by the game | C, forced |
| `$004B62` | a BCD value (`$1013D2`) comes from the MVS setting `$10FD88`; fixed at 99 on the AES | I |
| `$00945C`, `$009640` | the MVS checks that there is a credit before a player can join or continue | I |

The texts `MEMORY CARD CONTINUE YES NO` (`$0456DA`) and `MEMORY CARD DATA SAVE` (`$049AB9`) belong to the memory card screens, which work on the MVS too:
see [memory card](memory_card.md).
