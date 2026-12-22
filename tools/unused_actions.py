#!/usr/bin/env python3
"""List the animations (sprite type, action) of the program and tell which ones the MAME runs played.

Usage: unused_actions.py PROGRAM_IN_68000_ORDER ACTIONS_SEEN.csv OUT.csv
ACTIONS_SEEN.csv: type,action,how (docs/unreached/actions_seen.csv), merged from logs of tools/mame_actions.lua.
OUT.csv gets one line per animation with at least one frame that no run displayed; equal pictures are listed once.
"""
import csv
import sys

import unused_tiles as U

ACTIONS, TYPES = 0x055358, 101  # one table of picture numbers per type
SCENERY = 0x30                  # types from here on have 24 actions, the others 128
CARRIED = [a + m for a in (0x0C, 0x10, 0x14) for m in range(3)]  # building held by monster m, code at $0140A6 and $0141BC


def frames(rom, picture):
    """(size number, frame) list of a picture, or None when the number is not used."""
    if picture >= 0x800:
        return None
    a, out = U.FRAMES + rom.word(U.PICTURES + 2 * picture) * 16, []
    while a < len(rom) and len(out) < 300:
        flags, size = rom.word(a), rom.word(a + 2)
        n = rom[U.SIZE_INDEX + ((size & 15) | ((size & 0xF00) >> 4))]
        if n >= U.SIZES or (flags & 0xFFF) >= U.frame_count(rom, n):
            return None
        if ((size >> 8) + 1) * ((size & 255) + 1) * 4 != rom.word(U.SIZE_BYTES + 2 * n):
            return None
        out.append((n, flags & 0xFFF))
        if flags & 0x5000:
            return tuple(out)
        a += 4
    return None


def main(program, seen_csv, out):
    rom = U.Rom(open(program, 'rb').read())
    tables = [rom.long(ACTIONS + 4 * t) for t in range(TYPES)]
    seen = {(int(r['type'], 16), int(r['action'], 16)) for r in csv.DictReader(open(seen_csv))}
    shown = {f for t, a in seen if t < TYPES for f in frames(rom, rom.word(tables[t] + 2 * a)) or ()}
    rows, done = [], set()
    for t, table in enumerate(tables):
        for a in range(24 if t >= SCENERY else 128):
            picture = rom.word(table + 2 * a)
            content = frames(rom, picture)
            if not content or content in done or all(f in shown for f in content):
                continue
            done.add(content)
            why = 'building carried by a monster' if t >= SCENERY and a in CARRIED else ''
            rows.append((f'{t:02X}', f'{a:02X}', picture, len(set(content)), why))
    with open(out, 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(('type', 'action', 'picture', 'frames', 'note'))
        w.writerows(rows)
    other = sum(not r[4] for r in rows)
    print(f'{len(seen)} animations played, {len(rows)} never displayed: {len(rows) - other} carried buildings, {other} others')


if __name__ == '__main__':
    main(*sys.argv[1:])
