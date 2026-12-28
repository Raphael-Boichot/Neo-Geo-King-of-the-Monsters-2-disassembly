# Characters (retail program)

One sheet per object type (`+2` of an [object](objects.md)): the monsters, the bosses, the enemies, then the items, effects and screens. Types `$30` and above are
the [scenery](scenery.md). Click the number of actions to open the sheet.

## How the sheets were made (C, forced)

The game has a hidden viewer that shows any type and action ([hidden tools](undocumented.md)). `tools/mame_type_view.lua` opens it from a save state in a boss battle,
writes the type and the action, hides the background and takes a picture. The backdrop and the white colour of the numbers are changes made for the pictures.

- Each action is shown once, by one still in the middle of its animation, as a full 320x224 frame, three per row.
- Actions with the same animation as an earlier one of the same type, and actions that draw nothing, are left out.
- The first column of numbers is the type above the action. The other numbers are the viewer's own.
- Being in a sheet does not mean that the game shows it: see [animations never played](unreached/unused_animations.md). These runs showed no tile that was new to the
  [two lists of unreached tiles](unreached/README.md).

To make them again: `python3 tools/type_sheets.py list` gives what to ask for, `tools/mame_type_view.lua` takes the pictures, `python3 tools/type_sheets.py sheets` and
`page` build the sheets and the table below.

## The types

The game names the monsters and the bosses. The other names only say what the picture looks like (I), because the game never names its small enemies.
SNK's manual names twelve of them: [names](game_terms.md#small-enemies).
Types `$28` to `$2B` are left out: `$28` and `$2A` are the same tables as `$2E`, `$29` and `$2B` the same as `$2F`.
Names and settings are in [`symbols/sprite_types.csv`](../symbols/sprite_types.csv); places and energy of each enemy are in the [enemy table](enemy_table.md).

