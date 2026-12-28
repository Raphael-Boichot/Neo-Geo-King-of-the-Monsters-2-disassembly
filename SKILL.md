---
name: kotm2-disassembly
description: Work on the King of the Monsters 2 (Neo Geo) disassembly - what differs from the Sengoku 2 method, where the tables are, how to run and force the game in MAME.
---

# King of the Monsters 2: working notes

The method is the one of the kit shared by the eight games of the series; the [SKILL.md of Sengoku 2](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/SKILL.md)
explains it at length. This page holds the rules in short and what is particular to this game.

## Inputs (ask for them, never commit them)

The MAME `kotm2`, `kotm2a` and `kotm2p` sets, the system ROMs and track 1 of the CD: [docs/intake.md](docs/intake.md).

## Levels: one table per component

| Level | Meaning | Test |
|---|---|---|
| L0 | source rebuilds the file byte for byte | `make check` prints the SHA-1 |
| L1 | every byte typed: code, data (with row width), text, free | `make stats` |
| L2 | code proven by recursive descent (0 unresolved indirect jumps) and run in MAME | trace + `coverage/*.txt` |
| L3 | every routine and table named, tagged C / W / I / ? | `symbols/*.csv` |
| L4 | RAM, registers and object fields named in the source | `make ram-access` |
| L5 | editable tree: modules, no numeric ROM address, relocation run in MAME | `make relocate-mame` |
| L6 | understanding: written reference per subsystem | `docs/` |

State of each ROM: [ROADMAP.md](ROADMAP.md).

## Names

- Program: `Subject_WhatItDoes` (`Player_Jump`, `Palette_LoadSet`), British spelling, the same subject words in every game of the series.
- RAM: a letter for the size, then the name: `b` byte, `w` word, `l` long, `t` table or block (`bFightState`, `lCameraX`, `tBgQueue`).
- SNK's own words first: [docs/game_terms.md](docs/game_terms.md). No invented names.

## Hidden or genuine

What can be reached in at least one mode, home (AES) or arcade (MVS), is genuine: [menus](docs/menus.md), [codes](docs/codes.md). Hidden means reachable in neither:
[debug switches](docs/debug_switches.md), [undocumented contents](docs/undocumented.md).

## MVS facts

- Two P ROMs, 1 MB in all. The C ROM tile numbering is the same as Sengoku 2 (hole at 24576-32767).
- The random choices are bits of a mask picked by the frame counter, not a random generator ([docs/grapples.md](docs/grapples.md)).
- Players, enemies, scenery and items share the same $80-byte objects ([docs/objects.md](docs/objects.md)).

## Pitfalls

- Frame lists end at flag `$1000` or `$4000`; what follows is left-over data that looks like more frames.
- A tile in the video RAM but in no list has another writer: crushed ground (tile + 1), replaced background parts, or the NEO GEO logo of the
  system ROM.
- A script given to `-autoboot_script` has its own globals: write `_G.NAME` to set one that a `dofile`d script reads.

## Running and forcing the game in MAME

- Coin at frame 700, Start at 900, A at 1120 (game type) and 1400 (monster). Right at 1340 gives Atomic Guy, Left gives Cyber Woo.
  The player can move from about frame 2700.
- **Write RAM from frame 2600, not before**: `$100001` written during the boot stops the system ROM with WORK RAM ERROR.
- Invincibility: `$100001` = 2. It also changes how contacts work: refill the energy (`$101416`) instead to test grapples.
- The position of a player cannot be forced outside the screen: the game puts it back. To test a place in a stage, change the table of
  places in MAME's memory region `:cslot1:maincpu`, and call the result "forced".
- The system ROM writes patterns in the video RAM before frame 300: tile logs start after it (`TILE_FROM`).
- An empty log is not a result: look at a snapshot of the run first.

## Verifying routines by forcing them in MAME

Same method as in Sengoku 2. For each routine tagged I:

1. Look it up in the coverage logs. If it ran, read its code against its name, correct one or the other, tag it C.
2. If it never ran, find in the code what reaches it: callers, then the branch that leads to the call, then the values that take the branch.
3. If something does, force it from a save state with `tools/mame_force.lua` and tag it C with "forced" in the note.
4. If nothing does (address searched in the ROM as a long and as a branch target), name it `<Owner>_Unused*`, note "nothing reaches it (ROM searched)".
5. A table is checked by its reader: it is C when the reader ran and the values fit.

