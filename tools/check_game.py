"""Checks of tools/check_repo_consistency.py that only King of the Monsters 2 needs (see the top of that file)."""
import os
import re

# rows of the table "Names by tag" of the README
AREAS = {'eng': [(0, 0xB2A4)], 'scr': [(0xB2A4, 0x111B6), (0x3C45C, 0x3D2DA)], 'ply': [(0x111B6, 0x1BBFA)],
         'sce': [(0x1BBFA, 0x283F2)], 'ene': [(0x283F2, 0x3C45C)], 'dat': [(0x3D2DA, 0x100000)]}
NOT_SYMBOLS = set()


def behaviours(rows):
    """number of the behaviour instead of an address"""
    errs = []
    for i, r in enumerate(rows, 2):
        if None in r or list(r) != ['number', 'kind', 'description', 'tag'] or not re.fullmatch(r'[0-9A-F]{2}', r['number'] or ''):
            errs.append(f'line {i}: columns or number')
        elif r['tag'] not in ('C', 'I', '?') or not r['description']:
            errs.append(f'line {i}: tag or description')
    numbers = [r.get('number') or '' for r in rows]
    return errs + (['numbers not in order or twice'] if numbers != sorted(set(numbers)) else [])


def sprite_types(rows):
    """object types with their sheets of frames"""
    errs = []
    for i, r in enumerate(rows, 2):
        if None in r or list(r) != ['type', 'name', 'kind', 'picture', 'background', 'y', 'sheet', 'tag'] \
                or not re.fullmatch(r'[0-9A-F]{2}', r['type'] or '') or r['tag'] not in ('C', 'I', '?'):
            errs.append(f'line {i}: columns, type or tag')
            continue
        png = f"{r['type']}_{r['name'].replace(' ', '_')}.png"
        errs += [f'{f} is missing' for f in (f'docs/characters/{png}', f'docs/characters/sheets/{png}') if r['sheet'] == 'yes' and not os.path.isfile(f)]
    types = [r['type'] for r in rows]
    return errs + (['types not in order or twice'] if types != sorted(set(types)) else [])


def table_check(path, rows):
    check = {'symbols/behaviours.csv': behaviours, 'symbols/sprite_types.csv': sprite_types}.get(path)
    return check(rows) if check else None
