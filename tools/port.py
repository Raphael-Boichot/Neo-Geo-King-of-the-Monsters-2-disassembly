#!/usr/bin/env python3
"""Source of the two other programs from the names of the retail one: older revision (kotm2a) and prototype (kotm2p).

Usage: port.py SET [out_dir]        SET = kotm2a or kotm2p, out_dir = builds/SET by default (needs the dumps)
       port.py check                assembles builds/*/src and compares the P ROMs with the SHA-1s of roms.sha1 (no dump needed)

1. Aligns the 16-bit words of both programs (address words masked) and writes <out_dir>/map.csv: the parts that correspond, with their shift.
2. Moves every address of symbols/*.csv and tools/hints.txt through that map, into build/port/SET/symbols.
3. Compares the traced instructions of both builds at the corresponding places (a check of the map).
4. Runs tools/gen_source.py, which stops unless the source rebuilds the dump byte for byte. Files equal to those of src/ are not kept.
5. Writes <out_dir>/changes.diff: the two sources compared without comments.
Labels keep the retail address in their name (loc_00A7F2 is the same place in the three sources); a label without
counterpart in the retail program ends with `a` (older revision) or `p` (prototype).
Nothing is written by hand in builds/: names go in symbols/, then `make source builds-source`.
"""
import bisect
import csv
import difflib
import filecmp
import hashlib
import importlib
import os
import re
import shutil
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import compare_builds as C  # noqa: E402
import gen_source as G      # noqa: E402

ROOT = os.path.dirname(HERE)
SETS = {'kotm2a': ('older revision', 'a'), 'kotm2p': ('prototype', 'p')}
P1_WORDS = 0x40000
GRAM = 8


def masked(b):
    """Words of P1; the low word of a ROM address (after a word of 0 to $F) is replaced, since every address moves."""
    w = struct.unpack(f'>{P1_WORDS}H', b[:2 * P1_WORDS])
    return [-1 if i and w[i - 1] <= 0xF and v > 0x1F else v for i, v in enumerate(w)]


def anchors(a, b):
    """Longest increasing chain of groups of 8 words found once in each program."""
    def groups(x):
        seen = {}
        for i in range(len(x) - GRAM + 1):
            k = tuple(x[i:i + GRAM])
            seen[k] = -1 if k in seen else i
        return seen
    ga, gb = groups(a), groups(b)
    pairs = sorted((i, gb[k]) for k, i in ga.items() if i >= 0 and gb.get(k, -1) >= 0)
    tails, at, before = [], [], []
    for n, (_, j) in enumerate(pairs):
        k = bisect.bisect_left(tails, j)
        tails[k:k + 1] = [j]
        at[k:k + 1] = [n]
        before.append(at[k - 1] if k else None)
    n, chain = at[-1], []
    while n is not None:
        chain.append(pairs[n])
        n = before[n]
    return chain[::-1]


def align(retail, other):
    """[(retail start, retail end, other start)] in bytes: the parts that correspond."""
    a, b = masked(retail), masked(other)
    match = {}
    for i, j in anchors(a, b):
        for q in range(GRAM):
            match[i + q] = j + q
    last = -1
    for i in sorted(match):                     # overlapping groups around an insertion: keep the order
        if match[i] <= last:
            del match[i]
        else:
            last = match[i]
    known = sorted(match)
    pi = pj = 0
    for i in known + [len(a)]:
        j = match.get(i, len(b))
        n = i - pi
        if n > 0 and j > pj and max(n, j - pj) < 4000:          # longer gaps are the free areas
            if n == j - pj:
                match.update((pi + q, pj + q) for q in range(n))
            else:
                for x, y, size in difflib.SequenceMatcher(None, a[pi:i], b[pj:j], autojunk=False).get_matching_blocks():
                    match.update((pi + x + q, pj + y + q) for q in range(size))
        pi, pj = i + 1, j + 1
    parts = []
    for i in sorted(match):
        if parts and parts[-1][1] == i and match[i] - i == parts[-1][2] - parts[-1][0]:
            parts[-1][1] = i + 1
        else:
            parts.append([i, i + 1, match[i]])
    return [(2 * x, 2 * y, 2 * z) for x, y, z in parts]


