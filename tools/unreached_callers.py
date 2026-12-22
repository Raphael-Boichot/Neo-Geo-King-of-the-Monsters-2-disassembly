#!/usr/bin/env python3
"""Code that can show each group of unreached tiles.

Usage: unreached_callers.py OUT.csv   (run from the repository root; make unreached-callers)
For each label of docs/unreached/unreached_labels.csv and forced_only.csv: a label TT:AA is action AA of sprite type TT, and the code that
asks for an action writes its number in +$04 of the sprite block. Every `move.w #AA,0x4(aN)` of src/ is listed with its routine, `*` when no
run of coverage/ executed it. The type of the sprite is not known from the instruction, so sites in a part of the program that never handles
this type are left out (PARTS), and the rest is a lead to check, not a proof (I). An action can also come from a table or a sum: such a group
has no site here.
"""
import csv
import glob
import re
import sys
from collections import Counter, defaultdict

# parts of the program that write the sprites of each kind of type (symbols/modules.csv)
PLAYER, BOSS = {'player.s'}, {'enemies.s', 'items_bosses.s'}
PARTS = [(range(0, 3), PLAYER), (range(3, 10), BOSS), (range(0x30, 0x65), {'scenery.s'})]


def main(out):
    covered = {line.strip() for f in glob.glob('coverage/*.txt') for line in open(f)}
    sites = defaultdict(list)
    for path in sorted(glob.glob('src/*.s')):
        routine = '-'
        for line in open(path):
            m = re.match(r'([A-Za-z_]\w*):', line)
            if m and not m.group(1).startswith('loc_'):
                routine = m.group(1)
            m = re.match(r'\tmove\.w\t#0x([0-9A-F]+),0x4\(a\d\)\t\| ([0-9A-F]{6})', line)
            if m:
                sites[int(m.group(1), 16)].append((path[4:], routine, m.group(2)))
    groups = {}
    for name in ('unreached_labels', 'forced_only'):
        for label, n in Counter(r['label'] for r in csv.DictReader(open(f'docs/unreached/{name}.csv'))).items():
            groups[name, label] = n
    rows = []
    for (name, label), n in sorted(groups.items()):
        m = re.fullmatch(r'([0-9A-F]{2}):([0-9A-F]{2})', label)
        found = []
        if m:
            kind, action = int(m.group(1), 16), int(m.group(2), 16)
            parts = next((p for r, p in PARTS if kind in r), None)
            found = [f'{r} ${a}{"" if a in covered else "*"}' for f, r, a in sites[action] if parts is None or f in parts]
        rows.append([name, label or '-', n, len(found), '; '.join(found)])
    with open(out, 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['list', 'group', 'tiles', 'sites', 'code (* = never executed in coverage/)'])
        w.writerows(rows)
    asked = [r for r in rows if re.fullmatch(r'..:..', r[1])]
    print(f'{len(rows)} groups; {len(asked)} actions, {sum(r[3] > 0 for r in asked)} with a direct site')


if __name__ == '__main__':
    main(sys.argv[1])
