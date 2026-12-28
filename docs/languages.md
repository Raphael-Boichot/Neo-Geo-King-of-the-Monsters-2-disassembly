# Languages and operator settings (retail program)

Tags: C read in the code and seen in MAME, I inferred or only read in the code. Checked 2026-12-22 with the European system ROM (SP-S2).

## A Spanish version is in the cartridge (C)

On an MVS with a European system ROM, the operator menu has a second page with **LANGUAGE: ENGLISH / SPANISH**:
SETTING UP THE SOFT DIP, SLOT1 KING MONSTERS 2, then down past NEXT.

![Second page of the settings](screens/spanish_menu.png)

With SPANISH, the intro, the instructions, the select screens and the story dialogues are in Spanish. The logo, the names of the
places, the pause between battles ("BATTLE 1", "READY FOR BATTLE!") and "INSERT COIN" stay in English.

![Intro, monster select and first dialogue in Spanish](screens/spanish_game.png)

This was done with the real menu and no write to RAM. The Japanese and USA settings do not have the option.

## How the program picks the language

`Country_Read` (`$0011B6`) sets `bLanguage` (`$101005`):

| Value | Language | When | Tag |
|---|---|---|---|
| 0 | Japanese | country 0 | C |
| 1 | English | country 1 (USA) | C |
| 2 | English | country 2 (Europe), or higher, with LANGUAGE on ENGLISH | C |
| 3 | Spanish | the same with LANGUAGE on SPANISH (`$10FD91` not 0) | C |

The routine also takes the country straight from the system ROM (`$C00401`) when that byte is 3, a value outside the three known regions
(Japan 0, USA 1, Europe 2). A fourth settings table follows the European one, at `$040540`, with SPANISH as the default. The cartridge header
points to it at `$00018E`, after the three usual ones at `$000116`. Together they look like support for a system ROM made for Spain (I); no such ROM was tested or is known to this project.

## The bosses have other names in Japan (C)

The staff roll shows each boss with its name, height and weight. `loc_0105D2` takes one list of names (`$041C38`) when the country is 0 (Japan) and another (`$041C70`)
for every other country. The height and the weight are the same in both. There the choice follows the country.

The name under the shadow of the boss, on the map before each battle, follows the language of the texts (`$03C4EC`): with `bLanguage` = 0 battle 1 announces
HUGE KEAL (seen, [guide](unibios_guide.md#spanish-or-japanese-texts)).

| Boss | Name in Japan |
|---|---|
| CLAWHEAD | YAMAMORDON |
| HUGE FROGGER | HUGE KEAL |
| AQUA SLUG | SACK EYES |
| EIFFLELYTE | HORN DU OUT |
| BEETLE MASTER | KILI·KILI |
| LAVICUS | EAT WOW |
| FAMARDY | KING FAMARDY |

![The seven Japanese name plates, UNKNOWN and CLAWHEAD](screens/japanese_boss_names.png)

SNK's Japanese manual writes YAM A MORDON in three words ([names](game_terms.md)).

The pictures come from the hidden viewer (forced), type `$2F`, actions `$1B` to `$22` and `$54`.

## Operator settings (C)

| Setting | Address | Default | Values |
|---|---|---|---|
| BATTLE TIME | `$10FD88` | 99 | seconds |
| HERO (lives) | `$10FD8A` | 3 | 1 to 10 |
| CONTINUE | `$10FD8B` | with | with, without |
| DIFFICULTY | `$10FD8C` | level 4 | 1 to 8 |
| DEMO SOUND | `$10FD8D` | with | with, without |
| CREDIT DISP. | `$10FD8E` | with | with, without |
| VS CONTINUE | `$10FD8F` | 1 credit | 1 or 2 credits |
| LANGUAGE (Europe) | `$10FD91` | English | English, Spanish |
