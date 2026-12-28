# How the picture is made

Read in the code (C); the lines marked "MAME" were also checked while the game ran.

## Sprites

1. `Sprite_Animate` moves each sprite block to its next frame and asks for new tiles when the frame, the zoom or the side changed.
2. `SpriteList_BuildVisible` leaves out what is off the screen and sorts the rest by y, then by the depth +$46: the lowest on the screen
   is in front. `SpriteList_Build` does it for the scenes out of the game, by depth only: 256 depths, 7 blocks each.
3. The list stops at **140 hardware sprites** (columns of tiles). What does not fit is not drawn in that frame.
4. There are two banks of 140: hardware sprites 101 to 240 and 241 to 380. Each frame the program writes tiles, zoom and x in the bank that
   is hidden (`Sprite_WriteTiles`, `Sprite_WriteShape`), so it can work outside the vertical blank. In the blank, `SpriteList_Draw` only writes 140 y
   values to show the new bank and hides the other one. That is why a change of tiles is written twice (+$03 = 2).

Zoom goes from $0F to $FF. The columns share the horizontal zoom from the table at `$040C60`, so that the sum is right to the pixel. A sprite
below height 0 is cut from the bottom: monsters sink in water and sand this way, and Famardy and Eifflelyte grow with the zoom.

## Backgrounds

There are two planes, without the fix layer. Each column is a chain of 32 tiles, 512 pixels high.

| Plane | Hardware sprites | Columns | Copy in RAM |
|---|---|---|---|
| back | 1 to 32 | 32 | `tBg2Tiles` |
| front | 33 to 96 | 64 (1,024 pixels) | no name: it ends where `tBg2Tiles` starts |

- A background is a map of screens of 320 x 256 pixels (`Bg_Map1` for the front, `Bg_Map2` for the back, $100 bytes per background: 8 screens wide).
  A screen is 20 x 16 tiles in `Bg_Blocks`, 4 bytes per tile.
- While the camera moves, the new column or row is put in a queue (`tBgQueue`) and written in the blank, 32 at most per frame (`Bg_UploadQueue`). Only
  21 columns of each plane are shown at a time (`Bg_ShowColumns`).
- The heavy landings write the next tile number in place (`Bg_CrushGround`): the crushed tile always follows the good one in the ROM. A broken part
  of the background is replaced by one of the `Bg_Patches`.
- The two planes may move at different speeds (`Camera_FollowBack`).

The camera (`Camera_Follow`) goes to the average of the players, and of the bosses that have finished their way in, at up to 8 pixels per frame. `Camera_Quake` adds a table to its y: 24 steps, or 51 steps for a landing.

## Kinds of ground

`Bg_GetTerrain` reads the tile under a point in the video memory. `Bg_Terrain` gives a number to each tile and `Bg_TerrainFlags` its flags:

| Bits | Meaning | Backgrounds |
|---|---|---|
| 0 to 3 | can go up, down, left, right | all |
| 8 | shallow: ripples, foam or dust at the feet | 0, 2, 3, 4 |
| 9 | deep: the monster sinks by 16 pixels and keeps three quarters of its speed | 0, 1, 2 |
| 10 | hole: enemies fall, bosses fall and climb out | 1 |
| 8 and 11 | **lava: 1 point of energy every 4 seconds** (MAME) | 5, 6 |

Other ground effects:

- **High ground** (MAME): backgrounds 3 and 5 have a second map, one bit per 16 x 16 square (`tHighGround`, from `Bg_HighGroundCanyon` and `Bg_HighGroundLava`). Where
  the bit is set the ground is 48 pixels higher. The first notes called these bits holes, which was wrong: over 3,457 frames in battle 3, the
  standing player was at height 48 on every set bit and at 0 on every other. Breaking a cliff changes the map with the picture (`Bg_PatchHighGround`).
- **Sand pits** (MAME): the desert (background 4) has three, at x 160, 480 and 800. `Player_SandPull` draws a player who stands or walks
  slowly towards the nearest one. In the middle of the first two, the monster is caught (action $18) and enemy $25 grows out of the ground. A
  player who cannot be hit is not caught.

## Hits

One player is tested per frame (`Hit_Update`): player 1 and the first boss on even frames, player 2 and the second boss on odd ones. A sprite hits when
its attack box, open during the frames with bit 13, meets the body box of another. Contact between two bodies on the ground at full size starts
a [grapple](grapples.md).

## Effects

Sixteen objects show the effects (`Fx_UpdateAll`), 23 of them:

| $ | Effect |
|---|---|
| 00 | nothing |
| 01 | star of a hit |
| 02 | four pieces thrown by a heavy landing |
| 03 | ripples, foam or dust at the feet, for each player and boss |
| 04, 05 | dust of crushed ground, splash of a piece |
| 06 | walls of rock that go up during the fall into the hide-out |
| 07 | clouds, after the whirlwind |
| 08 | two puffs of dust |
| 09 | the whirlwind of the desert that takes the players away |
| 0A | a part of a building explodes |
| 0B, 15 | bubbles |
| 0C | Clawhead bursts through the rock of battle 3 |
| 0D | the rock around Aqua Slug breaks up |
| 0E | the HURRY UP! sign with its arrow. After 20 seconds without moving on, a column of light falls on a player (enemy $22) |
| 0F | eight small pieces from the player |
| 10, 11, 12 | explosions, balls of fire and falling pieces of the last picture |
| 13 | a list of sounds |
| 14 | title, name and MONSTER'S DATA cards of the attract mode |
| 16 | one splash |
