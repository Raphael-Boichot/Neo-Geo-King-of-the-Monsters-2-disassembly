# Enemies and bosses

Everything that an enemy does comes from tables. The full tables, generated from the ROM, are in [enemy_table.md](enemy_table.md)
(`make enemies`): 238 behaviours, 393 enemy numbers, the enemies placed in each battle and the 45 lists of waves.
Tags: C read in the code and seen in MAME, I only read in the code, ? doubt.

## Never used

Twenty-seven behaviours are complete in the program, but nothing in the retail game starts them (I: a search of all the tables and of every
routine that writes a behaviour number; the same search finds a start for each of the behaviours logged in MAME).

![Eifflelyte's head leaves its body, then grows a new one](screens/unused_regrow.png)

- **$A0 and $A1: Eifflelyte takes its head off, and grows a new body** (pictures above, forced in MAME). In the retail game its head goes on alone only once
  the body is destroyed, and never comes back. With $A0 the head leaves during the fight and the body shrinks away; with $A1 a small body
  appears, grows and the head lands on it. The two swap the energy of the body and the energy of the head, so the boss would have fought in turns
  in its two forms. $7C and $8E are two jumps of the same family.
- $96 and $97: a third and a fourth series of blows of Huge Frogger.
- $89, $8A, $8C, $94, $BC, $BD: other speeds or places for moves that the bosses have.
- $35 and $36: two more paths for the floating enemies of battle 3. $3D and $59 to $5D: six enemies that wait about 5 seconds, then move.
- $40, $52, $62, $69: other small enemies' moves.
- $57: a one-eyed creature appears in the air above each player.
- $EB: a mark that stays 5 seconds. $FD: a boss that loses its extra sprites.

180 of the 393 enemy numbers are placed nowhere, and 14 of the 45 wave lists are called by nobody (I).

## Bosses that split or change

![Beetle Master and Eifflelyte split in two](screens/boss_splits.png)

After each hit, one routine per boss (`Boss_LowEnergyTable`) looks at the energy (C, forced here by lowering the energy or starting the behaviour):

| Boss | When | What |
|---|---|---|
| Huge Frogger, first meeting in battle 1 | energy under 100, or two knock-downs (`$0281EE`) (I) | $FC: leaves with the text HURRY UP! |
| small Eifflelyte, first meeting in battle 2 | energy 0 (it has 4) | $D8: shines white and grows; after three steps it has its 128 points |
| Eifflelyte | energy 0 | $FE, then its head goes on alone with 32 points |
| Eifflelyte's head | 4 or less, once | $D3: bursts and comes back as **two heads** |
| Beetle Master | 48 or less, once | $CA: disappears and comes back as **two bosses**, each with an energy bar |

| Famardy | energy 0 | $FE: turns white and breaks into **15 parts**, each with 1 point, that hop, fly about and must all be destroyed |

![Famardy breaks into 15 parts](screens/famardy_parts.png)

The parts of Famardy (above, played by the bot; the energy of the bosses was lowered) are enemies of type $25 that the code makes itself, so no enemy
number has this type. They use $DA, $DB and $77, which the first version of this page counted among the behaviours never used. The battle timer
starts again, and the stage ends with the last part. If the time runs out first, the game shows [another ending](endings.md).

Clawhead, Aqua Slug and Lavicus do nothing of the kind.

## How a boss chooses

1. An enemy number (`Enemy_Types`, 8 bytes) gives the side (8 boss, 4 enemy), the type, a palette, the entry, the set of moves, the set of
   reactions (bosses) and the item left behind.
2. The entry is a sequence of up to 8 ways in (`Enemy_EntryScripts`), which have a table of their own: see below.
3. Then the program draws a sequence of behaviours (`Behaviour_Sequences`, 393 of them) from the set of moves. A boss has 32, and 8 are open at a
   time: `Boss_EnergyPhase` slides that window with the energy, so the moves change as the boss gets weaker. An enemy takes its 16 in turn.
4. While a boss holds a monster (wrestling, $B0), another set is used (`Boss_GripMoves`): the throws $F0 to $F6.
5. In between, every 1 to 10 frames depending on the boss and the difficulty, a boss looks at what the player is doing (16 situations) and may
   drop its sequence for a reaction (`Boss_Reactions`). This is why the last difficulties look as if the boss reads the buttons.

The energy of a boss is the same at every difficulty; only its speed and the pace of its reactions change (see the table of the bosses).

Most enemies leave or are destroyed in their first sequence. The unused places of their sets hold 0 or 1, which are sequences of bosses; no
enemy was seen going that far.

## Ways in

Labels `Entry_00_Init`, `Entry_00_Run` and so on up to `$28` (C, read in the code; tables at `$03DADA` and `$03DB7E`). Until it is over, the enemy cannot be hit and the camera ignores it.

| $ | Who | What |
|---|---|---|
| 08 | bosses met again in the hide-out, Lavicus, Famardy | falls from the top in the middle of the screen |
| 09 | Clawhead | comes from the right and bursts through the rock, which opens the ground |
| 0A | Huge Frogger | digs in and out at three places around the players |
| 0B | Aqua Slug | a rock breaks up, then the boss grows from half its size |
| 0C | small Eifflelyte | appears after 150 frames and grows |
| 0D | Beetle Master | a scene in 13 steps with a text, before the fight |
| 0F, 18, 08, 17 | Famardy | quarter size; its music and a text; falls in; grows to full size |
| 10 | Huge Frogger, first meeting | comes out of the ground |
| 20, 22 | parts of Famardy | fly up out of the screen one after the other, then come down at 16 places |
| 00 to 07, 12 to 1F | other enemies | ready at once, some at a fixed place or not shown yet; $02 grows in half a second |

Nine are never used: $11 and $21 belong to enemy numbers $05E and $07B, which are placed nowhere, and $14 and $23 to $28 to no enemy number at all. None of
the nine ran in the logged battles. $21 would have put an enemy on each player at once; $23 to $28 are six variants of an enemy without a picture.

## Placed enemies and waves

`Enemy_Lists` gives for each background, per column of 16 pixels, records of three words: enemy number, x, y (bit 15 of x: looks to the
right). A number of $FFF6 or more is an order:

| Word | Order |
|---|---|
| $FFFF | end |
| $FFFE / $FFFD | start / stop the waves |
| $FFFC n | read the wave list n (`Enemy_Waves`) |
| $FFFB n | wait n frames |
| $FFFA | hold the scrolling |
| $FFF9 | wait until the enemies are gone, then free the scrolling |
| $FFF8 | start the list again |
| $FFF7 / $FFF6 | wait until the enemies / all objects are gone |

Buildings and eggs also let enemies out (`Scenery_DoorEnemies`, `Egg_Enemies`).

## How the behaviours were checked

`tools/mame_behaviours.lua` logged which behaviour runs with which enemy in seven battles fought to the end ([list](behaviours_seen.csv)). Then
`tools/mame_behaviour_view.lua` started the behaviours of the bosses one by one in the battle of that boss, from a save state, and took eight
pictures of each. These carry the tag C in the table; for most small enemies the description is only read in the code (I).