Result on 2026-12-22: 80 names went from I to C. 63 routines had already run and 16 tables were checked by their readers (one of them only in a forced run). Reading the code again corrected 6 names and the notes
of 6 more. One routine had to be forced. No routine is left that nothing reaches, apart from the known [dead code](docs/dead_code.md).

**Running it:** `mame kotm2 … -debug -debugger none -state_directory DIR -autoboot_script tools/mame_force.lua`, with a save state taken in a boss battle
(`tools/save_states.sh` makes one for every battle, [docs/save_states.md](docs/save_states.md)). About 30 s for
1,500 frames. The variables are listed at the top of the script.

Recipes:

- **Wall in a boss fight** (`Walker_GroundBehind`): `CREATE=06:06:100:80` makes a walker, and the breakpoint `bpset 307AC,temp0==0,{temp0=1;d0=1;g}` says once that a wall
  stops it. It turns round. Take the state of battle 2, 3 or 7: in the states of battles 1 and 5, `bBossFight` is still 0 and the branch is not taken.
- **A behaviour that expects a sprite** (`$69`): an object created directly in it is deleted at once, because it has no sprite. Create a walker (`06`), then change
  its behaviour: `NEXT=16:69:7A=3`. The pictures are then those of the walker's type, so they say nothing about how the unused enemy looked.
- **High ground** exists only in backgrounds 3 and 5. In battle 4, walkers at y `$50` to `$70` coming from the right meet its edge and turn round.

Names of RAM variables (28 checked on 2026-12-22, 6 corrected):

- Read every place that writes it and every branch that tests it, then log its changes in a battle with the screen mode and the energies beside it.
- The sign of a flag is easy to turn round: `bFightState` was called "freeze", but `$FF` is the fight and 0 or `$0F` stop the joystick. `bStateP1` = `$FF` is a player who
  plays, not one who does not.
- In a queue, the index the VBlank moves is the read index, even when the VBlank "writes" to the video memory.

Debugger traps:

- Numbers are hexadecimal, `a0` is the register: write `0A0` for the number, and `0xB…` for a number that starts with B.
- A second `bpset` on an address that has one is ignored: do not watch the address of a `FORCE` breakpoint.
- Watch the first byte of an instruction. An address in the middle of one never fires, and "never ran" is then wrong.
- "Never ran" from one state proves nothing: try the other battles first.

## Unreached tiles

- **The picture tables are complete and regular**, so the unreached tiles are found from the program, not from MAME runs
  ([docs/unreached](docs/unreached/README.md)). MAME tile logs then split what is left.
- **Unreached tiles are two lists**, `unreached_labels.csv` (never seen) and `forced_only.csv` (seen only in forced runs). Record `TILELOG=` in every
  verification run and update both with `make unused-tiles LOGS="--play ... --forced 'how' ..."`. Vary the seeds, and play
  with two players too: 50 more runs played 16 animations that the first 77 had missed.

## Naming the RAM (L4)

- `make ram-access` lists every work RAM address that the code uses. All are named in `symbols/ram.csv`, except `$108000`, the base of a5.

## Data as tables (L1)

- `game.json` describes the ROMs, `tools/layout_game.py` the layouts that only this game has and `game.mk` its own make targets.
- Do not run `make samples-table`: it would replace `m1/samples.csv`, which has notes written by hand.
- `symbols/data_layout.csv` gives the row of each data table and `tools/layout.py` writes it. All the data bytes are typed.

## Discipline

- Never call something unused from battles cut short, and change RAM in context (right monster, right stage). Pages say normal play, helped or forced.
- After a change: the `make` targets that depend on the files changed, then `make consistency` once before a commit. Do not run a check again when nothing it reads has changed.
- `make doubtful` must say 0 to read: each doubtful number gets a line with its reason in `tools/hints.txt`.
- Push only on the owner's order.
- When a subject is done, close it ("Left on purpose" in [ROADMAP.md](ROADMAP.md)): no new pass without a question.
- Keep the structure of the repositories of the series the same. A change to a shared tool goes back to the kit.
