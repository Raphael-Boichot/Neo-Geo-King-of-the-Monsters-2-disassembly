"""Unused graphics of King of the Monsters 2 for tools/unused_sheets.py (make unused), in the frame format of the program.

Only what the program itself shows to be out of reach (docs/unreached/README.md), in four parts:
  1. pictures that no action asks for, their own frames only (tools/unused_pictures.py)
  2. the Statue of Liberty: placed nowhere as a building, and the second sprite that Huge Frogger never gets
  3. frames that no picture shows and that hold tiles of their own (docs/unreached/unused_frames.csv)
  4. tiles that nothing in the program refers to (docs/unreached/unreached_labels.csv), at their place in rows of 32 tiles

Palettes: a frame gives a hardware palette for each tile (C). The screen then decides which 16 colours of the ROM that palette holds:
  C  the 12 sets of the screens agree    I  they do not, the most frequent one is drawn
  I  part 4 has no palette at all: each tile takes the one of the used tile with the nearest number, at most 64 away, else grey
"""
import collections
import csv

import unused_pictures as P
import unused_tiles as U

# what the pictures show, by eye (I); the first six were agreed by the owner (docs/unreached/owner_verdicts.csv)
PICTURES = {0x5FC: 'chain of explosions', 0x351: 'water spray', 0x65: 'firework', 0x17F: 'Lavicus bent forward', 0x2B5: 'yellow flash', 0x230: 'green splash',
            0x248: 'helicopter', 0x249: 'helicopter', 0x24A: 'helicopter', 0x1E3: 'Huge Frogger', 0x10D: 'mixed pieces', 0x10E: 'mixed pieces',
            0x266: 'mixed pieces', 0x531: 'mixed pieces'}
FRAMES = {(0, 23): 'icons', (0, 54): 'small sprites', (0, 92): 'boxes', (0, 114): 'jets', (0, 136): 'spark', (1, 36): 'Aqua Slug', (2, 73): 'Atomic Guy',
          (7, 23): 'submarine', (11, 10): 'P1, P2', (11, 41): 'small robot', (11, 119): 'smoke', (11, 130): 'bubbles and others', (11, 163): 'tile numbers',
          (11, 178): 'brain with an eye', (12, 76): 'mixed pieces', (13, 4): 'mixed pieces', (15, 7): 'Eifflelyte', (15, 16): 'Super Geon', (16, 25): 'Clawhead',
          (19, 1): 'green shot', (19, 13): 'sand', (21, 17): 'small robot', (23, 12): 'waves', (25, 15): 'submarine', (25, 33): 'rolling eye',
          (27, 18): 'butterfly creature', (29, 9): 'blue tower', (32, 3): 'smoke', (32, 19): 'small robot', (43, 5): 'mixed pieces', (50, 4): 'title, tile numbers',
          (58, 2): 'mixed pieces', (62, 1): 'title', (64, 1): 'NEXT THING'}
NEAR = 64


def row(name, tag, palette_tag, palette=''):
    return {'name': name, 'tag': tag, 'palette': palette, 'palette_tag': palette_tag}


class Colours:
    def __init__(self, rom):
        self.rom, self.sure = rom, True

    def __call__(self, number):
        """address of the 16 colours that hardware palette `number` holds on most screens"""
        if not number:
            return None
        held = collections.Counter(self.rom.word(U.PALETTE_SETS + 512 * s + 2 * number) for s in range(12))
        del held[0]
        if len(held) != 1:
            self.sure = False
        return U.PALETTES + 32 * held.most_common(1)[0][0] if held else None


def frame(rom, colour, a, columns, rows, left):
    for c in range(columns):
        for r in range(rows):
            tile, attr = rom.word(a), rom.word(a + 2)
            a += 4
            if tile:                                   # tile 0 is empty
                yield (left + 16 * c, 16 * r, tile | (attr & 0xF0) << 12, bool(attr & 1), bool(attr & 2), colour(attr >> 8))


