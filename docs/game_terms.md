# Names used in the game and in SNK's manual

Source: the Japanese manual of the cartridge for the home console (NGH-039, © 1992 SNK, 24 pages, scan given by the owner), read 2026-12-28. It speaks of a ROM cartridge and
of the AES only, so it is not the manual of the Neo Geo CD version. Only names and facts are taken from it. The manual is in Japanese: names between quotation marks are
translations or readings made here. Tags: W the manual says it, C also checked in the program or in MAME, I matched by eye.

The program and these pages keep the names of the Western version, which the game itself shows.

## Monsters

| Type | Name | In Japanese | Kind | Height, weight (W) |
|---|---|---|---|---|
| `$00` | Super Geon | スーパージオン | power | 112 m, 132,000 t |
| `$01` | Atomic Guy | アトミックガイ | speed | 98 m, 126,000 t |
| `$02` | Cyber Woo | サイバーウー | balance | 90 m, 180,000 t |

The manual says that Super Geon is slower than the two others, and that Atomic Guy was Astro Guy in the first game.

## Moves (W)

| Input | Super Geon | Atomic Guy | Cyber Woo |
|---|---|---|---|
| A | "scratch" (引っかき) | Atomic Punch | "rolling head butt" (ローリング頭突き) |
| B | Tail Hammer | Atomic Kick | Swing Kick |
| C, then A in the air | Body Ball Bomb | Elbow Saber | Heavy Hip Attack |
| A in a grapple | "deadly back drop" (必殺背面落とし) | Front Suplex | Body Lift |
| B in a grapple | "tear with the teeth" (食いちぎり) | "hyper electric shock" (ハイパー電撃) | "homing missile" (誘導ミサイル) |
| A held, no P ("normal") | Geo Sword | Atomi Cutter | Rocket Punch |
| A held, one P ("second power") | Snake Fire | "Neo Geo beam" (ネオジオ光線) | "wave motion gun" (波動砲) |
| A held, two P ("full power") | Earthquake | Megaton Thunder | Dual Attack |

A new move takes button A and the older ones slide to B, then to C: the program does the same (C, [special moves](special_moves.md)). The Geo Sword can be thrown with B (W; the
second attack was read in the code, not seen).

## Bosses

The manual shows only three, with the Japanese names. All seven pairs of names are in the program (C, [languages](languages.md)).

| Name | In Japan | In the manual | Height, weight (W) |
|---|---|---|---|
| Huge Frogger | HUGE KEAL | HUGE KEAL フュージキール | 142 m, 111,000 t |
| Eifflelyte | HORN DU OUT | HORN DU OUT ホーンデュアウト | up to 149 m, up to 107,000 t: both change |
| Clawhead | YAMAMORDON | YAM A MORDON ヤムァモードン | 150 m, 140,000 t |

The others are Aqua Slug (SACK EYES), Beetle Master (KILI·KILI), Lavicus (EAT WOW) and Famardy (KING FAMARDY). The manual names King Famardy in a text but does not show it.

## Small enemies

The game never names them. The manual names twelve; each was matched with its [sheet](characters.md) by the drawing (I). The names of the sheets stay plain descriptions.

| Type | Name of the sheet | In the manual (W) |
|---|---|---|
| `$0A` | One-eyed walker | I.T.O |
| `$0B` | Green shell mound | "Gapurin" (ガプリン) |
| `$0C` | Biting plant | Sandworm (サンドワーム) |
| `$0E` | Jellyfish | "Lucky Water" (ラッキーウォーター) |
| `$0F` | Finned skull | "Hiresame" (ヒレサメ, fin and shark) |
| `$10` | Shell worm | P-Head (P-ヘッド) |
| `$18` | Blue jet | jet fighter "Super Ando" (スーパーアンドー) |
| `$19` | Tank | heavy tank "Mad Cannon" (マッドキャノン) |
| `$1A`, `$1B` | Submarine | nuclear submarine "Sea Monkey" (シーモンキー) |
| `$1F` | Red helicopter | combat helicopter "Scanner HH2" (スキャナーHH2) |
| `$20` | Small robot | light armoured suit "Art Box" (アートボックス) |
| `$21` | Green airship | fighter-bomber "Thunder Hawk 2" (サンダーホーク2号) |

The first six are aliens, the others belong to the humans, who fight both sides.

## Items

| Item | In the manual (W) | In the program |
|---|---|---|
| 1 | Power Up | C, [items](scenery.md) |
| 2 | Power Down: the maximum energy falls too | C. The manual adds that no special move is left; the program goes back to level 0, where move 1 still works |
| 3, 4, 5 | small, medium and large Life | +8, +24, +40 |
| 6, 7, 8 | 100, 500, 1000 | C |
| 9 | Bomb: explodes at the first contact, large damage | it explodes (C); the damage was not measured |
| `$0A` | 1UP | C |
| `$0B` to `$1A` | Roulette: unknown until it is touched | one of 16 items from a table |

## Rules and buttons

| The manual says (W) | In the program |
|---|---|
| Select pauses the game | C, [menus](menus.md) |
| Button D is not used | C for normal play. It is used by one [button combination](codes.md) and by the debug tools |
| In a grapple, press A or B again and again | only the first press counts (C, [grapples](grapples.md)) |
| Held by an enemy, move the joystick quickly in all directions; on the ground, press A again and again to get up sooner | getting up was not checked. In a grapple only A, B and C are read. One hold of the [prototype](prototype.md) ends after 16 presses of left and right; in the final game it ends by itself after 80 frames |
| Up to 3 continues for each player | C: 4 credits, minus the one in use |
| Levels EASY, NORMAL, HARD, MVS | C |
| Versus game: 3 wins out of 5, by day, at dusk and at night; a draw when the time is out | not checked |
| Two bonus stages: a shoving contest between the players, and as many small aliens as possible | C, [battles](screens.md) |
| Two players cannot take the same monster | C (`Select_SkipTaken`) |

The hidden portraits, the hidden 1-ups and the 99 credits are not in the manual.
