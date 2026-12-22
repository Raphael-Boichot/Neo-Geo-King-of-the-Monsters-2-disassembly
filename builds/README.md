# The two other programs

The older revision (`kotm2a`) and the prototype (`kotm2p`), with the names of the retail program. Both rebuild their dumps byte for byte: `make builds-check`.

| Folder | What it holds |
|---|---|
| `src/` | the source files that differ from [../src](../src); the assembler takes the others there |
| `changes.diff` | what changed, line by line: `-` retail, `+` this build. Comments are left out |
| `map.csv` | where each part of the retail program is in this build (`shift` in bytes) |

- [Older revision: changes](kotm2a/changes.diff), short: 247 lines.
- [Prototype: changes](kotm2p/changes.diff), 1,348 lines. What they mean for the player is in [docs/prototype.md](../docs/prototype.md).

Labels keep the address of the retail program, so `loc_00A7F2` is the same place in the three sources. The address at the end of a line is the one of the build.
A label that ends with `a` or `p` exists only in that build.

These files are generated (`make builds-source`, tool [port.py](../tools/port.py)). Names go in `symbols/`, never here.
