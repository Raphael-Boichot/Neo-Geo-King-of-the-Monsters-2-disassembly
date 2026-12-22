# Neo-Geo-King-of-the-Monsters-2-disassembly
Disassembly of King of the Monsters 2 Neo Geo game, AES/MVS and NGCD versions, work in progress.

Everything below is machine generated. The layout, tools and method are those of the
[Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly); the plan is in
[ROADMAP.md](ROADMAP.md), the working notes in [SKILL.md](SKILL.md), the practical guide in [HOW_TO_DISASSEMBLE.md](HOW_TO_DISASSEMBLE.md), what the
dumps are in [docs/intake.md](docs/intake.md).

## Status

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

C: read in the code or seen in MAME. I: inferred (one name from a public reference is counted here). "Ran": the routine started in a logged MAME run;
data and tables do not run, so the last area has none.

| ROM area | C | I | Ran in MAME | Total |
|---|---|---|---|---|
| Engine: main loop, game steps, objects, sprites, hits, palettes, texts, card | 254<!--f:tag_eng_c--> | 17<!--f:tag_eng_i--> | 222<!--f:tag_eng_r--> | 271<!--f:tag_eng_n--> |
| Screens: bonus rounds, story, choice screens, endings, texts | 499<!--f:tag_scr_c--> | 11<!--f:tag_scr_i--> | 477<!--f:tag_scr_r--> | 510<!--f:tag_scr_n--> |
| Players | 244<!--f:tag_ply_c--> | 7<!--f:tag_ply_i--> | 239<!--f:tag_ply_r--> | 251<!--f:tag_ply_n--> |
| Waves, scenery and effects | 388<!--f:tag_sce_c--> | 7<!--f:tag_sce_i--> | 324<!--f:tag_sce_r--> | 395<!--f:tag_sce_n--> |
| Enemies, bosses and items | 443<!--f:tag_ene_c--> | 29<!--f:tag_ene_i--> | 405<!--f:tag_ene_r--> | 472<!--f:tag_ene_n--> |
| Tables and data | 67<!--f:tag_dat_c--> | 10<!--f:tag_dat_i--> | 0<!--f:tag_dat_r--> | 77<!--f:tag_dat_n--> |
| **All** | 1,895<!--f:tag_all_c--> | 81<!--f:tag_all_i--> | 1,667<!--f:tag_all_r--> | 1,976<!--f:tag_all_n--> |

Findings so far:
- [Undocumented contents](docs/undocumented.md): a button code for 99 credits on the AES, a sound test, a palette editor, two sprite viewers, 21 hidden portraits and hidden 1-ups
- [The two endings](docs/endings.md): a bad ending when the time runs out against the last boss in parts
- [Enemies and bosses](docs/enemies.md): what each of the 238 behaviours does, how bosses choose, bosses that split in two, the last boss that breaks into 15 parts, and 27 behaviours never used (Eifflelyte taking its head off and growing a new body)
- [Animations never played](docs/unreached/unused_animations.md): a Statue of Liberty that works but is placed nowhere, and what the full battles did not show
- [Unreached tiles](docs/unreached/README.md): 1,498 <!--f:tiles_never--> sprite tiles [never seen](docs/Unreached_tiles.png) and 1,251 <!--f:tiles_forced--> [seen only in forced runs](docs/Unreached_tiles_forced_only.png), with [frames in context](docs/unreached/unreached_in_context_1.png)
- [Memory card](docs/memory_card.md): what is saved, and how an edited save starts any battle or the ending
- [Languages](docs/languages.md): a Spanish version of the game, on the second page of the European operator settings
- [Sound](docs/sound.md): three samples never played, the sound codes and the music of each place
- [Music](docs/music.md): the format of the tunes, checked note by note in MAME, and why there is no hidden tune
- [Prototype and older revision](docs/prototype.md): what changed before the final game; both have their [own source](builds/README.md), with the same names and a list of every changed line
- [Battles and backgrounds](docs/screens.md): places, bosses and background numbers
- [Special moves](docs/special_moves.md): three held-button moves per monster, by power level
- [Destructible elements and items](docs/scenery.md): what each one drops and triggers
- [How the picture is made](docs/drawing.md): sprites, backgrounds, camera, and the ground: lava, sand pits, high ground
- [Stage scripts](docs/stage_scripts.md): the scenes between the fights, line by line
- [Dead code](docs/dead_code.md): 90 places that nothing reaches
- [Grapples](docs/grapples.md): how the winner is chosen
- [MVS and AES paths](docs/mvs_aes.md): what the program does differently on the home console
- [Engrish](docs/engrish.md): mistakes in the texts, and the staff names
- [Debug switches](docs/debug_switches.md): the eight bits of `$100001`

## Program byte map
![Program byte map: code, palettes, pictures, backgrounds, free space](docs/rom_map.png)

No ROM, CD file or extracted asset is in this repository: they are SNK's. Use your own dumps.

## Sources and thanks

- [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly) and
  [SP-S2 BIOS disassembly](https://github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly): tools, method, BIOS names.
- [NeoGeoDev wiki](https://wiki.neogeodev.org/): hardware registers, BIOS calls, cartridge header.
- [MAME](https://www.mamedev.org/): emulation, and the checksums the dumps were compared with.
