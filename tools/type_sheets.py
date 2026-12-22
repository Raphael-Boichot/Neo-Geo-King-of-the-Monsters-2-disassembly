#!/usr/bin/env python3
"""One sheet of stills per character, boss and enemy, taken in the game's own hidden viewer by type and action.

Usage: type_sheets.py list                    prints "type background Y LIST" lines, for the variables of tools/mame_type_view.lua
       type_sheets.py sheets SNAP_DIR...      builds docs/characters/sheets/TT_Name.png and docs/characters/TT_Name.png from the TT_AA.png pictures
       type_sheets.py page                    rewrites the table of docs/characters.md
(run from the repository root, build/p1.bin needed for list)
Each action is shown once, with its middle frame; an action whose list of frames is the same as an earlier one of its type is left out, and so is
a picture where nothing is drawn. Names and first pictures come from symbols/sprite_types.csv. Frames are 320 x 224, three per row.
A type with two heights (y column) is filmed twice, in two folders: the second is used for the actions that are off the screen in the first.
"""
import csv
import glob
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join('docs', 'characters')
TEXT_TOP = 184                              # the numbers of the viewer are below


def types():
    return [r for r in csv.DictReader(open('symbols/sprite_types.csv')) if r['sheet'] == 'yes']


def jobs():
    import unused_actions as A
    import unused_tiles as U
    rom = U.Rom(open('build/p1.bin', 'rb').read())
    for r in types():
        t, first = int(r['type'], 16), {}
        for a in range(24 if t >= A.SCENERY else 128):
            content = A.frames(rom, rom.word(rom.long(A.ACTIONS + 4 * t) + 2 * a))
            if content:
                first.setdefault(content, a)
        acts = sorted((a, len(content) // 2) for content, a in first.items())
        for y in r['y'].split('/'):
            print(r['type'], r['background'], y, f"{t:02X}:0:" + ','.join(f'{a:X}.{f:X}' for a, f in acts))


def drawn(im):
    a = np.asarray(im)[:TEXT_TOP]
    return (a != a[0, 0]).any()


def smaller(im):
    """palette picture when it has 256 colours at most: same pixels, smaller file"""
    return im.quantize(256, dither=Image.Dither.NONE) if im.getcolors(256) else im


def sheets(folders):
    os.makedirs(os.path.join(OUT, 'sheets'), exist_ok=True)
    for r in types():
        first = {}                          # action: its first picture where something is drawn, in the order of the folders
        for d in folders:
            for f in glob.glob(os.path.join(d, r['type'] + '_??.png')):
                if os.path.basename(f) not in first and drawn(Image.open(f).convert('RGB')):
                    first[os.path.basename(f)] = f
        files = [first[k] for k in sorted(first)]
        ims = [Image.open(f).convert('RGB') for f in files]
        name = r['type'] + '_' + r['name'].replace(' ', '_') + '.png'
        gap, w, h = 4, 320, 224
        o = Image.new('RGB', (3 * w + 2 * gap, (len(ims) + 2) // 3 * (h + gap) - gap), (255, 255, 255))
        for k, im in enumerate(ims):
            o.paste(im, (k % 3 * (w + gap), k // 3 * (h + gap)))
        smaller(o).save(os.path.join(OUT, 'sheets', name), optimize=True)
        one = [f for f in files if f.endswith(f"_{r['picture']}.png")]
        smaller(Image.open(one[0]).convert('RGB')).save(os.path.join(OUT, name), optimize=True)
        print(name, len(ims), 'actions drawn')


def page():
    """table between the two marks of the page"""
    rows = ['| Type | Name | Kind | Tag | Actions | Picture |', '|---|---|---|---|---:|---|']
    for r in types():
        name = r['type'] + '_' + r['name'].replace(' ', '_') + '.png'
        im = Image.open(os.path.join(OUT, 'sheets', name)).convert('RGB')
        n = sum(im.getpixel((x, y)) != (255, 255, 255) for y in range(0, im.height, 228) for x in (0, 324, 648))
        rows.append(f"| `${r['type']}` | {r['name']} | {r['kind']} | {r['tag']} | [{n}](characters/sheets/{name}) | ![{r['name']}](characters/{name}) |")
    text = open('docs/characters.md').read()
    a, b = '<!-- table -->\n', '<!-- end of table -->'
    head, rest = text.split(a)
    open('docs/characters.md', 'w').write(head + a + '\n'.join(rows) + '\n' + b + rest.split(b)[1])


if __name__ == '__main__':
    if sys.argv[1:] == ['list']:
        jobs()
    elif sys.argv[1:] == ['page']:
        page()
    elif len(sys.argv) > 2 and sys.argv[1] == 'sheets':
        sheets(sys.argv[2:])
    else:
        sys.exit(__doc__)
