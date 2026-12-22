#!/usr/bin/env python3
"""Sprite tiles of the C ROMs that no picture and no background of the program refers to.

Usage: unused_tiles.py PROGRAM_IN_68000_ORDER OUT_DIR [TILELOG ...]   (run from the repository root)
Static: every tile list of the program is read (docs/unreached/README.md says how), no MAME run is needed.
Writes unreached_labels.csv, ../Unreached_tiles.png (grey levels), unused_frames.csv and unreached_in_context_N.png: the frames no picture
shows that hold tiles nothing else shows, in the ROM palettes, those tiles framed in red.
A tile log of tools/mame_tiles.lua that holds a tile of unreached_labels.csv is an error: a list is missing.
"""
import collections
import csv
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tile_sheet as T  # noqa: E402

PICTURES, FRAMES = 0x086000, 0x0F5000       # 2048 picture numbers -> list of frames (offset x 16)
SIZE_INDEX, SIZE_BYTES, SIZE_DATA, SIZES = 0x0549AC, 0x054AAC, 0x054B80, 106
BLOCKS, BLOCK_BYTES, BLOCKS_END = 0x0D6000, 1280, 0x0F2800   # 20 x 16 tiles
BLOCK_MAPS, BLOCK_MAP_WORDS = (0x052EDC, 0x053ADC), 0x600
TERRAIN, TERRAIN_FLAGS = 0x0F3000, 0x0F2800  # one byte per tile below $2000 -> flags
LOGO = range(0x0B300, 0x0B33A)              # NEO GEO logo, drawn by the system ROM (header $115 = $B3)
PALETTE_SETS, PALETTES = 0x042960, 0x080000  # 256 palette numbers per screen; 16 colours each
PATCHES, PATCH_COUNT = 0x05C912, 16          # background parts replaced after an event


def tiles_of(rom, start, length):
    """Tiles of a list of (tile, attribute) words, auto-animation groups included."""
    out = set()
    for a in range(start, start + length, 4):
        tile, attr = rom.word(a), rom.word(a + 2)
        tile |= (attr & 0xF0) << 12
        group = 8 if attr & 8 else 4 if attr & 4 else 1
        tile &= ~(group - 1)
        out.update(range(tile, tile + group))
    return out


class Rom(bytes):
    def word(self, a):
        return int.from_bytes(self[a:a + 2], 'big')

    def long(self, a):
        return int.from_bytes(self[a:a + 4], 'big')


def used_frames(rom):
    """(size number, frame number) of every frame a picture shows; a list ends at flag $1000 or $4000."""
    used = {}
    for picture in range(0x800):
        a = FRAMES + rom.word(PICTURES + 2 * picture) * 16
        while a < len(rom):
            flags, size = rom.word(a), rom.word(a + 2)
            n = rom[SIZE_INDEX + ((size & 15) | ((size & 0xF00) >> 4))]
            if n >= SIZES or ((size >> 8) + 1) * ((size & 0xFF) + 1) * 4 != rom.word(SIZE_BYTES + 2 * n):
                break                       # not a frame: the picture number is not defined
            if (flags & 0xFFF) < frame_count(rom, n):
                used.setdefault((n, flags & 0xFFF), picture)
            if flags & 0x5000:
                break
            a += 4
    return used


def frame_count(rom, n):
    end = rom.long(SIZE_DATA + 4 * n + 4) if n < SIZES - 1 else 0x0CD94C
    return (end - rom.long(SIZE_DATA + 4 * n)) // rom.word(SIZE_BYTES + 2 * n)


