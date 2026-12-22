#!/usr/bin/env python3
"""Names for the routines that the program reaches through numbered tables, added to symbols/rom_names.csv.

Usage: names_from_tables.py build/p1.bin symbols/rom_names.csv docs/behaviours_seen.csv

A routine gets the name of its table and its lowest number in it (hexadecimal), e.g. Step_1A_Run. Rows already in the CSV are never
changed, so a better name given by hand stays. Behaviours (+$52 of an object) seen in MAME with one boss only take the name of that
boss: behaviours_seen.csv comes from tools/mame_behaviours.lua (side 04 enemies, 08 bosses, 28 shots of bosses).
"""
import collections
import csv
import sys

BOSSES = {3: 'Clawhead', 4: 'Frogger', 5: 'AquaSlug', 6: 'Eifflelyte', 7: 'Beetle', 8: 'Lavicus', 9: 'Famardy'}
# table, entries, name with {n} = number, what the number is
TABLES = [
    (0x0420DC, 95, 'Step_{n}_Init', 'player action step'), (0x042258, 95, 'Step_{n}_Run', 'player action step'),
    (0x03D2DA, 256, '{who}_{n}_Init', 'behaviour'), (0x03D6DA, 256, '{who}_{n}_Run', 'behaviour'),
    (0x03DADA, 41, 'HitReaction_{n}_Init', 'behaviour of an enemy or boss that was hit'),
    (0x03DB7E, 41, 'HitReaction_{n}_Run', 'behaviour of an enemy or boss that was hit'),
    (0x01D0E2, 30, 'ScenerySetup_{n}_Init', 'setup script value'), (0x01D15A, 30, 'ScenerySetup_{n}_Run', 'setup script value'),
    (0x01D1D2, 16, 'SceneryEvent_{n}_Init', 'behaviour script value'), (0x01D212, 16, 'SceneryEvent_{n}_Run', 'behaviour script value'),
    (0x0428A8, 23, 'Fx_{n}_Init', 'effect'), (0x042904, 23, 'Fx_{n}_Run', 'effect'),
    (0x02FF04, 68, 'Item_{n}_Effect', 'item'),
    (0x041400, 26, 'Story_{n}_Setup', 'story step'), (0x041468, 26, 'Story_{n}_Update', 'story step'),
    (0x04176A, 15, 'Select_{n}_Setup', 'step of the select screens'), (0x0417A6, 15, 'Select_{n}_Update', 'step of the select screens'),
    (0x00EAF8, 10, 'Ending_{n}_Setup', 'ending step'), (0x00EB36, 10, 'Ending_{n}_Update', 'ending step'),
    (0x04360E, 122, 'Text_{n}_Start', 'wTextTask value'),
    (0x008B4A, 32, 'TextUpdate_{n}', 'kind of fix-layer task'), (0x008BFA, 32, 'TextDraw_{n}', 'kind of fix-layer task'),
    (0x008748, 16, 'PalFx_{n}_Update', 'palette effect type'),
]


def main():
    rom = open(sys.argv[1], 'rb').read()
    rows = list(csv.DictReader(open(sys.argv[2], newline='')))
    seen = collections.defaultdict(set)
    for r in csv.DictReader(open(sys.argv[3], newline='')):
        seen[int(r['behaviour'], 16)].add((int(r['side'], 16), int(r['type'], 16)))
    have, names = {int(r['addr'], 16) for r in rows}, {r['name'] for r in rows}
    added = 0
    for table, count, pattern, what in TABLES:
        users = collections.defaultdict(list)
        for n in range(count):
            users[int.from_bytes(rom[table + 4 * n:table + 4 * n + 4], 'big')].append(n)
        for addr, numbers in users.items():
            if addr in have or addr >= 0x100000 or addr & 1:
                continue
            n, who = numbers[0], ''
            if '{who}' in pattern:
                used = set().union(*(seen[i] for i in numbers))
                bosses = {t for side, t in used if side in (0x08, 0x28) and t in BOSSES}
                n = next((i for i in numbers if seen[i]), n)
                who = 'Behaviour' if not used else 'Enemy' if not bosses else BOSSES[bosses.pop()] if len(bosses) == 1 else 'Boss'
                if any(side == 4 for side, _ in used) and who not in ('Enemy', 'Behaviour'):
                    who = 'Common'
            name = pattern.format(n=f'{n:02X}', who=who)
            if name in names:
                sys.exit(f'{name}: twice')
            note = f'{what} ${n:02X} of table ${table:06X}'
            if len(numbers) > 1:
                note += f', shared by {len(numbers)} numbers'
            if who == 'Behaviour':
                note += ', not seen in the logged runs'
            rows.append({'addr': f'{addr:06X}', 'name': name, 'tag': 'C', 'note': note})
            have.add(addr)
            names.add(name)
            added += 1
    rows.sort(key=lambda r: r['addr'])
    with open(sys.argv[2], 'w', newline='') as f:
        w = csv.DictWriter(f, ['addr', 'name', 'tag', 'note'], lineterminator='\n')
        w.writeheader()
        w.writerows(rows)
    print(f'{added} names added, {len(rows)} in all')


if __name__ == '__main__':
    main()
