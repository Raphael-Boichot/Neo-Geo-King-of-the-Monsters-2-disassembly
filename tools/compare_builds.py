#!/usr/bin/env python3
"""List the stage data that the older revision and the prototype have different from the retail program.

Usage: compare_builds.py RETAIL.bin ROMS_MVS_FOLDER
RETAIL.bin is in 68000 order (build/p1.bin). The other builds come from ROMS_MVS_FOLDER/kotm2a and kotm2p.
Prints a Markdown table: delays between the groups of enemies, places of enemies, items dropped, and the tables that are equal.
"""
import sys

SCROLL, WAVES, TYPES = 0x049CF8, 0x04ABAE, 0x04CE0E      # Enemy_Lists, the lists read by $01BDC2, Enemy_Types
SCROLL_BACKGROUNDS, SCROLL_STEPS = 8, 120                # background 8 has no full index
WAVE_LISTS, WAVE_STEPS = 45, 8
SAME = [('Grapple_MaskByDifficulty', 0x0043F0, 0x30), ('Grapple_Masks', 0x004420, 0x20), ('boss and enemy settings', 0x029F0A, 7 * 128), ('HiddenItem_Spots', 0x040976, 0x20),
        ('Scenery_Types', 0x052A22, 85 * 4), ('Item_Scores', 0x03015C, 0x40)]


def word(b, a):
    return int.from_bytes(b[a:a + 2], 'big')


def long(b, a):
    return int.from_bytes(b[a:a + 4], 'big')


def swap(b):
    out = bytearray(b)
    out[0::2], out[1::2] = b[1::2], b[0::2]
    return bytes(out)


def load(folder):
    """The two other programs, in 68000 order."""
    def read(name):
        with open(f'{folder}/{name}', 'rb') as f:
            return f.read()
    older = swap(read('kotm2a/039_p1.p1') + read('039-p2.p2'))
    proto = bytearray(0x100000)
    proto[0::2], proto[1::2] = read('kotm2p/proto_039-p2.p2'), read('kotm2p/proto_039-p1.p1')
    return {'older revision': older, 'prototype': bytes(proto)}


def enemy_list(b, address):
    """Records of one list: (type, x, y), or (command, value) for $FFFB (delay) and $FFFC (next list)."""
    out = []
    while word(b, address) != 0xFFFF and len(out) < 100:
        w = word(b, address)
        if w >= 0xFFF6:
            size = 4 if w in (0xFFFB, 0xFFFC) else 2
        else:
            size = 6
        out.append(tuple(word(b, address + k) for k in range(0, size, 2)))
        address += size
    return out


def lists(b, table, count, steps):
    for n in range(count):
        index, data = long(b, table + 8 * n), long(b, table + 8 * n + 4)
        for step in range(steps):
            yield (n, step), enemy_list(b, data + word(b, index + 2 * step))


def signed(v):
    return v - 0x10000 if v >= 0x8000 else v


def show(record):
    if record[0] == 0xFFFB:
        return f'delay {record[1]}'
    if len(record) == 3:
        return f'enemy ${record[0]:03X} at {signed(record[1])}, {signed(record[2])}'
    return ' '.join(f'${w:04X}' for w in record)


def main(retail_name, folder):
    with open(retail_name, 'rb') as f:
        retail = f.read()
    for name, other in load(folder).items():
        # the tables moved by a few bytes: find the enemy types by their first entries, the lists move with them
        shift = other.find(retail[TYPES:TYPES + 64]) - TYPES
        rows = []
        for what, table, count, steps in (('scroll', SCROLL, SCROLL_BACKGROUNDS, SCROLL_STEPS), ('group', WAVES, WAVE_LISTS, WAVE_STEPS)):
            # the lists moved less than the types when the action steps between them changed size
            move = next(m for m in (0, -4, -8, -12) if 0x49000 < long(other, table + m) < 0x4D000
                        and long(other, table + m) - long(retail, table) == m)
            old = dict(lists(other, table + move, count, steps))
            for key, new in lists(retail, table, count, steps):
                for a, b in zip(old[key], new):
                    if a != b:
                        rows.append((f'{what} list {key[0]}, step {key[1]}', show(a), show(b)))
        for n in range(0x250):
            a, b = other[TYPES + shift + 8 * n + 6], retail[TYPES + 8 * n + 6]
            if a != b and retail[TYPES + 8 * n:TYPES + 8 * n + 6] == other[TYPES + shift + 8 * n:TYPES + shift + 8 * n + 6]:
                rows.append((f'item of enemy ${n:03X}', f'${a:02X}', f'${b:02X}'))
        print(f'### {name}\n')
        if rows:
            print('| Where | Before | Retail |\n|---|---|---|')
            for r in rows:
                print('| ' + ' | '.join(r) + ' |')
        else:
            print('No difference in the enemy lists or the items dropped.')
        print('\nSame tables: ' + ', '.join(t for t, a, n in SAME if other.find(retail[a:a + n]) >= 0))
        print('Different tables: ' + (', '.join(t for t, a, n in SAME if other.find(retail[a:a + n]) < 0) or 'none') + '\n')


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
