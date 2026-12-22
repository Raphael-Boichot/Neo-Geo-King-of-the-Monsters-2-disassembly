#!/usr/bin/env python3
"""Write docs/enemy_table.md: enemy types, bosses, behaviours and the enemies of every battle, read from the program ROM.

Usage: enemies.py PROGRAM_IN_68000_ORDER OUT.md   (see docs/enemies.md for the formats)
`closure(rom)` also tells which behaviours can start at all: from the placed types, their move lists and hit reactions, and
the numbers written by the code (symbols/behaviours.csv gives the descriptions).
"""
import collections
import csv
import glob
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
LISTS, WAVES, TYPES, ENTRY, SETS = 0x049CF8, 0x04ABAE, 0x04CE0E, 0x04DA56, 0x04DBA6
BOSS_A, BOSS_B, ENEMY_A, ENEMY_B, SEQUENCES, REACTIONS = 0x04DC5A, 0x04E05A, 0x04E45A, 0x04ED9A, 0x04F6DA, 0x050322
EGG, DOOR = 0x04B9E8, 0x0425B4
STATS, PHASES = 0x029F0A, 0x0423D4
HIT_BOSS, HIT_ENEMY = (0x01C7DC, 0x01C99C), 0x01C99C
INIT, RUN = 0x03D2DA, 0x03D6DA
N_TYPES, N_WAVES = (ENTRY - TYPES) // 8, 45
BACKGROUND_NAMES = {0: 'battle 1, American city', 2: 'battle 2, French city', 3: 'battle 3, Grand Canyon', 4: 'battle 4, desert',
                    1: 'battle 5, sea bed', 5: 'battle 6, lava zone', 6: 'battle 7, hide-out', 7: 'versus game', 8: 'attract mode'}
BOSSES = {3: 'Clawhead', 4: 'Huge Frogger', 5: 'Aqua Slug', 6: 'Eifflelyte', 7: 'Beetle Master', 8: 'Lavicus', 9: 'Famardy'}
ITEMS = {0: '', 1: 'P', 2: 'power down', 3: 'energy +8', 4: 'energy +24', 5: 'energy +40', 6: '100', 7: '500', 8: '1000',
         9: 'item 9', 10: '1-up'}
CONTROLS = {0xFFF7: ('wait until no enemy is left', 0), 0xFFFA: ('stop the scroll here', 0), 0xFFF6: ('wait until no object is left', 0),
            0xFFFE: ('start the waves', 0), 0xFFFD: ('stop the waves', 0), 0xFFFC: ('wave list {}', 1), 0xFFFB: ('delay {}', 1),
            0xFFF9: ('wait until no enemy is left, then free the scroll', 0), 0xFFF8: ('again from the first step', 0)}


