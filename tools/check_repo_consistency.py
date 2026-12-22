#!/usr/bin/env python3
"""Repository consistency check: the figures and names that the docs repeat must agree with the files
they come from, and the generated source must be fresh.

usage: tools/check_repo_consistency.py [--rom build/prom.mame] [--roundtrip] [-q]
  Run it from anywhere; it works on the repository that holds it. Exit status 1 when a check fails.
  The ROM defaults to build/prom.mame (made by `make build/prom.mame`); without it, the checks that need it are skipped and said so.
  Adapted from the Neo-Geo-Sengoku-2-disassembly repository.

Checks (one report line each)
  symbols   symbols/*.csv and symbols/bios/*.csv: columns addr,name,tag,note; hex addresses; tags W / C / I / ?;
            no address or name twice in a file; no name used both for ROM and for RAM
  facts     every figure tagged <!--f:KEY--> in the Markdown files equals what facts() computes
            (the tag goes right after the figure: `39,421<!--f:instructions--> instructions`)
  untagged  figures that the facts know, quoted without a tag next to a word that names them
            (warning only: tag them or reword)
  docnames  every `Name_Like_This` / `UPPER_NAME` in backticks that looks like a symbol is a symbol
            (ROM name, RAM name, BIOS name) or is listed in NOT_SYMBOLS
  links     every relative Markdown link and image points to a file that exists
  private   no tracked file is a ROM, a CD file, a card image or audio (extension, a binary over 1 MB,
            or SHA-1 of a dump listed in roms.sha1): SNK's data never goes in the repository
  pictures  owner rules for the screenshots (docs/screens/, docs/guide/, docs/characters/sheets/): MAME frames at full 320x224,
            merged with 4-pixel gaps (tools/merge_shots.py), at most 3 side by side, and no frame
            black or blank (under 1 % of pixels brighter than 40, or fewer than 20 distinct 8x8 tiles).
            Choosing between captures: take the one with the most tiles and colours (tools/best_frames.py).
  makefile  the P ROM SHA-1 that the Makefile checks is the one the docs quote
  source    (--roundtrip) tools/gen_source.py regenerates src/ identically into a temporary folder,
            and `make check` rebuilds 039-p1.p1 and 039-p2.p2 byte for byte
  builds    (--roundtrip) the same for the older revision and the prototype (tools/port.py, builds/)

Add a tag when a doc starts quoting a new figure, and a fact here when the figure is new: the point is
that a changed count fails here instead of staying stale in three files.
"""
import argparse
import csv
import filecmp
import glob
import hashlib
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
ap = argparse.ArgumentParser()
ap.add_argument('--rom', default=os.path.join(ROOT, 'build', 'prom.mame'))
ap.add_argument('--roundtrip', action='store_true')
ap.add_argument('-q', action='store_true')
A = ap.parse_args()
os.chdir(ROOT)
FAIL, WARN = [], []


def ok(name, msg=''):
    if not A.q:
        print('ok    %-9s %s' % (name, msg))


def bad(name, msg):
    FAIL.append(f'{name}: {msg}')
    print('FAIL  %-9s %s' % (name, msg))


def warn(name, msg):
    WARN.append(f'{name}: {msg}')
    print('warn  %-9s %s' % (name, msg))


def fmt(n):
    return '{:,}'.format(n) if isinstance(n, int) else str(n)


def tracked():
    out = subprocess.run(['git', 'ls-files', '-z'], capture_output=True, text=True).stdout
    return [p for p in out.split('\0') if p]


DOCS = sorted(p for p in tracked() if p.endswith('.md'))
HAVE_ROM = os.path.exists(A.rom)

# ------------------------------------------------------------------ symbols
SYMS = {}          # file -> {name: addr}
LAYOUTS = {        # files with other columns: first address column, columns
    'symbols/modules.csv': ('start', ['start', 'file', 'description']),
    'symbols/pointers.csv': ('start', ['start', 'count', 'step', 'reader', 'tag']),
    'symbols/data_layout.csv': ('start', ['start', 'end', 'row', 'index', 'tag', 'fields'])}
