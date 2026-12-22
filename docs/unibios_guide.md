# Hidden content with the Universe BIOS 4.0, step by step

Each procedure below was done in MAME 2026-12-22 with buttons only: no script wrote to the memory. Tags: C seen in MAME, I inferred.
Set-up: `mame aes -bios unibios40 -cart kotm2` (region Europe, mode CONSOLE). Not tried on a real console, nor in arcade mode.
The Universe BIOS is not in this repository and was not disassembled. What each byte does is in [undocumented contents](undocumented.md) and [debug switches](debug_switches.md).

| What | Where | Address and value |
|---|---|---|
| [Sound test](#sound-test) | DEBUG DIP 1-1, then Select | `$100000` = `$01` |
| [Palette editor](#palette-editor) | DEBUG DIP 1-2, then Select | `$100000` = `$02` |
| [Sprite viewer by picture](#sprite-viewer-by-picture-number) | DEBUG DIP 1-7, then Select | `$100000` = `$40` |
| [Sprite viewer by type and action](#sprite-viewer-by-type-and-action) | DEBUG DIP 1-8, then Select | `$100000` = `$80` |
| [Debug switches](#debug-switches) | DEBUG DIP 2-1 to 2-8 | `$100001` = `$01` to `$80` |
| [Level select](#level-select) | PATCH MEMORY on the world map | `$101015` = `$03` to `$18` |
| [Spanish or Japanese texts](#spanish-or-japanese-texts) | PATCH MEMORY | `$101005` = `$03` or `$00` |
| [99 credits](#99-credits) | button code | none |

## The two menus

Wait for the intro of the game (the Earth), because the game clears these bytes when it starts. They stay set until the next reset.

### DEBUG DIP SETTINGS (C)

The easy way for `$100000` and `$100001`: DIP1 is the first byte and DIP2 the second, and switch 1 is bit 0.

1. Hold Start and press A+B+C: the In Game Menu. Press Down once to DEBUG DIP SETTINGS.
2. Press A. The cursor is on switch 1 of DIP1.
3. Go to the switch with Right (switch 1 of DIP2 is 8 steps away) and press A to set it (B clears it). Press C twice to go back to the game.

![In Game Menu, DEBUG DIP SETTINGS, switch 1-1 set](guide/Debug_dips_Unibios40.png)

### PATCH MEMORY (C)

For any other address. Here `$18` is written to `$101015`.

1. Hold Start and press A+B+C.
2. Press Down twice to PATCH MEMORY, then A.
3. WR is the value: A adds 1 to the digit, B takes 1, Right goes to the next digit. After the second digit, Right goes to MEMORY.
4. Set the six digits of the address in the same way.
5. Press Right twice: PATCH lights up and the value is written.
6. Press C twice to go back to the game.

![The six steps](guide/Patch_memory_Unibios40.png)

## Hidden tools

Start a game and wait for the fight. **Select** opens the tool in place of the pause, and Select again closes it. All C.

### Sound test

1. Set switch 1-1 (`$100000` = `$01`).
2. Start a game.
3. Select: the sound test is at the bottom.
4. Right four times: code 04. A plays it.
5. B changes the mode (here Stop 14). A sends it.
6. Select: back to the game.

![Sound test](guide/Sound_test_Unibios40.png)

The codes are listed in [sound](sound.md).

### Palette editor

1. Set switch 1-2 (`$100000` = `$02`).
2. Select during the fight.
3. The field in red is the current one: palette, colour, red, green, blue.
4. Right goes to the next field.
5. A adds 1 (B takes 1, C adds 16, D takes 16): green is now 06. The first colour of palette 0 is never written, so choose another one to see a change.
6. Select: back to the game.

![Palette editor](guide/Palette_editor_Unibios40.png)

### Sprite viewer by picture number

1. Set switch 1-7 (`$100000` = `$40`).
2. Select during the fight: the first picture.
3. A: next picture (B: previous).
4. C: 16 pictures further.
5. C four more times.
6. Select: back to the game.

![Viewer by picture](guide/Viewer_pictures_Unibios40.png)

### Sprite viewer by type and action

1. Set switch 1-8 (`$100000` = `$80`).
2. Select during the fight: type 0, action 0 (Super Geon).
3. A: next action (B: previous).
4. A of player 2: next type (B of player 2: previous).
5. More of both.
6. The joystick moves the picture. Select closes the viewer.

![Viewer by type and action](guide/Viewer_types_Unibios40.png)

The types are listed with all their pictures in [characters](characters.md).

## Debug switches

Set them during the intro, then play. All C. Several can be set together, and 2-2 with 2-7 is the best start for looking around.

**2-1** (`$100001` = `$01`), skip a battle: during the fight, D of player 2 ends the battle and the game goes to the next one.

![Switch 2-1](guide/Switch_2-1_Unibios40.png)

**2-2 and 2-7** (`$100001` = `$42`), invincible: the energy is still full after 30 seconds without a move.

![Switches 2-2 and 2-7](guide/Switch_2-2_2-7_Unibios40.png)

**2-3** (`$100001` = `$04`), values of the current enemies in hexadecimal at the bottom left.

![Switch 2-3](guide/Switch_2-3_Unibios40.png)

**2-4** (`$100001` = `$08`), weak boss: when the boss is there, D of player 1 brings its energy down to 1 (it was `$80`, read in the memory), and one hit is enough.
Here with 2-2 and 2-7 (`$4A`): 2 D is pressed, 3 the hit, 4 the boss is gone.

![Switch 2-4](guide/Switch_2-4_Unibios40.png)

**2-5** (`$100001` = `$10`), the monster of the demo obeys the pad of the player.

![Switch 2-5](guide/Switch_2-5_Unibios40.png)

**2-6** (`$100001` = `$20`), the demo plays other recorded inputs. 2 with the switch, 3 the same moment without it.

![Switch 2-6](guide/Switch_2-6_Unibios40.png)

**2-8** (`$100001` = `$80`), free time of each frame at the bottom right, and a dark band as a load gauge.

![Switch 2-8](guide/Switch_2-8_Unibios40.png)

## Level select

`$101015` is the low byte of the step of the game (`wStep`). While the world map turns before battle 1, every battle uses the same code, so another number
sends the game to another battle (C, all six tried):

| Battle | 2 French city | 3 Grand Canyon | 4 desert | 5 sea bed | 6 lava zone | 7 hide-out |
|---|---|---|---|---|---|---|
| Value | `$03` | `$09` | `$0C` | `$0F` | `$15` | `$18` |

1. Start a game and choose a monster. The world map appears.
2. Open PATCH MEMORY straight away and write the value to `$101015`, then close the menu. The map still says BATTLE 1.
3. The chosen battle starts: here battle 7.

Pictures 4 to 8 are battles 2 to 6. **Use only these values:** `$05`, `$11` and `$1A` (the bonus rounds and the ending) stopped the game on the map.

![Level select: map, patch, battle 7, then battles 2 to 6](guide/Level_select_Unibios40.png)

The other ways are switch 2-1 and an edited [memory card](memory_card.md), which can also start the ending.

## Spanish or Japanese texts

1. During the intro, write `$03` to `$101005` for Spanish (picture 1), or `$00` for Japanese (picture 4). `$01` and `$02` are English.
2. Start a game: the instructions, the choices (2) and the story (3) are in that language.

A text already on the screen can stay mixed for a moment. In Japanese the shadow of the boss before the battle has its Japanese name (5: HUGE KEAL). See [languages](languages.md).

![Spanish, then Japanese](guide/Languages_Unibios40.png)

## 99 credits

No memory change, only a button code, on the AES (C).

1. Wait for "-1999-" in the intro: a code entered earlier does not count.
2. Press B, A, B, Up, B, A, B, Up before the monsters appear.
3. Start a game.
4. CREDITS 99 for both players.

![The code during the intro, level select, 99 credits](guide/Credits_99_Unibios40.png)

## Scripts

`tools/mame_unibios_guide.lua` plays these steps from a short list of words (`STEPS`), for example the sound test:

```
STEPS="w1100 =p &1-1 Start w60 A w100 A w100 A w200 A w900 Select w10 !sound_test" \
mame aes -bios unibios40 -cart kotm2 -autoboot_script tools/mame_unibios_guide.lua
```
