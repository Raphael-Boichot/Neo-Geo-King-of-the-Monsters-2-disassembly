---
name: kotm2-disassembly
description: Work on the King of the Monsters 2 (Neo Geo) disassembly - what differs from the Sengoku 2 method, where the tables are, how to run and force the game in MAME.
---

# King of the Monsters 2: working notes

Same sections as the [SKILL.md of the Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/SKILL.md), which
holds the full method: read it first. This page only holds what is particular to this game.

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
| L5 | editable tree: modules, no numeric ROM address, relocation run in MAME | `make relocate` |
| L6 | understanding: written reference per subsystem | `docs/` |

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

## Unreached tiles

- **The picture tables are complete and regular**, so the unreached tiles are found from the program, not from MAME runs
  ([docs/unreached](docs/unreached/README.md)). MAME tile logs then split what is left.
- **Unreached tiles are two lists**, `unreached_labels.csv` (never seen) and `forced_only.csv` (seen only in forced runs). Record `TILELOG=` in every
  verification run and update both with `make unused-tiles LOGS="--play ... --forced 'how' ..."`. Vary the seeds, and play
  with two players too: 50 more runs played 16 animations that the first 77 had missed.

## Naming the RAM (L4)

- `make ram-access` lists every work RAM address that the code uses. All are named in `symbols/ram.csv`, except `$108000`, the base of a5.

## Data as tables (L1)

- `symbols/data_layout.csv` gives the row of each data table and `tools/layout.py` writes it. All the data bytes are typed.

## Discipline

- Never call something unused from battles cut short, and change RAM in context (right monster, right stage). Pages say normal play, helped or forced.
- `make source`, `make builds-source`, all the `*-check` targets and `make consistency` before a commit; then push to `main` (owner's rule for this project).
- Look at what is new in the Sengoku 2 repository before a new stage, and keep the structure of the two repositories the same.
