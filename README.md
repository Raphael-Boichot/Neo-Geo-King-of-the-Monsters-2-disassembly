# Neo Geo King of the Monsters 2, MVS and NGCD versions
## Work in progress
This is part of a disassembly series of games I've been grinding for years on AES, MVS or NGCD. I know them sufficiently to guide the disassembly. The entry point was the [disassembly of the Neo Geo sp-s2 MVS bios](https://github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly), which is generic enough to understand low level interactions of game with the various bioses of the system. All the games disassembled here have a special significance for me, the list is closed, there won't be any other game I will put effort on. The series comprises:
- [disassembly of NGH-005 Magician Lord](https://github.com/Raphael-Boichot/Neo-Geo-Magician-Lord-disassembly) (my beloved first AES game, punish me more!)
- [disassembly of NGH-010 Cyber Lip](https://github.com/Raphael-Boichot/Neo-Geo-Cyber-Lip-disassembly) (the first Neo Geo AES game I ever played)
- [disassembly of NGH-014 Mutation Nation](https://github.com/Raphael-Boichot/Neo-Geo-Mutation-Nation-disassembly) (my first NGCD game)
- [disassembly of NGH-024 Last Resort](https://github.com/Raphael-Boichot/Neo-Geo-Last-Resort-disassembly) (game that I consider as one on the best shmup of all times, grinded on MVS and NGCD)
- [disassembly of NGH-032 Robo Army](https://github.com/Raphael-Boichot/Neo-Geo-Robo-Army-disassembly) (my second AES game, grinded on AES and arcade)
- [disassembly of NGH-039 King of the Monsters 2](https://github.com/Raphael-Boichot/Neo-Geo-King-of-the-Monsters-2-disassembly) (my guilty pleasure grinded in arcade with sister)
- [disassembly of NGH-040 Sengoku 2](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly) (my prefered game of the series, grinded on all existing supports)
- [disassembly of NGH-089 Pulstar](https://github.com/Raphael-Boichot/Neo-Geo-Pulstar-disassembly) (my second NGCG game, finished in hard mode)

That's it. As you can see, most are early releases prior to the VS fighting mania and some have not aged very well from a 2026 gameplay point of view. But I still consider these games as very representative of the golden era of video games / 2D pixel art.

## Concerning King of the Monsters 2 specifically
This game is ridiculously difficult, but I still have a guilty pleasure in getting absolutely obliterated by enemies with ruthless RNG and seemingly infinite health bars, while I go down in two or three hits and run slower than my opponents. So I wanted to dig a little deeper: do I actually stand a chance of surviving for more than a minute this time? (spoiler: no)

Let the ultra-violence start!

### Why is this game so stupidly unfair?
It is not just you: the program really is written against you. The numbers below are for the default difficulty of the arcade board (level 4 of 8). One second is about 60 frames.

- **Your life bar is a joke.** You start with 48 points of energy (64 at most, after two power-ups). The bosses have 128 to 320:

  | You | Huge Frogger | Eifflelyte | Clawhead, Aqua Slug, Beetle Master | Lavicus | Famardy |
  |---|---|---|---|---|---|
  | **48** | 128 | 128 (+32 for its head alone) | 192 | 256 | 320, then 15 pieces to destroy |

- **You tickle, they crush.** Your punch takes 1 point, your kick 2 or 3, your throw 16. A boss's throw takes 22 or 23, its big attacks 20 to 32. So two or three good hits and you are dead, while Famardy needs 320 punches.
- **Grappling is rigged.** Who grabs whom is a coin flip on the exact frame of contact. After that:
  - If you hold the boss, only your *first* press of A or B counts. It works on 24 frames out of 32; on the other 8, the boss turns the hold around.
  - If the boss holds you, again only your first press counts, but it works on 8 frames out of 32 (1 chance in 4). Mashing does nothing at all. The boss has no button to press: after 60 frames, it throws you.
  - If you win two throws in a row, you *always* lose the next one. The only mercy: after three losses in a row, the next one is yours if you press a button.
  - So Huge Frogger, who dies in 8 throws, can't be beaten by throws alone: they would cost you at least 3 throws, 66 points, more than your biggest life bar.
  - The last boss, Famardy, can't be grabbed. He can swallow you, though: when he has less than 200 points left, he may turn red and throw a long arm out of his mouth. If it catches you, you lose a life, whatever your energy.
- **Your special moves take forever.** Hold the button for 116 or 117 frames (nearly 2 seconds) without walking. One frame less gives nothing, one hit taken and you start again, and if you hold for too long (about 390 frames) the charge is lost. The bosses charge nothing: most of their shots leave 24 to 63 frames after they decide to fire.
- **Almost everything is faster than you.** You walk at 2.1 to 2.6 pixels per frame. Bosses walk at 2.5 to 3.1 and go up to 4.1 when they run, leap at 5.5 and dive at 7 to 8. Their shots fly at 6 to 8 pixels per frame and cross the whole screen in less than a second.
- **They react like machines, because they are.** A boss looks at what you are doing every 1 to 6 frames. Nobody has reflexes like that.
- **And some extra cruelty.** Some blows reverse your joystick for 10 seconds, others slow you down for 4 seconds, and smaller enemies come to help the boss after about 30 seconds.

A higher difficulty makes the hits harder and the grapples worse, but the life bars of the bosses never change. How this was measured: [docs/difficulty.md](docs/difficulty.md).

### What is the prototype?
The prototype (`kotm2p` in MAME) is an earlier build of the cartridge, very close to the final game. It is **slightly harder**, not easier: life bars, damage, speeds and grapple odds are the same, but it is less patient with you.

| | Prototype | Final game |
|---|---|---|
| Helpers join the boss after | 15 seconds (battles 1 and 3), 20 seconds (battles 2 and 4) | 30 and 35 seconds |
| Energy of Eifflelyte's head | 64 | 32 |
| One of the holds | lasts until you press left and right 16 times | lets you go by itself after 80 frames |
| Hidden 1-ups (the only easier thing) | at any energy | only with 24 points of energy or less |

So SNK did soften the game before release. The full comparison: [docs/prototype.md](docs/prototype.md).

### The Twin Towers fall, the Statue of Liberty is spared
![Left: the Twin Towers fall. Right: the Statue of Liberty explodes](docs/screens/towers_statue.gif)

*Left: the two towers of the first city, as anybody can destroy them in the game (enemies removed for the film). Right: the unused Statue of Liberty, put back by hand.*

Flattening New York was harmless fun in 1992 (1994 on Neo Geo CD). The two grey towers are in the final game, side by side, worth 1,000 points each, and they sink into the ground in dust and smoke.
The Statue of Liberty was drawn too, with its own explosion, but it is placed nowhere, neither in the cartridge, the prototype nor the CD. Even when put back it can't be hit: punches go straight through, so it had to be made solid for this film.
Nothing in the program says why. The irony is hard to miss: the symbol was left out, and the towers were left in, to be knocked down for points nine years before 2001.

The statue had a bigger part to play: Huge Frogger, the boss of this city, was meant to fight with it. The pictures are all in the cartridge, made to fit his own moves, but nothing starts them:

![Huge Frogger strikes with the Statue of Liberty](docs/screens/frogger_statue.gif)

*Forced: the unused statue pictures shown over his own, exactly where the game data place them.*

More on the statue: [docs/unreached/unused_animations.md](docs/unreached/unused_animations.md).

## Summary
The plan is in [ROADMAP.md](ROADMAP.md): the MVS cartridge first, then the Neo Geo CD release. [SKILL.md](SKILL.md) is the working method (levels L0-L6,
toolchain, pitfalls), and [HOW_TO_DISASSEMBLE.md](HOW_TO_DISASSEMBLE.md) the practical guide (install, dumps, commands, MAME, traps). What the dumps are:
[docs/intake.md](docs/intake.md).

In short: the MVS program is fully named and rebuilt from source. The game hides a sound test, a palette editor, two sprite viewers, a button code for 99 credits,
a Spanish version, a bad ending, 21 small portraits and 1-ups. Never used: a Statue of Liberty, 27 behaviours of enemies and bosses, and 14 pictures.

## Status (2026-12-22)
The MVS cartridge and the AES home console run the same program, so they share one column. Levels L0-L6: [SKILL.md](SKILL.md).

| Level | Retail P ROMs (`039-p1.p1`, `039-p2.p2`) | Older revision, prototype | M1, S1, C, V ROMs | NGCD |
|---|---|---|---|---|
| L0 identical rebuild | done: `make check` gives both SHA-1s | done: `make builds-check`, [builds/](builds/README.md) | done: `make m1-check`, `make gfx-check`, `make samples-check` | not started (files extracted) |
| L1 every byte typed | done: code, data, free split; [pointer tables](symbols/pointers.csv) typed; all the data written as [tables and texts](symbols/data_layout.csv) | done, from the retail tables | S1, C and V done; M1 partial: music data decoded ([music.md](docs/music.md)) but not typed in the source | not started |
| L2 trace + observed | partial: 0<!--f:unresolved--> unresolved jumps; 48,518<!--f:covered--> addresses run in 8<!--f:coverage_runs--> [groups of MAME runs](coverage/README.md) (86.5<!--f:coverage_pct--> % of the traced instructions) | traced (0 unresolved jumps); played in MAME but not logged | M1 partial: traced, every sound code played in MAME | not started |
| L3 names | done: every routine named; 1,976<!--f:rom_names--> routines and tables named, tagged C / I | the names of the retail program, carried over | M1 partial: 94 names | not started |
| L4 RAM names applied | done: 325<!--f:ram_names--> names, every address the code uses except `$108000`, the base of a5; [object blocks](docs/objects.md) | done: same RAM names and addresses | not started | not started |
| L5 editable tree | done: 16 files, no address left as a number in the parts that ran; [moved build](HOW_TO_DISASSEMBLE.md) plays like the original in MAME | partial: split source, not moved | not started | not started |
| L6 understanding | partial: hidden content, enemies and bosses, [drawing](docs/drawing.md), scenery, scenes between the fights | not started | partial: sound codes, music, unused samples and instruments | not started |

Every address that ran in MAME was already in the static trace made without the MAME logs (2026-12-22).

The retail program is 56,061<!--f:instructions--> instructions with 9,351<!--f:labels--> labels.
Each byte is code (237,300<!--f:bytes_code-->), data (657,318<!--f:bytes_data-->) or free `$FF` fill
(153,958<!--f:bytes_free-->).

### Names by tag

C: confirmed (read in the code or seen in MAME). I: inferred (one name from a public reference is counted here). ?: doubt. "Ran": the routine started in a logged MAME run;
data and tables do not run, so that area has none. How they were checked: [SKILL.md](SKILL.md#verifying-routines-by-forcing-them-in-mame).

| ROM area | Addresses | C | I | ? | Total | Ran in MAME |
|---|---|---|---|---|---|---|
| Engine: main loop, game steps, objects, sprites, hits, palettes, texts, card | $000000-$00B2A3 | 271<!--f:tag_eng_c--> | 0<!--f:tag_eng_i--> | 0<!--f:tag_eng_q--> | 271<!--f:tag_eng_n--> | 222<!--f:tag_eng_r--> |
| Screens: bonus rounds, story, choice screens, endings, texts | $00B2A4-$0111B5, $03C45C-$03D2D9 | 510<!--f:tag_scr_c--> | 0<!--f:tag_scr_i--> | 0<!--f:tag_scr_q--> | 510<!--f:tag_scr_n--> | 477<!--f:tag_scr_r--> |
| Players | $0111B6-$01BBF9 | 251<!--f:tag_ply_c--> | 0<!--f:tag_ply_i--> | 0<!--f:tag_ply_q--> | 251<!--f:tag_ply_n--> | 239<!--f:tag_ply_r--> |
| Waves, scenery and effects | $01BBFA-$0283F1 | 395<!--f:tag_sce_c--> | 0<!--f:tag_sce_i--> | 0<!--f:tag_sce_q--> | 395<!--f:tag_sce_n--> | 324<!--f:tag_sce_r--> |
| Enemies, bosses and items | $0283F2-$03C45B | 472<!--f:tag_ene_c--> | 0<!--f:tag_ene_i--> | 0<!--f:tag_ene_q--> | 472<!--f:tag_ene_n--> | 405<!--f:tag_ene_r--> |
| Tables and data | $03D2DA-$0FFFFF | 76<!--f:tag_dat_c--> | 1<!--f:tag_dat_i--> | 0<!--f:tag_dat_q--> | 77<!--f:tag_dat_n--> | 0<!--f:tag_dat_r--> |
| **All of the 68000 program** |  | 1,975<!--f:tag_all_c--> | 1<!--f:tag_all_i--> | 0<!--f:tag_all_q--> | 1,976<!--f:tag_all_n--> | 1,667<!--f:tag_all_r--> |
| Work RAM | $100000-$10FFFF | 325<!--f:tag_ram_c--> | 0<!--f:tag_ram_i--> | 0<!--f:tag_ram_q--> | 325<!--f:tag_ram_n--> | |
| Sound program (Z80) | $0000-$6A37 of the M1 ROM | 94<!--f:tag_snd_c--> | 0<!--f:tag_snd_i--> | 0<!--f:tag_snd_q--> | 94<!--f:tag_snd_n--> | |

Findings so far:
- [Undocumented contents](docs/undocumented.md): a button code for 99 credits on the AES, a sound test, a palette editor, two sprite viewers, 21 hidden portraits and hidden 1-ups
- [Universe BIOS 4.0 guide](docs/unibios_guide.md): hidden tools, debug switches, level select, languages and 99 credits, with a picture of each step
- [Characters](docs/characters.md): a sheet of frames for each monster, boss and enemy, taken in the hidden viewer of the game
- [Enemies and bosses](docs/enemies.md): what each of the 238 behaviours does, how bosses choose, bosses that split in two, the last boss that breaks into 15 parts, and 27 behaviours never used (Eifflelyte taking its head off and growing a new body)
- [Unreached tiles](docs/unreached/README.md): 1,498 <!--f:tiles_never--> sprite tiles [never seen](docs/Unreached_tiles.png) and 1,251 <!--f:tiles_forced--> [seen only in forced runs](docs/Unreached_tiles_forced_only.png), with [frames in context](docs/unreached/unreached_in_context_1.png)
- [MVS and AES paths](docs/mvs_aes.md): what the program does differently on the home console
- [Debug switches](docs/debug_switches.md): the eight bits of `$100001`
- [Sound](docs/sound.md): three samples never played, the sound codes and the music of each place
- [Objects](docs/objects.md): the object and sprite blocks and what each field holds
- [Engrish](docs/engrish.md): mistakes in the texts, and the staff names

More pages on this game:
- [The two endings](docs/endings.md): a bad ending when the time runs out against the last boss in parts
- [Animations never played](docs/unreached/unused_animations.md): a Statue of Liberty that works but is placed nowhere, and what the full battles did not show
- [Memory card](docs/memory_card.md): what is saved, and how an edited save starts any battle or the ending
- [Languages](docs/languages.md): a Spanish version of the game, on the second page of the European operator settings, and the other names of the bosses in Japan
- [Music](docs/music.md): the format of the tunes, checked note by note in MAME, and why there is no hidden tune
- [Prototype and older revision](docs/prototype.md): what changed before the final game; both have their [own source](builds/README.md), with the same names and a list of every changed line
- [Battles and backgrounds](docs/screens.md): places, bosses and background numbers
- [Difficulty](docs/difficulty.md): energy, damage, grapples, charge times and speeds of the monsters and the bosses
- [Save states](docs/save_states.md): a script that makes one at every battle and boss, for one and two players
- [Special moves](docs/special_moves.md): three held-button moves per monster, by power level
- [Destructible elements and items](docs/scenery.md): what each one drops and triggers
- [How the picture is made](docs/drawing.md): sprites, backgrounds, camera, and the ground: lava, sand pits, high ground
- [Stage scripts](docs/stage_scripts.md): the scenes between the fights, line by line
- [Dead code](docs/dead_code.md): 90 places that nothing reaches
- [Grapples](docs/grapples.md): how the winner is chosen

## Program byte map
![Program byte map: code, palettes, pictures, backgrounds, free space](docs/rom_map.png)

No ROM, CD file or extracted asset is in this repository: they are SNK's. Use your own dumps.

## Sources and thanks

- [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly) and
  [SP-S2 BIOS disassembly](https://github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly): tools, method, BIOS names.
- [NeoGeoDev wiki](https://wiki.neogeodev.org/): hardware registers, BIOS calls, cartridge header.
- [MAME](https://www.mamedev.org/): emulation, and the checksums the dumps were compared with.