for path in sorted(glob.glob('symbols/*.csv') + glob.glob('symbols/bios/*.csv')):
    rows = list(csv.DictReader(open(path, newline='')))
    names, addrs, errs = {}, set(), []
    if path == 'symbols/behaviours.csv':        # number of the behaviour instead of an address
        numbers = [r.get('number') or '' for r in rows]
        for i, r in enumerate(rows, 2):
            if None in r or list(r) != ['number', 'kind', 'description', 'tag'] or not re.fullmatch(r'[0-9A-F]{2}', r['number'] or ''):
                errs.append(f'line {i}: columns or number')
            elif r['tag'] not in ('C', 'I', '?') or not r['description']:
                errs.append(f'line {i}: tag or description')
        if numbers != sorted(set(numbers)):
            errs.append('numbers not in order or twice')
        if errs:
            bad('symbols', f'{path}: ' + '; '.join(errs[:5]) + (f' (+{len(errs) - 5})' if len(errs) > 5 else ''))
        else:
            ok('symbols', f'{path}: {len(rows)} rows')
        continue
    if path == 'symbols/sprite_types.csv':      # object types with their sheets of frames
        cols = ['type', 'name', 'kind', 'picture', 'background', 'y', 'sheet', 'tag']
        for i, r in enumerate(rows, 2):
            if None in r or list(r) != cols or not re.fullmatch(r'[0-9A-F]{2}', r['type'] or '') or r['tag'] not in ('C', 'I', '?'):
                errs.append(f'line {i}: columns, type or tag'); continue
            png = f"{r['type']}_{r['name'].replace(' ', '_')}.png"
            for f in (f'docs/characters/{png}', f'docs/characters/sheets/{png}'):
                if r['sheet'] == 'yes' and not os.path.isfile(f):
                    errs.append(f'{f} is missing')
        if [r['type'] for r in rows] != sorted({r['type'] for r in rows}):
            errs.append('types not in order or twice')
        if errs:
            bad('symbols', f'{path}: ' + '; '.join(errs[:5]))
        else:
            ok('symbols', f'{path}: {len(rows)} rows, every sheet present')
        continue
    if path == 'symbols/constants.csv':
        if any(list(r) != ['name', 'value', 'note'] or not re.fullmatch(r'[0-9A-F]{6}', r['value'] or '') for r in rows):
            bad('symbols', f'{path}: columns or value')
        continue
    if path in LAYOUTS:
        key, cols = LAYOUTS[path]
        last = -1
        for i, r in enumerate(rows, 2):
            if None in r or list(r) != cols or not re.fullmatch(r'[0-9A-F]{6}', r[key] or ''):
                errs.append(f'line {i}: columns or address'); continue
            if int(r[key], 16) <= last:
                errs.append(f'line {i}: not in address order or overlaps the line before')
            last = int(r[key], 16)
            if 'count' in r:
                if not (r['count'].isdigit() and r['step'].isdigit() and int(r['count']) > 0 and int(r['step']) >= 4):
                    errs.append(f'line {i}: count or step'); continue
                last += int(r['step']) * (int(r['count']) - 1) + 3
                if r['tag'] not in ('C', 'I'):
                    errs.append(f'line {i}: tag')
            elif 'end' in r:
                if not re.fullmatch(r'[0-9A-F]{6}', r['end']) or int(r['end'], 16) <= last or not r['row'] or not r['fields']:
                    errs.append(f'line {i}: end, row or fields'); continue
                last = int(r['end'], 16) - 1
                if r['tag'] not in ('C', 'W', 'I', '?'):
                    errs.append(f'line {i}: tag')
            elif not os.path.exists('src/' + r['file']):
                errs.append(f'line {i}: no src/{r["file"]}')
        if errs:
            bad('symbols', f'{path}: ' + '; '.join(errs[:5]) + (f' (+{len(errs) - 5})' if len(errs) > 5 else ''))
        else:
            ok('symbols', f'{path}: {len(rows)} rows')
        continue
    for i, r in enumerate(rows, 2):
        if None in r or not {'addr', 'name', 'tag'} <= set(r):
            errs.append(f'line {i}: columns'); continue
        if not re.fullmatch(r'[0-9A-Fa-f]+', r['addr'] or ''):
            errs.append(f'line {i}: address {r["addr"]!r}')
        elif r['addr'].upper() in addrs:
            errs.append(f'line {i}: address {r["addr"]} twice')
        if r['name'] in names:
            errs.append(f'line {i}: name {r["name"]} twice')
        if r['tag'] not in ('W', 'C', 'I', '?'):
            errs.append(f'line {i}: tag {r["tag"]!r}')
        addrs.add((r['addr'] or '').upper())
        names[r['name']] = r['addr']
    SYMS[path] = names
    if errs:
        bad('symbols', f'{path}: ' + '; '.join(errs[:5]) + (f' (+{len(errs) - 5})' if len(errs) > 5 else ''))
