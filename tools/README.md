# Tools

The shared kit (version 9) of the [eight games of the series](../README.md) is here, with the tools that only this game needs. The kit was merged from this
repository and the [Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly), themselves adapted from the SP-S2 BIOS disassembly
(same author). Its tools read what belongs to one game in `game.json` (keys in `config.py`), so they are the same in every repository.

## Shared kit

| Tool | What it does |
|---|---|
| `romtool.py` | swap MAME order and 68000 order, check a SHA-1 |
| `trace.py`, `hints.txt` | recursive-descent tracer and its hand corrections |
| `gen_source.py`, `symbols.py` | write `src/` from the trace and the names, until the rebuild is identical |
| `stats.py`, `missed.py`, `ram_access.py` | counts, untraced code seen in MAME, work RAM accesses |
| `check_repo_consistency.py`, `hooks/pre-push` | checks before a push (`git config core.hooksPath tools/hooks`) |
| `mame_coverage.sh`, `mame_trace.lua`, `mame_run.lua`, `mame_inputs.lua` | traced and fast MAME runs |
| `mame_bot.lua` | `BOT=1`: seeded random player, `P2=1` for two players |
| `merge_shots.py` | merges full-size MAME frames for the docs |
| `tile_sheet.py` | tiles by number, to a PNG sheet |
| `layout.py` | rows of the data tables for `gen_source.py`, from `symbols/data_layout.csv` |
| `mame_tiles.lua` | `TILELOG`: sprite tiles displayed during a run |
| `gen_m1.py`, `z80dis.py` | `make m1-source`: write `m1/m1.asm` from the sound program and `m1/names.csv` |
| `music.py` | `make music`: walks every tune and writes [docs/music_table.md](../docs/music_table.md); `--dump` prints a tune, `--compare` checks it against MAME |
| `gfx.py` | S1 and C ROMs to indexed PNG sheets and back (`make gfx-source`, `make gfx-check`) |
| `samples.py` | V ROMs cut along `m1/samples.csv`, with WAV copies, and back (`make samples-source`, `make samples-check`) |
| `mame_blockcov.lua` | fast coverage: one breakpoint per instruction, same result as the full trace, about 40 times faster |
| `port.py` | source of the older revision and the prototype: aligns them with the retail program, moves the names, rebuilds, lists the changes (`make builds-source`) |
| `relocate.py` | test build with every module moved by 16 bytes, to find addresses left as numbers (`make relocate`, `make relocate-mame`) |
| `mame_romreads.lua` | logs every program word read as data, with the instruction that reads it |
| `mame_sound_test.lua` | plays a list of sound codes one by one and logs the notes, samples and length of each |
| `mame_music_log.lua` | plays one tune alone and logs each note that reaches the YM2610, for `music.py --compare` |
| `ngcd_extract.py`, `spr_match.py` | CD files; `.SPR` tiles against the C ROMs (`make ngcd-files`, `make spr-map`) |
| `config.py` | settings of the game, from `game.json` |
| `intake.py`, `adopt.py` | identify the dumps with MAME's list and write `game.json`; settings of the two games older than the kit (done once) |
| `build.py` | joins, assembles and compares the ROMs, for the Makefile |
| `hidden.py` | `make hidden`: candidates for debug switches, menus and codes |
| `doubtful_labels.py` | `make doubtful`: labels that may be plain numbers |
| `mame.py` | `make cover`, and one run per bit of a switch (`probe`) |
| `unused_sheets.py` | `make unused`: the unused graphics, raw and in colour |
| `sound_setup.py`, `sample_table.py`, `music_text.py` | set up the sound program; cut of the samples from its records; music of the Alpha Denshi driver (another game) |
| `common_names.py`, `shared_code.py`, `bank_source.py` | names and code common to several games; program ROMs switched at `$200000` (not in this game) |

## Tools of this game

| Tool | What it does |
|---|---|
| `layout_game.py`, `check_game.py`, `unused_game.py`, `../game.mk` | what the kit reads for this game only: record formats of the data tables, checks, frames of the unused graphics, targets of the Makefile |
| `mame_watchmode.lua` | fast run: logs changes of RAM words (`WORDS`, default the screen mode) with a snapshot |
| `dead_code.py` | `make dead-code`: code that nothing reaches |
| `scenery.py` | `make scenery`: lists of destructible elements and their items |
| `stage_scripts.py` | `make stage-scripts`: scripts of the scenes between the fights |
| `enemies.py` | `make enemies`: behaviours, bosses, enemy types, placed enemies and waves ([docs/enemy_table.md](../docs/enemy_table.md)) |
| `unreached_callers.py` | `make unreached-callers`: code that can show each group of unreached tiles ([docs/unreached/callers.md](../docs/unreached/callers.md)) |
| `unused_tiles.py` | `make unused-tiles`: tiles never seen and tiles seen only in forced runs, updated with new tile logs, and their sheets |
| `unused_pictures.py` | `make unused-pictures`: pictures that no action asks for, and their frames |
| `unused_actions.py` | `make unused-actions`: animations that no MAME run displayed |
| `mame_actions.lua` | `ACTLOG`, `ENELOG`: animations and enemy routines played during a run |
| `mame_battle.lua` | bot that fights the battles to the end, with or without help |
| `mame_force_action.lua` | shows chosen animations on their own monster (forced) |
| `mame_force.lua` | starts from a save state, creates objects, changes registers, and logs which watched routines ran (forced) |
| `mame_picture_view.lua` | shows any picture in the hidden sprite viewer (forced) |
| `mame_type_view.lua`, `type_sheets.py` | every action of a type in the hidden viewer (forced), and the sheets of [docs/characters.md](../docs/characters.md) |
| `mame_unibios_guide.lua` | plays a list of buttons on the AES driver with the Universe BIOS 4.0, menus included ([docs/unibios_guide.md](../docs/unibios_guide.md)) |
| `collapse_gif.sh`, `mame_collapse.lua` | films the Twin Towers (`docs/screens/twin_towers.gif`) or the unplaced Statue of Liberty being knocked down; needs the save states |
| `mame_frogger_statue.lua` | gives Huge Frogger the second sprite that the game never gives him, so that the program shows the statue in his hand (`docs/screens/frogger_statue.gif`) |
| `save_states.sh`, `mame_save_states.lua`, `mame_state_check.lua` | save states at every battle for one and two players, and their check; `MONSTER=0/1/2` chooses the monster ([docs/save_states.md](../docs/save_states.md)) |
| `mame_grapple.lua` | wins grapples with a boss again and again (helped), to see every pose of a thrown boss ([docs/unreached](../docs/unreached/README.md#unclear-pictures-the-owners-opinion)) |
| `mame_advance.lua` | goes through the whole game with the debug switches, with pictures of each battle |
| `compare_builds.py` | `make compare-builds`: enemy delays, places and items that the older revision and the prototype have different |
| `names_from_tables.py` | adds a name for each routine of the numbered tables (behaviours, steps, items...) to `symbols/rom_names.csv` |
| `mame_behaviours.lua` | logs which enemy or boss uses which behaviour number (`docs/behaviours_seen.csv`) |
| `mame_behaviour_view.lua` | pictures of single behaviours of a boss or an enemy, started by hand from a save state (`docs/enemies.md`) |
| `card_stage.py` | changes the battle in a memory card save (level select) |
| `rom_map.py` | `make rom-map`: the byte map of the program |