class Map:
    def __init__(self, parts):
        self.parts, self.starts, self.extra = parts, [p[0] for p in parts], {}

    def __call__(self, a):
        """Address in the other program, or None; P2 is the same in all builds."""
        if a >= 2 * P1_WORDS or a < 0:
            return a
        if a in self.extra:
            return self.extra[a]
        k = bisect.bisect_right(self.starts, a) - 1
        if k < 0 or a >= self.parts[k][1]:
            return None
        return a - self.parts[k][0] + self.parts[k][2]

    def back(self, b):
        """Retail address of an address of the other program, or None."""
        if b >= 2 * P1_WORDS:
            return b
        k = bisect.bisect_right([p[2] for p in self.parts], b) - 1
        a = b - self.parts[k][2] + self.parts[k][0]
        return a if k >= 0 and a < self.parts[k][1] else None

    def text(self, s):
        def one(m):
            v = int(m.group(1), 16)
            new = self(v) if 0x400 <= v < 0x80000 else v
            return m.group(0) + ' of retail' if new is None else f'${new:06X}'
        return re.sub(r'\$([0-9A-F]{6})\b', one, s)


def references(t, g, rom):
    """{address of an instruction or of a long of the data: ROM address that it holds}"""
    held = {o: int.from_bytes(rom[o:o + 4], 'big') for o in g.ptr_longs}
    for a, ins in t.insn.items():
        v = t.branch_target(ins) if ins.operands and ins.operands[-1].type == G.T.m.M68K_OP_BR_DISP else t.ea_target(ins)[0]
        if v is not None and G.T.in_rom(v):
            held[a] = v
    return held


def add_targets(m, t, held, other):
    """Labels follow the addresses that point to them: this finds the routines whose first words changed."""
    u, votes, targets = G.T.Tracer(other), {}, set(held.values())
    for a, v in held.items():
        b = m(a)
        if b is None or v >= 2 * P1_WORDS:
            continue
        if a in t.insn:
            ins = u.decode(b)
            if ins is None or ins.mnemonic != t.insn[a].mnemonic or not ins.operands:
                continue
            new = u.branch_target(ins) if ins.operands[-1].type == G.T.m.M68K_OP_BR_DISP else u.ea_target(ins)[0]
        else:
            new = int.from_bytes(other[b:b + 4], 'big')
        if new is not None and 0x400 <= new < 2 * P1_WORDS:
            votes.setdefault(v, []).append(new)
    for v, found in votes.items():
        best = max(set(found), key=found.count)
        old = m.back(best)
        if old != v and old in targets and m(old) == best:    # taken by another label: a row less in a table (StageCommands of kotm2p)
            continue
        if 2 * found.count(best) > len(found) and m(v) != best:
            m.extra[v] = best


def port_symbols(m, folder, labels, lost):
    """Write the moved copies of symbols/ and tools/hints.txt."""
    shutil.rmtree(folder, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, 'symbols', 'bios'), os.path.join(folder, 'bios'))
    shutil.copy(os.path.join(ROOT, 'symbols', 'ram.csv'), folder)

    def rewrite(name, change):
        with open(os.path.join(ROOT, 'symbols', name), newline='') as f:
            rows = list(csv.DictReader(f))
        out = [r for r in (change(dict(r)) for r in rows) if r]
        with open(os.path.join(folder, name), 'w', newline='') as f:
            w = csv.DictWriter(f, list(rows[0]), lineterminator='\n')
            w.writeheader()
            w.writerows(out)

    def move(r, name, *keys):
        for k in keys:
            new = m(int(r[k], 16))
            if new is None:
                lost.append(f'{name} {r[k]} {r.get("name") or r.get("fields") or r.get("file") or ""}')
                return None
            r[k] = f'{new:06X}'
        for k in ('note', 'fields'):
            if k in r:
                r[k] = m.text(r[k] or '')
        return r

    def table(r):
        a = int(r['start'], 16)
        if any(m(a + int(r['step']) * i) != (m(a) or 0) + int(r['step']) * i for i in range(int(r['count']))):
            sys.exit(f'pointers.csv: the table {r["start"]} is not in one piece')
        r['reader'] = r['reader'] and f'{m(int(r["reader"], 16)) or 0:06X}'
        return move(r, 'pointers.csv', 'start')

    def layout(r):
        r['end'] = f'{(m(int(r["end"], 16) - 1) or -1) + 1:06X}'
        if r['end'] == '000000':
            sys.exit(f'data_layout.csv: no counterpart for the end of {r["start"]}')
        if r['row'].startswith('lists'):
            kind, tbl, n = r['row'].split()
            r['row'] = f'{kind} {m(int(tbl, 16)):06X} {n}'
        return move(r, 'data_layout.csv', 'start')
    rewrite('rom_names.csv', lambda r: move(r, 'rom_names.csv', 'addr'))
    rewrite('modules.csv', lambda r: move(r, 'modules.csv', 'start'))
    rewrite('constants.csv', lambda r: move(r, 'constants.csv', 'value'))
    rewrite('pointers.csv', table)
    rewrite('data_layout.csv', layout)
    with open(os.path.join(folder, 'auto_names.csv'), 'w') as f:
        f.write('addr,name\n')
        for a, name in sorted(labels.items()):
            if re.fullmatch(r'(sub|loc|tbl|dat)_[0-9A-F]{6}', name) and m(a) is not None:
                f.write(f'{m(a):06X},{name}\n')
    with open(os.path.join(ROOT, 'tools', 'hints.txt')) as f, open(os.path.join(folder, 'hints.txt'), 'w') as g:
        for line in f:
            code, sep, note = line.partition(';')
            words = code.split()
            if words:
                new = m(int(words[1][1:], 16))
                if new is None:
                    lost.append(f'hints.txt {code.strip()}')
                    continue
                words[1] = f'${new:06X}'
            g.write((' '.join(words) + ' ' if words else '') + sep + m.text(note))