rom_n = set(SYMS.get('symbols/rom_names.csv', {}))
ram_n = set(SYMS.get('symbols/ram.csv', {})) | set(SYMS.get('symbols/bios/ram.csv', {}))
clash = rom_n & ram_n
if clash:
    bad('symbols', 'names used for ROM and RAM: ' + ', '.join(sorted(clash)))
if not any(f.startswith('symbols:') for f in FAIL):
    ok('symbols', ', '.join(f'{os.path.relpath(p, "symbols")} {len(n)}' for p, n in SYMS.items()))
ALL_NAMES = set().union(*SYMS.values()) if SYMS else set()


# ------------------------------------------------------------------ facts
def facts():
    F = {}
    F['rom_names'] = len(SYMS.get('symbols/rom_names.csv', {}))
    F['ram_names'] = len(SYMS.get('symbols/ram.csv', {}))
    covs = sorted(glob.glob('coverage/*.txt'))
    seen = set()
    for c in covs:
        seen |= {ln.strip() for ln in open(c) if ln.strip()}
    F['coverage_runs'] = len(covs)
    F['covered'] = len(seen)
    m = re.search(r'^P1_SHA1\s*:=\s*([0-9a-f]{40})', open('Makefile').read(), re.M)
    # names by tag per ROM area, quoted in the README table "Names by tag"; ran = routines seen running in the MAME logs
    areas = {'eng': [(0, 0xB2A4)], 'scr': [(0xB2A4, 0x111B6), (0x3C45C, 0x3D2DA)], 'ply': [(0x111B6, 0x1BBFA)],
             'sce': [(0x1BBFA, 0x283F2)], 'ene': [(0x283F2, 0x3C45C)], 'dat': [(0x3D2DA, 0x100000)], 'all': [(0, 0x100000)]}
    rows = [(int(r['addr'], 16), r['tag']) for r in csv.DictReader(open('symbols/rom_names.csv', newline=''))]
    for k, parts in areas.items():
        here = [(a, t) for a, t in rows if any(lo <= a < hi for lo, hi in parts)]
        F[f'tag_{k}_c'] = sum(t == 'C' for _, t in here)
        F[f'tag_{k}_i'] = sum(t in 'WI' for _, t in here)
        F[f'tag_{k}_q'] = sum(t == '?' for _, t in here)
        F[f'tag_{k}_n'] = len(here)
        F[f'tag_{k}_r'] = sum(f'{a:06X}' in seen for a, _ in here)
    # the work RAM and the sound program have their own rows
    for k, path in (('ram', 'symbols/ram.csv'), ('snd', 'm1/names.csv')):
        tags = [r['tag'] for r in csv.DictReader(open(path, newline=''))]
        F[f'tag_{k}_c'] = tags.count('C')
        F[f'tag_{k}_i'] = sum(t in 'WI' for t in tags)
        F[f'tag_{k}_q'] = tags.count('?')
        F[f'tag_{k}_n'] = len(tags)
    lists = [open(f'docs/unreached/{n}.csv').read().split('\n')[1:-1] for n in ('unreached_labels', 'forced_only')]
    F['tiles_never'], F['tiles_forced'] = map(len, lists)
    if {r[:5] for r in lists[0]} & {r[:5] for r in lists[1]}:
        bad('facts', 'docs/unreached: a tile is in both lists')
    F['p1_sha1'] = m.group(1)[:8] if m else None
    if HAVE_ROM:
        out = subprocess.run([sys.executable, 'tools/stats.py', A.rom], capture_output=True, text=True).stdout
        pats = {'instructions': r'instructions (\d+), tables',
                'speculative': r'speculative entries (\d+)',
                'labels': r'L3 labels (\d+)',
                'labels_named': r'L3 labels \d+: named (\d+)',
                'labels_auto': r'automatic (\d+)',
                'raw_words': r'raw words: (\d+)',
                'computed_jumps': r'computed jmp/jsr (\d+)',
                'bytes_code': r'code (\d+), data',
                'bytes_data': r'data (\d+), free',
                'bytes_free': r'free (\d+)\n'}
        for k, p in pats.items():
            m = re.search(p, out)
            F[k] = int(m.group(1)) if m else None
        m = re.search(r'unresolved: *(.*)', out)
        F['unresolved'] = len(m.group(1).split()) if m else None
        m = re.search(r'\(([\d.]+) %\)', out)
        F['coverage_pct'] = m.group(1) if m else None
    return F


