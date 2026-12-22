#!/usr/bin/env python3
"""The two lists of unreached sprite tiles: never seen in MAME, and seen only in forced runs.

Usage: unused_tiles.py PROGRAM_IN_68000_ORDER OUT_DIR [--start] [--play TILELOG ...] [--forced HOW TILELOG ...] ...
(run from the repository root; make unused-tiles, with LOGS="--play a.txt b.txt --forced 'how it was forced' c.txt" after a verification pass)
The lists are kept in the repository and only change with new logs of tools/mame_tiles.lua:
  unreached_labels.csv  tile,why,label: never seen in any run. A tile seen in a --play run leaves both lists, a tile seen in a
                        --forced run moves to the other one. --start begins again from all the tiles that are not blank.
  forced_only.csv       tile,label,forced_by: seen only when something was forced
`why` comes from the program, whose tile lists are all known (docs/unreached/README.md): "no list", "unused frame" and "unused background
block" are referred to by nothing, so a log that shows one of them is an error; "no action" is in a picture that no action asks for;
"not seen" is used by the program, but no run showed it. `label` is type:action, or the picture number when it has no action.
Also writes ../Unreached_tiles.png and ../Unreached_tiles_forced_only.png (grey levels), unused_frames.csv and unreached_in_context_N.png:
the frames no picture shows that hold tiles nothing else shows, in the ROM palettes, those tiles framed in red.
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


def read_logs(args):
    """[(how, tiles)] of the command line; how is None for a run where nothing was forced"""
    out, how, kind = [], None, None
    for a in args:
        if a in ('--play', '--forced'):
            kind, how = a, None
        elif kind == '--forced' and how is None:
            how = a
        elif kind:
            out.append((how, {int(line.split(',')[0], 16) for line in open(a)}))
        else:
            sys.exit(f'{a}: put --play or --forced before the logs')
    return out


def owners(rom, at, size):
    """tile -> (label, True when an action asks for it): the first type:action that shows it, or its picture"""
    import unused_pictures as P
    asked, out = {}, {}
    for t in range(P.TYPE_COUNT):
        a = rom.long(P.TYPES + 4 * t)
        for k in range(128 if a < 0x0580EC else 24):
            asked.setdefault(rom.word(a + 2 * k), f'{t:02X}:{k:02X}')
    for p in sorted(range(P.PICTURES), key=lambda p: p not in asked):
        for n, f, *_ in P.frames(rom, p):
            for t in tiles_of(rom, at(n, f), size(n)):
                out.setdefault(t, (asked.get(p, f'picture {p:03X}'), p in asked))
    return out


def main(src, out, *args):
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
    crushed = {t + 1 for t in ground if crushable(t)}
    ground |= crushed
    twice = {t + 1 for t in crushed} - ground       # Bg_QueueCrush can queue a tile again before its change is known: tile + 2
    shown |= ground | set(LOGO)
    order = [t for t in range(len(pix)) if not blank[t] and t not in shown]
    # the two lists, updated with the logs
    owner = owners(rom, at, size)
    never_csv, forced_csv = f'{out}/unreached_labels.csv', f'{out}/forced_only.csv'
    if '--start' in args:
        never, forced = {t for t in range(len(pix)) if not blank[t]}, {}
    else:
        never = {int(r['tile'], 16) for r in csv.DictReader(open(never_csv))}
        forced = {int(r['tile'], 16): r['forced_by'] for r in csv.DictReader(open(forced_csv))}
    logs = read_logs([a for a in args if a != '--start'])
    for how, seen in logs:
        if seen & set(order) - twice:
            sys.exit(f'{len(seen & set(order) - twice)} tiles seen that nothing refers to: a tile list is missing')
        if how is None:
            forced = {t: h for t, h in forced.items() if t not in seen}
        else:
            forced.update({t: how for t in seen & never})
        never -= seen

    def why(t):
        if t not in shown:
            return 'unused frame' if t in listed else 'unused background block' if t in no_map else 'no list'
        return 'not seen' if t in ground or owner.get(t, ('', True))[1] else 'no action'

    label = lambda t: owner[t][0] if t in owner else 'background' if t in ground else ''
    rows = [(f'{t:05X}', why(t), label(t)) for t in sorted(never)]
    grey = (pix.astype(np.uint16) * 17).astype(np.uint8)
    top = os.path.dirname(out) or '.'
    for path, head, body, tiles, sheet in (
            (never_csv, ['tile', 'why', 'label'], rows, sorted(never), 'Unreached_tiles.png'),
            (forced_csv, ['tile', 'label', 'forced_by'], [(f'{t:05X}', label(t), forced[t]) for t in sorted(forced)],
             sorted(forced), 'Unreached_tiles_forced_only.png')):
        with open(path, 'w', newline='') as f:
            w = csv.writer(f, lineterminator='\n')
            w.writerow(head)
            w.writerows(body)
        Image.fromarray(T.sheet(grey[tiles])).save(f'{top}/{sheet}')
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
    count = collections.Counter(r[1] for r in rows)
    print(f'{int((~blank).sum())} tiles not blank; {len(never)} never seen: ' + ', '.join(f'{n} {k}' for k, n in count.most_common()))
    print(f'{len(forced)} seen only in forced runs: ' + ', '.join(f'{n} {k}' for k, n in collections.Counter(forced.values()).most_common()))


if __name__ == '__main__':
    main(*sys.argv[1:])