<!-- table -->
| Type | Name | Kind | Tag | Actions | Picture |
|---|---|---|---|---:|---|
| `$00` | Super Geon | player | C | [80](characters/sheets/00_Super_Geon.png) | ![Super Geon](characters/00_Super_Geon.png) |
| `$01` | Atomic Guy | player | C | [80](characters/sheets/01_Atomic_Guy.png) | ![Atomic Guy](characters/01_Atomic_Guy.png) |
| `$02` | Cyber Woo | player | C | [96](characters/sheets/02_Cyber_Woo.png) | ![Cyber Woo](characters/02_Cyber_Woo.png) |
| `$03` | Clawhead | boss | C | [54](characters/sheets/03_Clawhead.png) | ![Clawhead](characters/03_Clawhead.png) |
| `$04` | Huge Frogger | boss | C | [57](characters/sheets/04_Huge_Frogger.png) | ![Huge Frogger](characters/04_Huge_Frogger.png) |
| `$05` | Aqua Slug | boss | C | [61](characters/sheets/05_Aqua_Slug.png) | ![Aqua Slug](characters/05_Aqua_Slug.png) |
| `$06` | Eifflelyte | boss | C | [62](characters/sheets/06_Eifflelyte.png) | ![Eifflelyte](characters/06_Eifflelyte.png) |
| `$07` | Beetle Master | boss | C | [63](characters/sheets/07_Beetle_Master.png) | ![Beetle Master](characters/07_Beetle_Master.png) |
| `$08` | Lavicus | boss | C | [77](characters/sheets/08_Lavicus.png) | ![Lavicus](characters/08_Lavicus.png) |
| `$09` | Famardy | boss | C | [37](characters/sheets/09_Famardy.png) | ![Famardy](characters/09_Famardy.png) |
| `$0A` | One-eyed walker | enemy | I | [8](characters/sheets/0A_One-eyed_walker.png) | ![One-eyed walker](characters/0A_One-eyed_walker.png) |
| `$0B` | Green shell mound | enemy | I | [9](characters/sheets/0B_Green_shell_mound.png) | ![Green shell mound](characters/0B_Green_shell_mound.png) |
| `$0C` | Biting plant | enemy | I | [13](characters/sheets/0C_Biting_plant.png) | ![Biting plant](characters/0C_Biting_plant.png) |
| `$0D` | Sun face | enemy | I | [6](characters/sheets/0D_Sun_face.png) | ![Sun face](characters/0D_Sun_face.png) |
| `$0E` | Jellyfish | enemy | I | [7](characters/sheets/0E_Jellyfish.png) | ![Jellyfish](characters/0E_Jellyfish.png) |
| `$0F` | Finned skull | enemy | I | [8](characters/sheets/0F_Finned_skull.png) | ![Finned skull](characters/0F_Finned_skull.png) |
| `$10` | Shell worm | enemy | I | [11](characters/sheets/10_Shell_worm.png) | ![Shell worm](characters/10_Shell_worm.png) |
| `$11` | Three-eyed car | enemy | I | [7](characters/sheets/11_Three-eyed_car.png) | ![Three-eyed car](characters/11_Three-eyed_car.png) |
| `$12` | Green ghoul | enemy | I | [7](characters/sheets/12_Green_ghoul.png) | ![Green ghoul](characters/12_Green_ghoul.png) |
| `$13` | Blowfish | enemy | I | [7](characters/sheets/13_Blowfish.png) | ![Blowfish](characters/13_Blowfish.png) |
| `$14` | Winged slug | enemy | I | [7](characters/sheets/14_Winged_slug.png) | ![Winged slug](characters/14_Winged_slug.png) |
| `$15` | Clawed face | enemy | I | [7](characters/sheets/15_Clawed_face.png) | ![Clawed face](characters/15_Clawed_face.png) |
| `$16` | Laughing skull | enemy | I | [7](characters/sheets/16_Laughing_skull.png) | ![Laughing skull](characters/16_Laughing_skull.png) |
| `$17` | Flying brain | enemy | I | [4](characters/sheets/17_Flying_brain.png) | ![Flying brain](characters/17_Flying_brain.png) |
| `$18` | Blue jet | enemy | I | [17](characters/sheets/18_Blue_jet.png) | ![Blue jet](characters/18_Blue_jet.png) |
| `$19` | Tank | enemy | I | [14](characters/sheets/19_Tank.png) | ![Tank](characters/19_Tank.png) |
| `$1A` | Submarine | enemy | I | [21](characters/sheets/1A_Submarine.png) | ![Submarine](characters/1A_Submarine.png) |
| `$1B` | Submarine facing right | enemy | I | [14](characters/sheets/1B_Submarine_facing_right.png) | ![Submarine facing right](characters/1B_Submarine_facing_right.png) |
| `$1C` | Turret | enemy | I | [3](characters/sheets/1C_Turret.png) | ![Turret](characters/1C_Turret.png) |
| `$1D` | Flat turret | enemy | I | [5](characters/sheets/1D_Flat_turret.png) | ![Flat turret](characters/1D_Flat_turret.png) |
| `$1E` | Column of light | effect | I | [6](characters/sheets/1E_Column_of_light.png) | ![Column of light](characters/1E_Column_of_light.png) |
| `$1F` | Red helicopter | enemy | I | [14](characters/sheets/1F_Red_helicopter.png) | ![Red helicopter](characters/1F_Red_helicopter.png) |
| `$20` | Small robot | enemy | I | [4](characters/sheets/20_Small_robot.png) | ![Small robot](characters/20_Small_robot.png) |
| `$21` | Green airship | enemy | I | [22](characters/sheets/21_Green_airship.png) | ![Green airship](characters/21_Green_airship.png) |
| `$22` | Jets in formation | enemy | I | [8](characters/sheets/22_Jets_in_formation.png) | ![Jets in formation](characters/22_Jets_in_formation.png) |
| `$23` | Warship | enemy | I | [15](characters/sheets/23_Warship.png) | ![Warship](characters/23_Warship.png) |
| `$24` | Jets in formation 2 | enemy | I | [10](characters/sheets/24_Jets_in_formation_2.png) | ![Jets in formation 2](characters/24_Jets_in_formation_2.png) |
| `$25` | Famardy in parts | boss | C | [9](characters/sheets/25_Famardy_in_parts.png) | ![Famardy in parts](characters/25_Famardy_in_parts.png) |
| `$26` | Pieces of Famardy | effect | I | [13](characters/sheets/26_Pieces_of_Famardy.png) | ![Pieces of Famardy](characters/26_Pieces_of_Famardy.png) |
| `$27` | Pieces of the bosses | effect | I | [55](characters/sheets/27_Pieces_of_the_bosses.png) | ![Pieces of the bosses](characters/27_Pieces_of_the_bosses.png) |
| `$2C` | Hidden portraits | item | I | [20](characters/sheets/2C_Hidden_portraits.png) | ![Hidden portraits](characters/2C_Hidden_portraits.png) |
| `$2D` | Items and portraits | item | I | [32](characters/sheets/2D_Items_and_portraits.png) | ![Items and portraits](characters/2D_Items_and_portraits.png) |
| `$2E` | Effects | effect | I | [68](characters/sheets/2E_Effects.png) | ![Effects](characters/2E_Effects.png) |
| `$2F` | Screens and titles | screen | I | [124](characters/sheets/2F_Screens_and_titles.png) | ![Screens and titles](characters/2F_Screens_and_titles.png) |
<!-- end of table -->