class Rom:
    def __init__(self, path):
        self.data = open(path, 'rb').read()

    def word(self, a):
        return int.from_bytes(self.data[a:a + 2], 'big')

    def long(self, a):
        return int.from_bytes(self.data[a:a + 4], 'big')

    def sequence(self, n):
        """behaviours of sequence n, without the zeros that end it"""
        return list(self.data[SEQUENCES + 8 * n:][:8].rstrip(b'\0'))

    def type(self, n):
        return self.data[TYPES + 8 * n:][:8]

    def entry(self, n):
        return list(self.data[ENTRY + 8 * n:][:8].rstrip(b'\0'))

    def records(self, a, end):
        """(kind, x, y) enemies and (control, argument) of one list, until $FFFF"""
        out = []
        while self.word(a) != 0xFFFF and a < end:
            w = self.word(a)
            if w in CONTROLS:
                n = CONTROLS[w][1]
                out.append((w, self.word(a + 2) if n else None))
                a += 2 + 2 * n
                if w == 0xFFF8:
                    break
            else:
                out.append((w, self.word(a + 2), self.word(a + 4)))
                a += 6
        return out

    def columns(self, bg):
        index, data = self.long(LISTS + 8 * bg), self.long(LISTS + 8 * bg + 4)
        ends = [self.long(LISTS + 8 * b) for b in range(9)] + [WAVES]
        end = min(e for e in ends if e > index)
        return [self.records(data + self.word(index + 2 * c), WAVES) for c in range((min(end, index + 480) - index) // 2)]

    def wave(self, n):
        index, data = self.long(WAVES + 8 * n), self.long(WAVES + 8 * n + 4)
        ends = [self.long(WAVES + 8 * i) for i in range(N_WAVES)] + [0x04B9E8]
        end = min((e for e in ends if e > index), default=index + 2)
        steps = []
        for i in range((end - index) // 2):
            steps.append(self.records(data + self.word(index + 2 * i), 0x04B66C))
            if any(r[0] == 0xFFF8 for r in steps[-1]):
                break
        return steps

    def moves(self, n):
        """sequence numbers a type can choose: (normal, while held or gripping)"""
        t = self.type(n)
        if t[0] == 8:                       # byte 6 is the set of the second shape of Eifflelyte and Famardy (+$59 set)
            return [[self.word(base + 64 * self.data[SETS + 2 * k + j] + 2 * i) for i in range(32)]
                    for k in ((t[4], t[6]) if t[1] in (6, 9) else (t[4],)) for j, base in ((0, BOSS_A), (1, BOSS_B))]
        a, b = self.data[SETS + 2 * t[4]], self.data[SETS + 2 * t[4] + 1]
        return [[self.word(base + 32 * s + 2 * i) for i in range(16)] for base, s in ((ENEMY_A, a), (ENEMY_B, b))]


def code_numbers(rom):
    """behaviours written by the code: {number: {routine}} from the source"""
    out = collections.defaultdict(set)
    for b in rom.data[DOOR:DOOR + 4]:       # the building that lets three enemies out
        out[b].add('SceneryEvent_02_Run')
    for f in sorted(glob.glob(os.path.join(ROOT, 'src', '*.s'))):
        routine, d7, d2 = '', None, None
        for line in open(f):
            m = re.match(r'(\w+):', line)
            if m and not m.group(1).startswith('loc_'):
                routine = m.group(1)
            m = re.search(r'(?:moveq|move\.[bw])\t#0x([0-9A-F]+),d7\b', line)
            if m:
                d7 = int(m.group(1), 16)
            m = re.search(r'(?:moveq|move\.[bw])\t#0x([0-9A-F]+),d2\b', line)
            if m:
                d2 = int(m.group(1), 16)
            if 'jsr\t(Enemy_SpawnAt)' in line and d2 is not None:
                out[d2].add(routine)
            m = re.search(r'#0x([0-9A-F]+),0x52\(a[0-3]\)', line)
            if m and not re.search(r'cmpi', line):
                out[int(m.group(1), 16)].add(routine)
            if re.search(r'jsr\t\((Enemy_SpawnTyped|Enemy_SpawnChild|Boss_SpawnShot)', line) and d7 is not None:
                out[d7].add(routine)
    return out


def placed(rom):
    """{type number: {where}}"""
    out = collections.defaultdict(set)
    lists = collections.defaultdict(set)
    for bg in range(9):
        for records in rom.columns(bg):
            for r in records:
                if r[0] in CONTROLS:
                    if r[0] == 0xFFFC:
                        lists[r[1]].add(bg)
                else:
                    out[r[0]].add(bg)
    todo = list(lists)
    while todo:
        n = todo.pop()
        for step in rom.wave(n):
            for r in step:
                if r[0] == 0xFFFC and not lists[n] <= lists[r[1]]:
                    lists[r[1]] |= lists[n]
                    todo.append(r[1])
                elif r[0] not in CONTROLS:
                    out[r[0]] |= lists[n]
    return out, lists


def closure(rom):
    """({behaviour: {boss or 'enemy'}} for the placed types, {number: routines} for the code)"""
    used = collections.defaultdict(set)
    egg = {rom.word(EGG + 2 * i) for i in range(32)} - {0xFFFF}      # let out by the egg $EC
    for n in set(placed(rom)[0]) | egg:
        t = rom.type(n)
        who = BOSSES.get(t[1], f'type ${t[1]:02X}') if t[0] == 8 else f'type ${t[1]:02X}'
        for seqs in rom.moves(n):
            for s in seqs:                  # 0 and 1 fill the unused places
                for b in rom.sequence(s) if 1 < s < (REACTIONS - SEQUENCES) // 8 else []:
                    used[b].add(who)
        if t[0] == 8:
            for i in range(256):
                s = rom.word(REACTIONS + 512 * t[5] + 2 * i)
                for b in rom.sequence(s) if 1 < s < (REACTIONS - SEQUENCES) // 8 else []:
                    used[b].add(who)
            for b in rom.data[HIT_BOSS[0]:HIT_BOSS[1]]:
                if b:
                    used[b].add('any boss')
        else:
            for b in rom.data[HIT_ENEMY + 8 * (t[1] - 10):][:8]:
                if b:
                    used[b].add(who)
    # the 15 parts of Famardy: created at $0297C6 with type $25 and set $0E, not from an enemy number
    parts = [rom.word(ENEMY_A + 32 * rom.data[SETS + 2 * 0x0E] + 2 * i) for i in range(16)]
    for b in [b for s in parts if 1 < s < (REACTIONS - SEQUENCES) // 8 for b in rom.sequence(s)] + \
            [b for b in rom.data[HIT_ENEMY + 8 * (0x25 - 10):][:8] if b]:
        used[b].add('parts of Famardy')
    return used, live_code(rom, used)


def live_code(rom, used):
    """code_numbers without the routines of behaviours that nothing starts"""
    with open(os.path.join(ROOT, 'symbols', 'rom_names.csv')) as f:
        names = {int(r['addr'], 16): r['name'] for r in csv.DictReader(f)}
    owner = collections.defaultdict(set)
    for b in range(256):
        for table in (INIT, RUN):
            owner[names.get(rom.long(table + 4 * b))].add(b)
    written = code_numbers(rom)
    out, live = {}, set(used)
    while True:
        out = {b: {r for r in rs if r not in owner or owner[r] & live} for b, rs in written.items()}
        out = {b: rs for b, rs in out.items() if rs}
        if live >= set(out):
            return out
        live |= set(out)


def descriptions():
    with open(os.path.join(ROOT, 'symbols', 'behaviours.csv')) as f:
        return {int(r['number'], 16): r for r in csv.DictReader(f)}


def seen():
    out = collections.defaultdict(set)
    with open(os.path.join(ROOT, 'docs', 'behaviours_seen.csv')) as f:
        for r in csv.DictReader(f):
            out[int(r['behaviour'], 16)].add((int(r['side'], 16), int(r['type'], 16)))
    return out


def item(n):
    return ITEMS.get(n, f'random box ${n:02X}')


def show(b):
    return ' '.join(f'{x:02X}' for x in b) or '-'


def main(src, out):
    rom = Rom(src)
    used, code = closure(rom)
    where, lists = placed(rom)
    text, met = descriptions(), seen()
    empty = rom.long(INIT + 4 * 0x74)
    lines = ['# Enemies: tables of the program', '',
             'Generated by `tools/enemies.py` (`make enemies`); do not edit. The formats are explained in [enemies.md](enemies.md).', '',
             '## Behaviours', '',
             'Tag C: filmed in MAME, started by hand (forced). Seen: the behaviour ran in the logged battles. Started by: enemy types and bosses whose lists hold the number, or `code` when a',
             'routine writes it. **never**: the retail game has no way to start it (I, code read; every number seen in MAME has a way in this table).', '',
             '| $ | Kind | Description | Tag | Seen | Started by |', '|---|---|---|---|---|---|']
    for b in range(256):
        if rom.long(INIT + 4 * b) == empty and rom.long(RUN + 4 * b) == empty or b not in text and b not in used:
            continue
        r = text.get(b, {'kind': '', 'description': 'not described', 'tag': '?'})
        by = sorted(used.get(b, ()))
        by = by[:4] + ['...'] if len(by) > 5 else by
        if b in code:
            by.append('code')
        lines.append(f"| {b:02X} | {r['kind']} | {r['description']} | {r['tag']} | {'yes' if b in met else ''} | {', '.join(by) or '**never**'} |")
    lines += ['', '## Bosses', '', 'Energy and pace per difficulty (0 to 7): a new reaction to the player is looked for every "reaction" frames.', '',
              '| Boss | Type | Energy | Speed at 0 / 7 | Reaction at 0 to 7 (frames) |', '|---|---|---|---|---|']
    for t, name in BOSSES.items():
        rows = [rom.data[STATS + 128 * (t - 3) + 16 * d:][:16] for d in range(8)]
        energy = sorted({int.from_bytes(r[12:14], 'big') for r in rows})
        react = [int.from_bytes(r[10:12], 'big') for r in rows]
        lines.append(f"| {name} | {t} | {', '.join(map(str, energy))} | {rows[0][0]} / {rows[7][0]} | {', '.join(map(str, react))} |")
    lines += ['', 'Moves by energy. A boss draws one of 8 sequences at random; the window slides from the last ones (much energy) to the first ones',
              '(no energy left), so its first lines are the moves of the end of the fight.', '']
    for n in range(15):
        t = rom.type(n)
        if n not in where:
            continue
        a = rom.moves(n)[0]
        lines += [f"### Type {n}: {BOSSES[t[1]]} ({', '.join(BACKGROUND_NAMES[b] for b in sorted(where[n]))})", '',
                  '| Sequences | Behaviours |', '|---|---|']
        for k in range(0, 32, 4):
            lines.append(f"| {k} to {k + 3} | {' / '.join(show(rom.sequence(s)) for s in a[k:k + 4])} |")
        lines.append('')
    lines += ['## Enemy types', '', f'{N_TYPES} records of 8 bytes. "Moves" is the cycle of behaviours after the entry.', '',
              '| Number | Type | Palette + | Entry | Moves | Item | Placed in |', '|---|---|---|---|---|---|---|']
    for n in range(15, N_TYPES):
        t = rom.type(n)
        cycle = []
        for s in rom.moves(n)[0] if t[1] else []:
            q = show(rom.sequence(s))
            if q not in cycle:
                cycle.append(q)
        lines.append(f"| ${n:03X} | ${t[1]:02X} | {t[2] or ''} | {show(rom.entry(t[3]))} | {' / '.join(cycle)} | {item(t[6])} | "
                     f"{', '.join(map(str, sorted(where[n]))) if n in where else '**nowhere**'} |")
    lines += ['', '## Placed enemies, per background', '', 'x, y are relative to the camera; -x means that the enemy looks to the right.', '']
    for bg in range(9):
        lines += [f'### Background {bg} ({BACKGROUND_NAMES[bg]})', '', '| Column | Records |', '|---|---|']
        for c, records in enumerate(rom.columns(bg)):
            if records:
                lines.append(f'| {c} | {fmt(records)} |')
        lines.append('')
    lines += ['## Waves', '']
    for n in range(N_WAVES):
        steps = rom.wave(n)
        names = ', '.join(map(str, sorted(lists[n]))) if n in lists else 'nowhere'
        lines += [f'### List {n} (background {names})', '', '| Step | Records |', '|---|---|']
        lines += [f'| {i} | {fmt(r) or "nothing"} |' for i, r in enumerate(steps)]
        lines.append('')
    open(out, 'w').write('\n'.join(lines).rstrip() + '\n')


def fmt(records):
    out = []
    for r in records:
        if r[0] in CONTROLS:
            out.append(CONTROLS[r[0]][0].format(r[1]))
        else:
            x, y = r[1] - 65536 if r[1] > 0x7FFF else r[1], r[2] - 65536 if r[2] > 0x7FFF else r[2]
            out.append(f'${r[0]:03X} at {x}, {y}')
    return '; '.join(out)


if __name__ == '__main__':
    main(*sys.argv[1:])