def colours(rom, palette):
    """RGB of hardware palette N, taken from the screen sets that agree most often; palette 0 is grey."""
    if palette == 0:
        return np.array([[17 * i] * 3 for i in range(16)], np.uint8)
    numbers = collections.Counter(rom.word(PALETTE_SETS + 512 * s + 2 * palette) for s in range(12))
    a = PALETTES + 32 * next((n for n, _ in numbers.most_common() if n), 0)
    out = []
    for i in range(16):
        c = rom.word(a + 2 * i)
        out.append([(((c >> hi & 15) << 1 | c >> lo & 1) * 255) // 31 for hi, lo in ((8, 14), (4, 13), (0, 12))])
    return np.array(out, np.uint8)


def draw_frame(rom, pix, a, size, new):
    """Picture of one frame (columns of tiles) with the tiles of `new` framed in red."""
    cols, rows = size
    img = np.full((16 * rows, 16 * cols, 3), 40, np.uint8)
    boxes = []
    for c in range(cols):
        for r in range(rows):
            tile, attr = rom.word(a), rom.word(a + 2)
            a += 4
            tile |= (attr & 0xF0) << 12
            t = pix[tile]
            t = t[:, ::-1] if attr & 1 else t
            t = t[::-1] if attr & 2 else t
            part = img[16 * r:16 * r + 16, 16 * c:16 * c + 16]
            part[t > 0] = colours(rom, attr >> 8)[t][t > 0]
            if tile in new:
                boxes.append((16 * c, 16 * r, 16 * c + 15, 16 * r + 15))
    img = Image.fromarray(img)
    for box in boxes:
        ImageDraw.Draw(img).rectangle(box, outline=(255, 0, 0))
    return img


def sheets(pictures, prefix, width=976, height=1200):
    """Packs labelled pictures in rows, on as many pages as needed."""
    pages, x, y, line = [], 0, 0, 0
    for label, img in pictures:
        w = max(img.width, 40) + 8
        if x + w > width:
            x, y, line = 0, y + line, 0
        if not pages or y + img.height + 20 > height:
            pages.append(Image.new('RGB', (width, height)))
            x = y = line = 0
        pages[-1].paste(img, (x, y + 12))
        ImageDraw.Draw(pages[-1]).text((x, y), label, fill=(255, 255, 255))
        x, line = x + w, max(line, img.height + 20)
    for i, page in enumerate(pages, 1):
        page.crop((0, 0, width, y + line if i == len(pages) else height)).save(f'{prefix}_{i}.png')
    return len(pages)


def pixels():
    parts = [np.zeros((n // 64, 16, 16), np.uint8) if pair is None else
             T.decode(*(open(f, 'rb').read()[start:start + n] for f in pair)) for pair, start, n in T.LAYOUT]
    return np.concatenate(parts)


def main(src, out, logs):
    rom = Rom(open(src, 'rb').read())
    os.makedirs(out, exist_ok=True)
    pix = pixels()
    blank = pix.reshape(len(pix), -1).max(1) == 0
    used = used_frames(rom)
    size = lambda n: rom.word(SIZE_BYTES + 2 * n)
    at = lambda n, f: rom.long(SIZE_DATA + 4 * n) + f * size(n)
    shown = set()
    for n, f in used:
        shown |= tiles_of(rom, at(n, f), size(n))
    unused = [(n, f) for n in range(SIZES) for f in range(frame_count(rom, n)) if (n, f) not in used]
    listed = set()
    for n, f in unused:
        listed |= tiles_of(rom, at(n, f), size(n))
    # backgrounds: blocks of the maps, their crushed version (tile + 1) and the replaced parts
    maps = {rom.word(m + 2 * i) for m in BLOCK_MAPS for i in range(BLOCK_MAP_WORDS)}
    ground, no_map = set(), set()
    for k in range((BLOCKS_END - BLOCKS) // BLOCK_BYTES):
        (ground if k in maps else no_map).update(tiles_of(rom, BLOCKS + k * BLOCK_BYTES, BLOCK_BYTES))
    for i in range(PATCH_COUNT):
        a = rom.long(PATCHES + 4 * i)
        ground |= tiles_of(rom, a + 4, (rom.word(a) + 1) * (rom.word(a + 2) + 1) * 4)
    crushable = lambda t: t < 0x2000 and rom.word(TERRAIN_FLAGS + 2 * rom[TERRAIN + t]) & 0xF0
    ground |= {t + 1 for t in ground if crushable(t)}
    shown |= ground | set(LOGO)
    rows, order = [], []
    for t in range(len(pix)):
        if not blank[t] and t not in shown:
            why = 'unused frame' if t in listed else 'unused background block' if t in no_map else 'no list'
            rows.append((f'{t:05X}', why))
            order.append(t)
    seen = {int(line.split(',')[0], 16) for log in logs for line in open(log)}
    with open(f'{out}/unreached_labels.csv', 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['tile', 'why'])
        w.writerows(rows)
    grey = (pix.astype(np.uint16) * 17).astype(np.uint8)
    Image.fromarray(T.sheet(grey[order])).save(f'{os.path.dirname(out) or "."}/Unreached_tiles.png')
    # frames no picture shows, that hold at least one tile nothing else shows
    keep = [(n, f) for n, f in unused if any(not blank[t] and t not in shown for t in tiles_of(rom, at(n, f), size(n)))]
    with open(f'{out}/unused_frames.csv', 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['size', 'frame', 'address', 'new_tiles'])
        for n, k in unused:
            new = sum(not blank[t] and t not in shown for t in tiles_of(rom, at(n, k), size(n)))
            w.writerow([n, k, f'{at(n, k):06X}', new])
    shapes = {}
    for v in range(256):
        shapes.setdefault(rom[SIZE_INDEX + v], ((v >> 4) + 1, (v & 15) + 1))
    new = set(order)
    fits = lambda n: shapes[n] if shapes[n][0] * shapes[n][1] * 4 == size(n) else (size(n) // 4 // shapes[n][1], shapes[n][1])
    pages = sheets([(f'{n}:{k}', draw_frame(rom, pix, at(n, k), fits(n), new)) for n, k in keep], f'{out}/unreached_in_context')
    print(f'{pages} pages of frames')
    print(f'pictures show {len(used)} frames; {len(unused)} frames in no picture, {len(keep)} with tiles of their own')
    count = lambda why: sum(r[1] == why for r in rows)
    print(f'{int((~blank).sum())} tiles not blank; {len(rows)} never referenced: '
          f'{count("unused frame")} in unused frames, {count("unused background block")} in unused blocks, {count("no list")} in no list')
    print(f'tile logs: {len(seen)} tiles seen, {len(seen & set(order))} of them in the list')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3:])
