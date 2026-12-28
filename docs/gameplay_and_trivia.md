# Elements of gameplay and trivia

## Elements of gameplay

### Why is this game so stupidly unfair?
It is not just you: the program really is written against you. The numbers below are for the default difficulty of the arcade board (level 4 of 8). One second is about 60 frames.

- **Your life bar is a joke.** You start with 48 points of energy (64 at most, after two power-ups). The bosses have 128 to 320:

  | You | Huge Frogger | Eifflelyte | Clawhead, Aqua Slug, Beetle Master | Lavicus | Famardy |
  |---|---|---|---|---|---|
  | **48** | 128 | 128 (+32 for its head alone) | 192 | 256 | 320, then 15 pieces to destroy |

- **You tickle, they crush.** Your punch takes 1 point, your kick 2 or 3, your throw 16. A boss's throw takes 22 or 23, its big attacks 20 to 32. So two or three good hits and you are dead, while Famardy needs 320 punches.
- **Grappling is rigged.** Who grabs whom is a coin flip on the exact frame of contact. After that:
  - If you hold the boss, only your *first* press of A or B counts. It works on 24 frames out of 32; on the other 8, the boss turns the hold around.
  - If the boss holds you, again only your first press counts, but it works on 8 frames out of 32 (1 chance in 4). Mashing does nothing at all. The boss has no button to press: after 60 frames, it throws you.
  - If you win two throws in a row, you *always* lose the next one. The only mercy: after three losses in a row, the next one is yours if you press a button.
  - So Huge Frogger, who dies in 8 throws, can't be beaten by throws alone: they would cost you at least 3 throws, 66 points, more than your biggest life bar.
  - The last boss, Famardy, can't be grabbed. He can swallow you, though: when he has less than 200 points left, he may turn red and throw a long arm out of his mouth. If it catches you, you lose a life, whatever your energy.
- **Your special moves take forever.** Hold the button for 116 or 117 frames (nearly 2 seconds) without walking. One frame less gives nothing, one hit taken and you start again, and if you hold for too long (about 390 frames) the charge is lost. The bosses charge nothing: most of their shots leave 24 to 63 frames after they decide to fire.
- **Almost everything is faster than you.** You walk at 2.1 to 2.6 pixels per frame. Bosses walk at 2.5 to 3.1 and go up to 4.1 when they run, leap at 5.5 and dive at 7 to 8. Their shots fly at 6 to 8 pixels per frame and cross the whole screen in less than a second.
- **They react like machines, because they are.** A boss looks at what you are doing every 1 to 6 frames. Nobody has reflexes like that.
- **And some extra cruelty.** Some blows reverse your joystick for 10 seconds, others slow you down for 4 seconds, and smaller enemies come to help the boss after about 30 seconds.

A higher difficulty makes the hits harder and the grapples worse, but the life bars of the bosses never change. How this was measured: [docs/difficulty.md](difficulty.md).

### What is the prototype?
The prototype (`kotm2p` in MAME) is an earlier build of the cartridge, very close to the final game. It is **slightly harder**, not easier: life bars, damage, speeds and grapple odds are the same, but it is less patient with you.

| | Prototype | Final game |
|---|---|---|
| Helpers join the boss after | 15 seconds (battles 1 and 3), 20 seconds (battles 2 and 4) | 30 and 35 seconds |
| Energy of Eifflelyte's head | 64 | 32 |
| One of the holds | lasts until you press left and right 16 times | lets you go by itself after 80 frames |
| Hidden 1-ups (the only easier thing) | at any energy | only with 24 points of energy or less |

So the final game is a little easier than this build. The full comparison: [docs/prototype.md](prototype.md).

## Trivia

### The Twin Towers fall, the Statue of Liberty never appears
![The Twin Towers fall](screens/twin_towers.gif) ![Huge Frogger carries the Statue of Liberty](screens/frogger_statue.gif)

*Left: the towers, as anybody can destroy them in the game. Right, forced: Huge Frogger was given the second sprite that the game never gives him; the program then puts the statue in his hand by itself.
Enemies were removed for both films.*

Flattening an American city was harmless fun in 1992 (1994 on Neo Geo CD). Two grey towers that look just like the Twin Towers are in the final game, side by side, worth 1,000 points each. They explode, sink in dust and leave fire and flying blocks.
The Statue of Liberty is in the cartridge too, but it never appears in the game. It is ready as a building, with its own ending (explosions, then nothing left), and placed nowhere. The program also has a list that puts it in the hand of Huge Frogger, the boss of this city, but never uses it.
Nothing in the program says why. The irony is hard to miss: the statue was left out, and the towers were left in, to be knocked down for points nine years before 2001.

More on the statue, and what is only a guess: [docs/unreached/unused_animations.md](unreached/unused_animations.md).
