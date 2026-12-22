---
name: kotm2-disassembly
description: Work on the King of the Monsters 2 (Neo Geo) disassembly - what differs from the Sengoku 2 method, where the tables are, how to run and force the game in MAME.
---

# King of the Monsters 2: working notes

The method (levels L0-L6, evidence tags, tracer, forcing recipes, pitfalls) is the
[SKILL.md of the Sengoku 2 disassembly](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly/blob/main/SKILL.md): read it first.
This page only holds what is particular to this game.

## What is different from Sengoku 2

- Two P ROMs, 1 MB in all. The C ROM tile numbering is the same as Sengoku 2 (hole at 24576-32767).
- **The picture tables are complete and regular**, so the unreached tiles are found from the program, not from MAME runs
  ([docs/unreached](docs/unreached/README.md)). MAME tile logs then split what is left.
- **Unreached tiles are two lists**, `unreached_labels.csv` (never seen) and `forced_only.csv` (seen only in forced runs). Record `TILELOG=` in every
  verification run and update both with `make unused-tiles LOGS="--play ... --forced 'how' ..."`. Vary the seeds, and play
  with two players too: 50 more runs played 16 animations that the first 77 had missed.
- A script given to `-autoboot_script` has its own globals: write `_G.NAME` to set one that a `dofile`d script reads.
- The random choices are bits of a mask picked by the frame counter, not a random generator ([docs/grapples.md](docs/grapples.md)).
- Players, enemies, scenery and items share the same $80-byte objects ([docs/objects.md](docs/objects.md)).

## Running it in MAME

- Coin at frame 700, Start at 900, A at 1120 (game type) and 1400 (monster). Right at 1340 gives Atomic Guy, Left gives Cyber Woo.
  The player can move from about frame 2700.
- **Write RAM from frame 2600, not before**: `$100001` written during the boot stops the system ROM with WORK RAM ERROR.
- Invincibility: `$100001` = 2. It also changes how contacts work: refill the energy (`$101416`) instead to test grapples.
- The position of a player cannot be forced outside the screen: the game puts it back. To test a place in a stage, change the table of
  places in MAME's memory region `:cslot1:maincpu`, and call the result "forced".
- The system ROM writes patterns in the video RAM before frame 300: tile logs start after it (`TILE_FROM`).
- An empty log is not a result: look at a snapshot of the run first.

## Pitfalls

- Frame lists end at flag `$1000` or `$4000`; what follows is left-over data that looks like more frames.
- A tile in the video RAM but in no list has another writer: crushed ground (tile + 1), replaced background parts, or the NEO GEO logo of the
  system ROM.
