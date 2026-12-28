#!/usr/bin/env python3
"""Pictures that have frames in the program but that no action of any sprite type asks for.

Usage: unused_pictures.py PROGRAM_IN_68000_ORDER OUT_DIR   (run from the repository root; make unused-pictures)
A sprite only shows the pictures of the lists behind Sprite_ActionTables (Sprite_SetAction, $006C9E, is the only place that loads them).
Writes unused_pictures.csv (every such picture, with the pictures just before and after it that are used, and the number of tiles that nothing
else shows) and unused/unused_pictures_N.png: the frames that no used picture shows, in the ROM palettes.
"""
import csv
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import unused_tiles as U  # noqa: E402

TYPES, TYPE_COUNT, LISTS, LISTS_END = 0x055358, 101, 0x0554EC, 0x058ADC
PICTURES = 0x630                            # Sprite_PictureSpeeds has one byte for each


def frames(rom, picture):
    """(size number, frame number, columns, rows) of a picture, or nothing when the list is not valid"""
    a, out = U.FRAMES + rom.word(U.PICTURES + 2 * picture) * 16, []
    while a < len(rom) - 3:
        flags, size = rom.word(a), rom.word(a + 2)
        n = rom[U.SIZE_INDEX + ((size & 15) | ((size & 0xF00) >> 4))]
        columns, rows = (size >> 8) + 1, (size & 255) + 1
        if n >= U.SIZES or columns * rows * 4 != rom.word(U.SIZE_BYTES + 2 * n) or (flags & 0xFFF) >= U.frame_count(rom, n):
            return []
        out.append((n, flags & 0xFFF, columns, rows))
        if flags & 0x5000:
            return out
        a += 4
    return []


def main(src, out):
    rom = U.Rom(open(src, 'rb').read())
    owner = {}
    for t in range(TYPE_COUNT):
        a = rom.long(TYPES + 4 * t)
        for k in range(128 if a < 0x0580EC else 24):
            owner.setdefault(rom.word(a + 2 * k), t)
    assert set(owner) == {rom.word(a) for a in range(LISTS, LISTS_END, 2)}
    at = lambda n, f: rom.long(U.SIZE_DATA + 4 * n) + f * rom.word(U.SIZE_BYTES + 2 * n)
    tiles = lambda n, f: U.tiles_of(rom, at(n, f), rom.word(U.SIZE_BYTES + 2 * n))
    used_frames = {x[:2] for p in owner if p < PICTURES for x in frames(rom, p)}
    shown = U.tiles_of(rom, U.BLOCKS, U.BLOCKS_END - U.BLOCKS).union(*(tiles(*x) for x in used_frames))
    pix, rows, drawn, new = U.pixels(), [], [], set()
    for p in range(PICTURES):
        if p in owner:
            continue
        mine = frames(rom, p)
        if not mine:
            continue
        own = list(dict.fromkeys(x for x in mine if x[:2] not in used_frames))
        fresh = {t for x in own for t in tiles(*x[:2]) if t not in shown and pix[t].any()}
        new |= fresh
        near = [next((q for q in r if q in owner), None) for r in (range(p, -1, -1), range(p, PICTURES))]
        rows.append([f'{p:03X}', len(mine), len(own), len(fresh)] + ['' if q is None else f'{owner[q]:02X}' for q in near])
        drawn += [(f'${p:X}' if i == 0 else f'.{i}', U.draw_frame(rom, pix, at(*x[:2]), x[2:], set())) for i, x in enumerate(own)]
    os.makedirs(f'{out}/unused', exist_ok=True)
    with open(f'{out}/unused_pictures.csv', 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['picture', 'frames', 'frames_of_its_own', 'tiles_of_its_own', 'type_before', 'type_after'])
        w.writerows(rows)
    for i in range(U.sheets(drawn, f'{out}/unused/unused_pictures')):
        print(f'{out}/unused/unused_pictures_{i + 1}.png')
    print(f'{len(rows)} pictures that no action asks for, {sum(r[2] > 0 for r in rows)} with frames of their own ({len(drawn)}), {len(new)} tiles')


if __name__ == '__main__':
    main(*sys.argv[1:])