FACTS = facts()
TAG = re.compile(r'([0-9][0-9,.]*|[0-9a-f]{8})(?:\s*%)?\s*<!--f:([a-z_0-9]+)-->')
n_tags = 0
for doc in DOCS:
    text = open(doc, encoding='utf-8').read()
    for m in TAG.finditer(text):
        n_tags += 1
        val, key = m.group(1), m.group(2)
        line = text.count('\n', 0, m.start()) + 1
        if key not in FACTS:
            bad('facts', f'{doc}:{line}: unknown fact {key}'); continue
        want = FACTS[key]
        if want is None:
            continue                     # needs the ROM
        if val.replace(',', '') != str(want) and val != fmt(want):
            bad('facts', f'{doc}:{line}: {key} says {val}, the files say {fmt(want)}')
if not any(f.startswith('facts:') for f in FAIL):
    ok('facts', f'{n_tags} tagged figures' + ('' if HAVE_ROM else ' (ROM figures skipped: no ROM)'))

# figures the facts know, quoted untagged next to their word
WORDS = {'instructions': 'instructions', 'labels': 'labels', 'covered': 'addresses|of .* traced',
         'coverage_runs': 'runs'}
for doc in DOCS:
    text = TAG.sub('', open(doc, encoding='utf-8').read())
    for key, w in WORDS.items():
        v = FACTS.get(key)
        if not isinstance(v, int):
            continue
        for m in re.finditer(r'\b([0-9]{1,3}(?:,[0-9]{3})+|[0-9]+) (' + w + r')\b', text):
            n = int(m.group(1).replace(',', ''))
            if n != v and v / 2 < n < v * 2:      # same order of magnitude: a stale copy, probably
                line = text.count('\n', 0, m.start()) + 1
                warn('untagged', f'{doc}:{line}: "{m.group(0)}" (the files say {fmt(v)} {key})')

# ------------------------------------------------------------------ docnames
ALL_NAMES = set(ALL_NAMES) | {r['name'] for r in csv.DictReader(open('m1/names.csv'))}     # routines of the sound program
# names that are not symbols: tool parameters (any word that tools/ itself uses) and file names of other repositories
TOOL_WORDS = set()
for t in glob.glob('tools/*.lua') + glob.glob('tools/*.sh') + glob.glob('tools/*.py') + ['Makefile']:
    TOOL_WORDS |= set(re.findall(r'[A-Za-z][A-Za-z0-9_]+', open(t, encoding='utf-8', errors='replace').read()))
NOT_SYMBOLS = {'Crom_to_png',          # MATLAB tool of the Neo-Geo-Sengoku-2-Red-Blood repository
               'OBJ_X'}                # planned name in the roadmap
cand = re.compile(r'`([A-Z][A-Za-z0-9]*_[A-Za-z0-9_]+)`')
missing = {}
for doc in DOCS:
    for m in cand.finditer(open(doc, encoding='utf-8').read()):
        n = m.group(1)
        if re.match(r'(sub|loc|dat|tbl|jt|ram)_[0-9A-F]{6}$', n) or n in ALL_NAMES or n in NOT_SYMBOLS or n in TOOL_WORDS:
            continue
        if n.startswith(('REG_', 'BIOS_', 'SYSTEM_')):
            continue                          # hardware and BIOS names from neogeo.inc
        missing.setdefault(n, doc)
