#!/usr/bin/env python3
"""Relocation test: build the program with every module moved, to prove that no address is left as a number.

usage: relocate.py <src_dir> <out_dir> [pad bytes, default 16]

Copies the source to <out_dir>/src, adds <pad> bytes in front of each module after header.s, and lets the free blocks at the
end of the code ($03DC22), of the P1 data ($05CDA6) and of P2 absorb the growth.
Writes p1.bin (linear), 039-p1.p1 and 039-p2.p2 (MAME order). The result differs from the original program and
is only for tests: run it in MAME from its own ROM folder (it does not match MAME's checksums).
"""
import os
import re
import shutil
import subprocess
import sys


def main():
    src, out = sys.argv[1], sys.argv[2]
    pad = int(sys.argv[3], 0) if len(sys.argv) > 3 else 16
    dst = os.path.join(out, 'src')
    shutil.rmtree(dst, ignore_errors=True)
    shutil.copytree(src, dst)
    files = re.findall(r'\.include\s+"([a-z0-9_]+\.s)"', open(os.path.join(src, 'p1.s')).read())
    for f in files:
        p = os.path.join(dst, f)
        t = open(p).read()
        if f != 'header.s':
            t = '\t.rept\t%d\n\tdc.w\t0x4E71\n\t.endr\n' % (pad // 2) + t
        open(p, 'w').write(t)
    obj, elf = os.path.join(out, 'p1.o'), os.path.join(out, 'p1.bin')
    subprocess.run(['m68k-linux-gnu-as', '-m68000', '--register-prefix-optional', '-I', dst, '-o', obj,
                    os.path.join(dst, 'p1.s')], check=True)
    subprocess.run(['m68k-linux-gnu-ld', '--oformat', 'binary', '-Ttext', '0', '-o', elf, obj], check=True)
    b = open(elf, 'rb').read()
    if len(b) > 0x100000 and set(b[0x100000:]) <= {0xFF, 0x00}:
        b = b[:0x100000]                     # only the final fill was pushed out
    if len(b) != 0x100000:
        sys.exit(f'size {len(b):X}: used bytes pushed past the end of P2')
    open(elf, 'wb').write(b)
    s = bytes(b[i ^ 1] for i in range(len(b)))
    open(os.path.join(out, '039-p1.p1'), 'wb').write(s[:0x80000])
    open(os.path.join(out, '039-p2.p2'), 'wb').write(s[0x80000:])
    print(f'{len(files) - 1} modules moved by {pad} bytes or more')


if __name__ == '__main__':
    main()