def strips(rom, name, frames, width=960):
    """[(size number, frame number, columns, rows)] side by side, on as many lines as `width` asks for"""
    colour = Colours(rom)
    part, x = [], 0
    for n, f, columns, rows in frames:
        if x and x + 16 * columns > width:
            yield name, part, colour
            part, x, colour = [], 0, Colours(rom)
        part += frame(rom, colour, rom.long(U.SIZE_DATA + 4 * n) + f * rom.word(U.SIZE_BYTES + 2 * n), columns, rows, x)
        x += 16 * columns + 16
    if part:
        yield name, part, colour


def shape(rom, n):
    """columns and rows of a size number, as in unused_tiles.py"""
    v = next(v for v in range(256) if rom[U.SIZE_INDEX + v] == n)
    columns, rows = (v >> 4) + 1, (v & 15) + 1
    tiles = rom.word(U.SIZE_BYTES + 2 * n) // 4
    return (columns, rows) if columns * rows == tiles else (tiles // rows, rows)


def used_palettes(rom):
    """tile -> hardware palette, for every tile that a background block or a frame of a picture shows"""
    out = {}
    lists = [(U.BLOCKS, U.BLOCKS_END - U.BLOCKS)]
    lists += [(rom.long(U.SIZE_DATA + 4 * n) + f * rom.word(U.SIZE_BYTES + 2 * n), rom.word(U.SIZE_BYTES + 2 * n)) for n, f in U.used_frames(rom)]
    for start, length in lists:
        for a in range(start, start + length, 4):
            attr = rom.word(a + 2)
            if attr >> 8:
                out.setdefault(rom.word(a) | (attr & 0xF0) << 12, attr >> 8)
    return out


def pictures(rom):
    rom = U.Rom(rom)
    asked = {rom.word(a) for a in range(P.LISTS, P.LISTS_END, 2)}
    used = {x[:2] for p in asked if p < P.PICTURES for x in P.frames(rom, p)}
    found = []
    for p, text in PICTURES.items():                                                   # 1
        own = list(dict.fromkeys(x for x in P.frames(rom, p) if x[:2] not in used))
        found += strips(rom, f'${p:X} {text}', own)
    action = lambda kind, k: rom.word(rom.long(P.TYPES + 4 * kind) + 2 * k)             # 2
    for name, kind, actions in (('Statue of Liberty, building', 0x38, (0, 1)), ('Statue, second sprite of Huge Frogger', 4, (*range(0x40, 0x45), *range(0x46, 0x4B)))):
        own = dict.fromkeys(x for k in actions for x in P.frames(rom, action(kind, k)))
        found += strips(rom, name, list(own))
    groups, last = [], None                                                            # 3
    for r in csv.DictReader(open('docs/unreached/unused_frames.csv')):
        n, f = int(r['size']), int(r['frame'])
        if int(r['new_tiles']):
            if (n, f) in FRAMES or not last or last[0] != n:
                groups.append((f'{n}:{f} {FRAMES.get((n, f), "")}'.strip(), []))
            groups[-1][1].append((n, f, *shape(rom, n)))
            last = n, f
    for name, frames in groups:
        found += strips(rom, name, frames)
    for name, part, colour in found:
        yield row(name, 'I' if part else '', 'C' if colour.sure else 'I'), part
    near, colour = used_palettes(rom), Colours(rom)                                     # 4
    tiles = [int(r['tile'], 16) for r in csv.DictReader(open('docs/unreached/unreached_labels.csv')) if r['why'] in ('no list', 'unused background block')]
    blocks = []
    for t in tiles:
        if blocks and t - blocks[-1][-1] <= 32:
            blocks[-1].append(t)
        else:
            blocks.append([t])
    for b in blocks:
        left, top = min(t % 32 for t in b), b[0] // 32
        part = []
        for t in b:
            d = next((d for k in range(1, NEAR + 1) for d in (-k, k) if t + d in near), None)
            part.append((16 * (t % 32 - left), 16 * (t // 32 - top), t, False, False, colour(near[t + d]) if d else None))
        yield row(f'{b[0]:04X}', '', 'I', 'of a used neighbour'), part