if missing:
    bad('docnames', ', '.join(f'{n} ({d})' for n, d in sorted(missing.items())))
else:
    ok('docnames', 'every symbol quoted in the docs exists')

# ------------------------------------------------------------------ links
dead = []
for doc in DOCS:
    text = open(doc, encoding='utf-8').read()
    for m in re.finditer(r'!?\[[^\]]*\]\(([^)\s]+)\)', text):
        t = m.group(1).split('#')[0]
        if not t or re.match(r'[a-z]+:', t):
            continue
        if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(doc), t))):
            dead.append(f'{doc} -> {t}')
if dead:
    bad('links', '; '.join(dead))
else:
    ok('links', f'{len(DOCS)} Markdown files')

# ------------------------------------------------------------------ private
dump_sha1 = set()
if os.path.exists('roms.sha1'):
    dump_sha1 = {ln.split()[0] for ln in open('roms.sha1') if ln.strip()}
BAD_EXT = ('.p1', '.s1', '.m1', '.p2', '.v1', '.v2', '.v3', '.v4', '.v5', '.v6', '.c1', '.c2', '.c3', '.c4', '.c5', '.c6', '.c7', '.c8', '.bin', '.cue', '.iso', '.prg', '.spr',
           '.fix', '.z80', '.pcm', '.pat', '.wav', '.ogg', '.mp3', '.zip', '.rom', '.sta', '.nv')
leaks = []
for p in tracked():
    if not os.path.isfile(p):
        continue
    low = p.lower()
    size = os.path.getsize(p)
    text_kind = low.endswith(('.s', '.inc', '.md', '.csv', '.txt', '.py', '.lua', '.sh', '.png'))
    if low.endswith(BAD_EXT) or (size > 1 << 20 and not text_kind):
        leaks.append(f'{p} ({size} bytes)')
    elif dump_sha1 and size >= 4096 and hashlib.sha1(open(p, 'rb').read()).hexdigest() in dump_sha1:
        leaks.append(f'{p} (a dump)')
if leaks:
    bad('private', 'tracked files that look like SNK data: ' + ', '.join(leaks))
else:
    ok('private', 'no ROM, CD, card or audio file is tracked')

# ------------------------------------------------------------------ pictures
def pictures():
    try:
        import numpy as np
        from PIL import Image
    except ImportError:
        warn('pictures', 'skipped: numpy and Pillow are needed')
        return
    errs, n = [], 0
    for p in tracked():
        if not (p.startswith(('docs/screens/', 'docs/guide/', 'docs/characters/sheets/')) and p.endswith('.png') and os.path.isfile(p)):
            continue
        n += 1
        a = np.asarray(Image.open(p).convert('RGB'))
        h, w = a.shape[:2]
        if (w + 4) % 324 or (h + 4) % 228:
            errs.append(f'{p} is {w}x{h}: not whole 320x224 frames (scaled or cropped)')
            continue
        cols, rows = (w + 4) // 324, (h + 4) // 228
        if cols > 3:
            errs.append(f'{p}: {cols} frames side by side (3 at most)')
        for r in range(rows):
            for c in range(cols):
                f = a[r * 228:r * 228 + 224, c * 324:c * 324 + 320]
                if r == rows - 1 and c > 0 and (f == f[0, 0]).all() \
                        and (a[r * 228:, c * 324:] == f[0, 0]).all():
                    continue   # empty filler after the last frame of the last row
                if p.startswith('docs/characters/sheets/'):      # one object on a plain backdrop, above the numbers of the viewer
                    if (f[:184] == f[0, 0]).all():
                        errs.append(f'{p}: frame row {r + 1} column {c + 1} shows nothing')
                    continue
                lit = (f.max(2) > 40).mean()
                t = f.reshape(28, 8, 40, 8, 3).transpose(0, 2, 1, 3, 4).reshape(-1, 192)
                tiles = len({b.tobytes() for b in t})
                if lit < 0.01 or tiles < 20:
                    errs.append(f'{p}: frame row {r + 1} column {c + 1} is black or blank ({lit:.0%} lit, {tiles} tiles)')
    if errs:
        bad('pictures', '; '.join(errs))
    else:
        ok('pictures', f'{n} pictures: full-size frames, 3 per row at most, none black')


