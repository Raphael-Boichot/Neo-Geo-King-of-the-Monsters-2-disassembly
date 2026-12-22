# Who can show the unreached tiles

`make unreached-callers` lists, for each group of the two lists of [unreached tiles](README.md), the code that can ask for it: [callers.csv](callers.csv).
`*` after an address means that no run of [coverage/](../../coverage/README.md) executed it.

- **Actions `TT:AA`** (sprite type, action): the code writes the action number in +$04 of the sprite block. The script lists the instructions that write
  this number as a constant, in the parts of the program that handle this type. The type is not visible in the instruction, so a site is a lead, not a proof (I).
- **`picture NNN`**: no action asks for them, so no code can show them except the hidden sprite viewer (C, [why](README.md#pictures-that-no-action-asks-for-c)).
- **background**: ground tiles, changed by `Bg_CrushGround` when a heavy object steps on them (C).
- **-**: tiles that nothing in the program refers to (C).

## Results (2026-12-22)

- **Actions that nothing asks for by a constant (I):** Huge Frogger $19, $44, $47 and $48, Beetle Master $06 and $33, Famardy $38. An action can also come from a table
  or a sum, so these are not proven unused: Beetle Master $06 did play once ([animations](unused_animations.md)).
- **Buildings carried by a monster ($0E):** no constant either, because the number is a sum: $0C plus the number of the monster.
- **Panel $29: $3C:** the coloured THE NEXT THING; `Select_GameTypeMark` (`$00E2E8`) skips its place, so only the grey copy is shown ([README](README.md#unclear-pictures-the-owners-opinion)).
- **Item $2D: $40 and $41:** the sites found belong to players, bosses and scenery, so probably none of them is for these types (I).