def port_coverage(m, folder):
    """The addresses that ran in MAME (retail program), moved: they only tell the tracer what is code."""
    os.makedirs(folder, exist_ok=True)
    moved = {m(a) for a in G.T.mame_addresses()} - {None}
    with open(os.path.join(folder, 'moved.txt'), 'w') as f:
        f.write(''.join(f'{a:06X}\n' for a in sorted(moved)))


def immediate(t, ins):
    """Does the generator write the immediate of this move as a label?"""
    v = int(re.search(r'#\$([0-9a-f]+)', ins.op_str).group(1), 16)
    return G.routine_ptr(t, v)


def compare(t, u, m):
    """Instructions of the retail trace t against those of the other trace u, through the map: (same, changed, missing, new)."""
    changed, missing, hit = [], [], set()
    same = 0
    for a, ins in t.insn.items():
        b = m(a)
        other = u.insn.get(b) if b is not None else None
        if other is None:
            missing.append(a)
            continue
        hit.add(b)

        def plain(i):                           # operands with the ROM addresses taken out
            return i.mnemonic, re.sub(r'\$([0-9a-f]+)', lambda x: 'ROM' if 0x400 <= int(x.group(1), 16) < 0x80000 and
                                      len(x.group(1)) >= 3 and '(' not in i.op_str[x.end():x.end() + 1] else x.group(0), i.op_str)
        if plain(ins) == plain(other):
            same += 1
        else:
            changed.append((a, b))
    return same, changed, missing, sorted(set(u.insn) - hit)


def check():
    """The P ROMs in the order of the dumps: words swapped (older revision), even and odd bytes apart (prototype)."""
    with open(os.path.join(ROOT, 'roms.sha1')) as f:
        want = {path: sha for sha, path in (line.split() for line in f if line.strip())}
    good = True
    for name in SETS:
        work = os.path.join(ROOT, 'build', 'port', name)
        os.makedirs(work, exist_ok=True)
        obj, image = os.path.join(work, 'p1.o'), os.path.join(work, 'p1.bin')
        folder = os.path.join(ROOT, 'builds', name, 'src')
        subprocess.run([*G.AS, '-I', folder, '-I', os.path.join(ROOT, 'src'), '-o', obj, os.path.join(folder, G.MAIN)], check=True)
        subprocess.run([*G.LD, '-o', image, obj], check=True)
        with open(image, 'rb') as f:
            b = f.read()
        roms = {'kotm2a/039_p1.p1': G.swap(b[:0x80000]), '039-p2.p2': G.swap(b[0x80000:])} if name == 'kotm2a' else \
            {'kotm2p/proto_039-p2.p2': b[0::2], 'kotm2p/proto_039-p1.p1': b[1::2]}
        for path, data in roms.items():
            sha = hashlib.sha1(data).hexdigest()
            ok = sha == want['roms/mvs/' + path]
            good &= ok
            print('OK   ' if ok else 'FAIL ', 'sha1', sha, name, os.path.basename(path))
    sys.exit(not good)