pictures()

# ------------------------------------------------------------------ makefile
quoted = set()
for doc in DOCS:
    quoted |= set(re.findall(r'SHA-1 `([0-9a-f]{8})', open(doc, encoding='utf-8').read()))
if FACTS['p1_sha1'] and quoted and quoted != {FACTS['p1_sha1']}:
    bad('makefile', f'docs quote SHA-1 {sorted(quoted)}, the Makefile checks {FACTS["p1_sha1"]}')
else:
    ok('makefile', f'P ROM SHA-1 {FACTS["p1_sha1"]}...')

# ------------------------------------------------------------------ source
if A.roundtrip:
    if not HAVE_ROM:
        bad('source', f'--roundtrip needs the ROM ({A.rom})')
    else:
        with tempfile.TemporaryDirectory() as tmp:
            r = subprocess.run([sys.executable, 'tools/gen_source.py', A.rom, tmp, 'tools/hints.txt'],
                               capture_output=True, text=True)
            diff = [os.path.basename(p) for p in glob.glob('src/*')
                    if not os.path.exists(os.path.join(tmp, os.path.basename(p)))
                    or not filecmp.cmp(p, os.path.join(tmp, os.path.basename(p)), shallow=False)]
            if r.returncode:
                bad('source', 'gen_source.py failed: ' + r.stderr[-300:])
            elif diff:
                bad('source', 'src/ is not what gen_source.py writes: ' + ', '.join(sorted(diff)))
            else:
                ok('source', 'src/ is fresh')
        r = subprocess.run(['make', '-s', 'check'], capture_output=True, text=True)
        if r.returncode or 'OK' not in r.stdout:
            bad('source', 'make check: ' + (r.stdout + r.stderr)[-300:])
        else:
            ok('source', r.stdout.strip().splitlines()[-1])
        # builds/: made from src/ and symbols/ by tools/port.py
        if os.path.exists('roms/mvs/kotm2a') and os.path.exists('roms/mvs/kotm2p'):
            with tempfile.TemporaryDirectory() as tmp:
                sets = ('kotm2a', 'kotm2p')
                runs = [subprocess.Popen([sys.executable, 'tools/port.py', n, os.path.join(tmp, n)], stdout=subprocess.DEVNULL,
                                         stderr=subprocess.PIPE, text=True) for n in sets]
                for n, r in zip(sets, runs):
                    err = r.communicate()[1]
                    old = {os.path.relpath(x, f'builds/{n}') for x in glob.glob(f'builds/{n}/**/*.*', recursive=True) if os.path.isfile(x)}
                    new = {os.path.relpath(x, f'{tmp}/{n}') for x in glob.glob(f'{tmp}/{n}/**/*.*', recursive=True) if os.path.isfile(x)}
                    diff = (old ^ new) | {x for x in old & new if not filecmp.cmp(f'builds/{n}/{x}', f'{tmp}/{n}/{x}', shallow=False)}
                    if r.returncode or diff:
                        bad('builds', f'builds/{n} is not what port.py writes (make builds-source): ' + (err[-300:] or ', '.join(sorted(diff))))
                    else:
                        ok('builds', f'builds/{n} is fresh')
        r = subprocess.run(['make', '-s', 'builds-check'], capture_output=True, text=True)
        if r.returncode or r.stdout.count('OK') != 4:
            bad('builds', 'make builds-check: ' + (r.stdout + r.stderr)[-300:])
        else:
            ok('builds', 'both rebuild the dumps')

print(f'\n{len(FAIL)} failed, {len(WARN)} warnings' + ('' if HAVE_ROM else ' (no ROM: ROM checks skipped)'))
sys.exit(1 if FAIL else 0)
