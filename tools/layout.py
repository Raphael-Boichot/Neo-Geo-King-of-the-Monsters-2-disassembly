"""Rows of the data tables: symbols/data_layout.csv says how the bytes of a table are read, gen_source.py writes them that way.

Columns: start, end (excluded), row, index, tag, fields (what a row holds, written above the table).
row    cells of one source line: b, w, l = hexadecimal byte, word, long; B, W = signed decimal; a number repeats (`2b 3w`); or
       lists TABLE N  pairs (index, data) at TABLE: index = words, data = records of three words, commands on their own line
       patches        background parts and hole parts (table BgPatches)
       tiles          tile lists of FrameSizeData, one column of a frame per line
       script         texts of TextUpdate_03: characters, commands $FF n (SCRIPT below)
       strings        texts of TextDraw_01 / _02: position, palette, length - 1, characters; $FF = filler for an even address
index  records per line, `@` first number: writes `#n` (hexadecimal) at the end of the line
"""
import csv
import os

import symbols as S

PATH = os.path.join(S.ROOT, 'data_layout.csv')
SIZES = {'t': 1, 'b': 1, 'B': 1, 'w': 2, 'W': 2, 'l': 4}        # t: a character
SCRIPT = (('end', 0), ('next line', 0), ('speed', 1), ('palette', 1), ('position', 2), ('sound', 2), ('clear the row', 0),
          ('draw the row', 0), ('change the letter size', 0), ('column', 1))  # name and argument bytes of each command, table_text_commands
ARGUMENT = (0xFFFC, 0xFFFB)                                     # commands of the enemy lists followed by a word
SIZE_INDEX, SIZE_BYTES, SIZE_DATA = (S.CONSTANTS[n] for n in ('SIZE_INDEX', 'SIZE_BYTES', 'SIZE_DATA'))
SIZE_COUNT = 106


def cells(text):
    out = ''
    for part in text.split():
        out += part[-1] * int(part[:-1] or 1)
    return out


class Layout:
    """rows: address of the first byte -> (cells, comment); order: the addresses; heads: start -> (tag, fields)"""

    def __init__(self, rom):
        self.rom, self.rows, self.heads, self.ends = rom, {}, {}, []
        last = 0
        for r in csv.DictReader(open(PATH, newline='')):
            start, end = int(r['start'], 16), int(r['end'], 16)
            if start < last or end <= start or r['tag'] not in ('C', 'W', 'I', '?'):
                raise SystemExit(f'data_layout.csv: bad row at {r["start"]}')
            last = end
            self.heads[start] = (r['tag'], r['fields'])
            kind = r['row'].split()[0]
            rows = self.lists(start, end, r['row']) if kind == 'lists' else self.patches(start, end) if kind == 'patches' else \
                self.tiles(start, end) if kind == 'tiles' else self.script(start, end) if kind == 'script' else \
                self.strings(start, end) if kind == 'strings' else self.fixed(start, end, cells(r['row']), r['index'])
            a = start
            for text, note in rows:
                self.rows[a] = (text, note)
                a += sum(SIZES[c] for c in text)
            if a != end:
                raise SystemExit(f'data_layout.csv: the rows of {r["start"]} end at {a:06X}, not {end:06X}')
        self.order = sorted(self.rows)

    def word(self, a):
        return int.from_bytes(self.rom[a:a + 2], 'big')

    def long(self, a):
        return int.from_bytes(self.rom[a:a + 4], 'big')

    def fixed(self, a, end, row, index):
        step, _, first = index.partition('@')
        n = int(first or '0', 16)
        while a < end:
            text = ''
            for c in row:                                       # the last row can be shorter
                if a < end:
                    text += c
                    a += SIZES[c]
            yield text, f'#{n:02X}' if step else ''
            n += int(step or 0)

    def text(self, a, end):
        while a < end:
            n = min(end - a, 64)
            yield ''.join('t' if 0x20 <= c < 0x7F and c not in b'"\\' else 'b' for c in self.rom[a:a + n]), ''
            a += n

    def script(self, a, end):
        while a < end:
            if self.rom[a] == 0xFF:
                command = self.rom[a + 1] & 15
                name, size = SCRIPT[command] if command < len(SCRIPT) else SCRIPT[0]
                yield 'bb' + 'b' * size, name
                a += 2 + size
                continue
            stop = self.rom.find(b'\xFF', a, end)
            stop = end if stop < 0 else stop
            yield from self.text(a, stop)
            a = stop

    def strings(self, a, end):
        while a < end:
            if a & 1 or self.rom[a] == 0xFF:
                yield 'b', ''
                a += 1
                continue
            size = self.rom[a + 3] + 1
            yield 'wbb', ''
            yield from self.text(a + 4, a + 4 + size)
            a += 4 + size

    def lists(self, a, end, row):
        _, table, count = row.split()
        table, count = int(table, 16), int(count)
        kinds = {}
        for i in range(count):
            kinds[self.long(table + 8 * i)] = 'index'
            kinds.setdefault(self.long(table + 8 * i + 4), 'data')
        yield 'l' * (2 * count), ''
        a = table + 8 * count
        while a < end:
            stop = min([s for s in kinds if s > a] + [end])
            if kinds.get(a) == 'index':
                yield from self.fixed(a, stop, 'w' * 8, '8')
                a = stop
                continue
            while a < stop:
                w = self.word(a)
                n = 1 if w >= 0xFFF6 else 3
                n = min(n + (w in ARGUMENT), (stop - a) // 2)
                yield 'w' * n, ''
                a += 2 * n

    def patches(self, a, end):
        while a < end:
            rows, columns = self.word(a) + 1, self.word(a + 2) + 1
            yield 'ww', f'{columns} x {rows} tiles'
            for _ in range(rows):
                yield 'l' * columns, ''
            a += 4 + 4 * rows * columns
            rows = self.word(a) + 1
            yield 'ww', 'holes'
            for _ in range(rows):
                yield 'l', ''
            a += 4 + 4 * rows

    def tiles(self, start, end):
        shapes = {}
        for v in range(256):
            n = self.rom[SIZE_INDEX + v]
            if n < SIZE_COUNT and ((v >> 4) + 1) * ((v & 15) + 1) * 4 == self.word(SIZE_BYTES + 2 * n):
                shapes[n] = (v >> 4) + 1, (v & 15) + 1
        for n in range(SIZE_COUNT):
            a = self.long(SIZE_DATA + 4 * n)
            stop = self.long(SIZE_DATA + 4 * n + 4) if n < SIZE_COUNT - 1 else end
            size = self.word(SIZE_BYTES + 2 * n)
            columns, rows = shapes.get(n, (1, size // 4))
            for frame in range((stop - a) // size):
                for c in range(columns):
                    yield 'l' * rows, f'size {n}, {columns} x {rows}, frame {frame}' if c == 0 else ''
            if (stop - a) % size:
                yield 'l' * ((stop - a) % size // 4), 'rest'