def main():
    if sys.argv[1:] == ['check']:
        check()
    name = sys.argv[1]
    build, suffix = SETS[name]
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'builds', name)
    work = os.path.join(ROOT, 'build', 'port', name)
    os.makedirs(work, exist_ok=True)
    os.makedirs(out, exist_ok=True)
    retail = G.swap(open(os.path.join(ROOT, 'build', 'prom.mame'), 'rb').read())
    other = C.load(os.path.join(ROOT, 'roms', 'mvs'))[build]
    if other[0x80000:] != retail[0x80000:]:
        sys.exit('P2 differs')
    image = os.path.join(work, 'prom.mame')
    open(image, 'wb').write(G.swap(other))
    parts = align(retail, other)
    m = Map(parts)
    with open(os.path.join(out, 'map.csv'), 'w') as f:
        f.write('start,end,other,shift\n')
        for a, b, c in parts:
            f.write(f'{a:06X},{b:06X},{c:06X},{c - a}\n')
    t = G.T.trace(retail, G.T.load_hints(os.path.join(ROOT, 'tools', 'hints.txt')))
    g = G.Gen(retail, t)
    held = references(t, g, retail)
    add_targets(m, t, held, other)
    lost, symbols = [], os.path.join(work, 'symbols')
    port_symbols(m, symbols, g.labels, lost)
    hints, coverage = os.path.join(symbols, 'hints.txt'), os.path.join(work, 'coverage')
    port_coverage(m, coverage)
    os.environ.update(KOTM2_SYMBOLS=symbols, KOTM2_SUFFIX=suffix, KOTM2_COVERAGE=coverage)
    u = G.T.trace(other, G.T.load_hints(hints))
    for module in (G.S, G.D, G):                # the same tools again, with the moved tables
        importlib.reload(module)
    h = G.Gen(other, u)
    old = {m(a) for a in g.ptr_longs}           # numbers that look like the address of a routine in this build only
    plain = [a for a in h.ptr_longs - old if m.back(a) is not None]
    plain += [m(a) for a, i in t.insn.items() if i.mnemonic in G.ADDRESS_MOVES and m(a) in u.insn and not
              re.search('#\\$[0-9a-f]+', i.op_str) is None and a not in t.hints['address'] and not immediate(t, i)]
    with open(hints, 'a') as f:
        f.write('; numbers here because the same place holds a number in the retail program\n')
        f.writelines(f'number ${a:06X}\n' for a in sorted(plain))
    same, changed, missing, new = compare(t, u, m)
    there = references(u, h, other)
    moved = [(a, v, there[m(a)]) for a, v in held.items() if m(a) in there and m(v) != there[m(a)]]
    print(f'{name}: {len(parts)} parts; instructions: {same} the same, {len(changed)} changed, {len(missing)} only in retail, {len(new)} only here; '
          f'{len(moved)} of {len(held)} addresses held lead to another place')
    for x in lost:
        print('  no counterpart:', x)
    with open(os.path.join(work, 'report.txt'), 'w') as f:
        for a, b in changed:
            f.write(f'{a:06X} {b:06X}  {t.insn[a].mnemonic} {t.insn[a].op_str}  ->  {u.insn[b].mnemonic} {u.insn[b].op_str}\n')
        for a, v, w in sorted(moved):
            f.write(f'{a:06X} {m(a):06X}  refers to {v:06X} -> {w:06X}, not the same place\n')
        f.write('only in retail: ' + ' '.join(f'{a:06X}' for a in sorted(missing)) + '\nonly here: ' + ' '.join(f'{a:06X}' for a in new) + '\n')
    src = os.path.join(out, 'src')
    shutil.rmtree(src, ignore_errors=True)
    r = subprocess.run([sys.executable, os.path.join(HERE, 'gen_source.py'), image, src, hints], capture_output=True, text=True)
    if r.returncode:
        sys.exit(r.stdout + r.stderr)
    print('  ' + r.stdout.split('\n')[0])
    for file in sorted(os.listdir(src)):        # the assembler takes the missing files in src/
        if file != G.MAIN and filecmp.cmp(os.path.join(src, file), os.path.join(ROOT, 'src', file), False):
            os.remove(os.path.join(src, file))
            print('  same as src/:', file)
    with open(os.path.join(out, 'changes.diff'), 'w') as f:
        f.write(f'Retail program (-) to {build} (+), without comments: made by tools/port.py from src/ and builds/{name}/src/\n')
        for file in sorted(x for x in os.listdir(src) if x.endswith('.s')):
            f.write(differences(os.path.join(ROOT, 'src', file), os.path.join(src, file), work, f'builds/{name}/src/{file}'))


def differences(old, new, work, label):
    """diff of two sources with the comments taken out."""
    names = []
    for path, side in ((old, 'retail'), (new, 'other')):
        names.append(os.path.join(work, side + '.s'))
        with open(path) as f, open(names[-1], 'w') as g:
            g.writelines(re.sub(r'\t?\|(?=(?:[^"]*"[^"]*")*[^"]*$).*', '', line.rstrip('\n')).rstrip() + '\n' for line in f if not line.startswith('|'))
    text = subprocess.run(['diff', '-U2', '--label', 'src/' + os.path.basename(old), '--label', label,
                           *names], capture_output=True, text=True).stdout
    return text


if __name__ == '__main__':
    main()
