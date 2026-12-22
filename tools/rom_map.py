#!/usr/bin/env python3
"""Byte map of the program: one pixel per byte, 1024 bytes per row (1 MB = 1024 rows).

Usage: rom_map.py PROGRAM_IN_68000_ORDER OUT.png   (run from the repository root)
Colour = what the byte is, brightness = its value, as in the Sengoku 2 map. Code comes from src/*.s, code that ran from
coverage/*.txt, data from the named tables below (the end of a block is the start of the next one).
"""
import glob
import glob
import re
import sys

import numpy as np
from PIL import Image, ImageDraw

KINDS = {'run': ((90, 220, 90), 'code run in MAME'), 'code': ((235, 200, 60), 'code traced, not run yet'),
         'palette': ((235, 90, 200), 'palettes'), 'sprite': ((80, 150, 255), 'pictures and their tile lists'),
         'ground': ((60, 210, 220), 'backgrounds and terrain'), 'data': ((170, 170, 170), 'other data'),
         'free': ((60, 30, 30), 'free ($FF fill)')}
BLOCKS = [(0x0549AC, 'sprite'), (0x054E00, 'data'), (0x080000, 'palette'), (0x084000, 'sprite'), (0x0D6000, 'ground'),
          (0x0F5000, 'sprite')]


def main(src, out):
    rom = np.frombuffer(open(src, 'rb').read(), np.uint8)
    names = list(KINDS)
    kind = np.full(len(rom), names.index('data'))
    for (a, k), (b, _) in zip(BLOCKS, BLOCKS[1:] + [(len(rom), '')]):
        kind[a:b] = names.index(k)
    code = [int(m.group(1), 16) for m in re.finditer(r'\| ([0-9A-F]{6})(?::|$)', ''.join(open(f).read() for f in sorted(glob.glob('src/*.s'))), re.M)]
    ran = {int(line.split()[0], 16) for f in glob.glob('coverage/*.txt') for line in open(f) if line[:1] not in '#\n'}
    code = sorted(set(code))
    for a, b in zip(code, code[1:] + [code[-1] + 2]):
        kind[a:min(b, a + 10)] = names.index('run' if a in ran else 'code')
    for m in re.finditer(rb'\xff{64,}', rom.tobytes()):
        kind[m.start():m.end()] = names.index('free')
    colours = np.array([KINDS[k][0] for k in names], np.uint16)
    light = 90 + rom.astype(np.uint16) * 165 // 255
    picture = (colours[kind] * light[:, None] // 255).astype(np.uint8).reshape(-1, 1024, 3)
    page = Image.new('RGB', (1024 + 290, picture.shape[0]))
    page.paste(Image.fromarray(picture), (60, 0))
    draw = ImageDraw.Draw(page)
    for row in range(0, picture.shape[0], 64):
        draw.text((4, row), f'${row * 1024:06X}', fill=(255, 255, 255))
    for i, k in enumerate(names):
        n = int((kind == i).sum())
        draw.rectangle((1094, 10 + 40 * i, 1106, 22 + 40 * i), fill=KINDS[k][0])
        draw.text((1112, 10 + 40 * i), f'{KINDS[k][1]}\nabout {n / 1024:.0f} KB', fill=(255, 255, 255))
        print(k, n)
    page.save(out)


if __name__ == '__main__':
    main(*sys.argv[1:])
