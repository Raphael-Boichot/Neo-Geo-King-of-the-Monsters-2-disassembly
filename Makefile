# King of the Monsters 2 disassembly (MVS / AES, then Neo Geo CD)
# Put your own dumps in roms/ (git-ignored):
#   roms/mvs/039-*.*          the MAME `kotm2` set, unzipped
#   roms/mvs/kotm2a/, kotm2p/ the older revision and the prototype (MAME `kotm2a`, `kotm2p`)
#   roms/ngcd/track01.bin     the data track of the CD image (MODE1/2352)
PY ?= python3

all: check

# SHA-1 of every input file (roms.sha1)
roms-check:
	sha1sum -c roms.sha1

# extract the files of the CD data track to build/ngcd/files and check them against ngcd/files.csv
ngcd-files: roms/ngcd/track01.bin
	$(PY) tools/ngcd_extract.py $< build/ngcd/files build/ngcd/files.csv
	diff ngcd/files.csv build/ngcd/files.csv && echo "OK ngcd files"

# which cartridge sprite tile every .SPR tile is (build/ngcd/spr_map.csv)
spr-map: ngcd-files
	$(PY) tools/spr_match.py match build/ngcd/spr_map.csv roms/mvs/039-c1.c1 roms/mvs/039-c2.c2 \
		roms/mvs/039-c3.c3 roms/mvs/039-c4.c4 -- build/ngcd/files/*.SPR

# ---------------------------------------------------------------- P ROMs (68000)
AS := m68k-linux-gnu-as -m68000 --register-prefix-optional
LD := m68k-linux-gnu-ld -Ttext=0x000000 -e 0x000122 --oformat binary
P1_SHA1 := b70fc6f72e16a66b6e144cc01370548e3398b8b8
P2_SHA1 := 6c85ff6ab334b1ca744f726f42dac211537e7315

.PHONY: builds-source builds-check relocate all roms-check ngcd-files spr-map check source stats missed ram-access consistency scenery stage-scripts dead-code enemies unused-tiles unused-pictures unused-actions unreached-callers rom-map compare-builds m1-source m1-check music gfx-source gfx-check samples-source samples-check

# figures in the docs, symbols, links, no SNK file tracked, src/ fresh and identical rebuild
consistency: build/prom.mame
	$(PY) tools/check_repo_consistency.py --roundtrip

# source -> 1 MB image -> MAME order -> the two 512 KB P ROMs, compared with the SHA-1s of the dumps
check: build/039-p1.p1 build/039-p2.p2
	$(PY) tools/romtool.py check build/039-p1.p1 $(P1_SHA1)
	$(PY) tools/romtool.py check build/039-p2.p2 $(P2_SHA1)

build/p1.o: $(wildcard src/*.s src/*.inc)
	@mkdir -p build
	$(AS) -I src -al=build/p1.lst -o $@ src/p1.s

build/p1.bin: build/p1.o
	$(LD) -o $@ $<

# MAME order (16-bit words byte-swapped), then P1 = first half, P2 = second half
build/rebuilt.mame: build/p1.bin
	$(PY) tools/romtool.py swap $< $@

build/039-p1.p1: build/rebuilt.mame
	head -c 524288 $< > $@

build/039-p2.p2: build/rebuilt.mame
	tail -c +524289 $< > $@

# the two dumps joined: input of the tracer and the generator
build/prom.mame: roms/mvs/039-p1.p1 roms/mvs/039-p2.p2
	@mkdir -p build
	cat $^ > $@

# regenerate src/ from the dumps (OVERWRITES src/): trace, labels, assemble-compare loop
source: build/prom.mame
	$(PY) tools/gen_source.py $< src tools/hints.txt

# the two other programs, with the names of the retail one (OVERWRITES builds/): run it after `make source`
builds-source: build/prom.mame
	$(PY) tools/port.py kotm2a
	$(PY) tools/port.py kotm2p

# assemble builds/*/src and compare with the SHA-1s of the dumps
builds-check:
	$(PY) tools/port.py check

# test build with every module moved (build/reloc/roms/kotm2): see "Can the program be moved?" in HOW_TO_DISASSEMBLE.md
relocate: build/p1.bin
	$(PY) tools/relocate.py src build/reloc
	@mkdir -p build/reloc/roms/kotm2
	cp mame/roms/kotm2/039-* build/reloc/roms/kotm2/
	cp build/reloc/039-p1.p1 build/reloc/039-p2.p2 build/reloc/roms/kotm2/

unused-tiles: build/p1.bin
	$(PY) tools/unused_tiles.py $< docs/unreached $(LOGS)

unused-pictures: build/p1.bin
	$(PY) tools/unused_pictures.py $< docs/unreached

# code that can show the unreached tiles
unreached-callers:
	$(PY) tools/unreached_callers.py docs/unreached/callers.csv

unused-actions: build/p1.bin
	$(PY) tools/unused_actions.py $< docs/unreached/actions_seen.csv docs/unreached/unused_actions.csv

# ---------------------------------------------------------------- M1 ROM (Z80)
# regenerate m1/m1.asm from the dump and m1/names.csv (OVERWRITES it)
m1-source: roms/mvs/039-m1.m1
	$(PY) tools/gen_m1.py $< m1/names.csv m1/m1.asm

# rebuild the sound program with z80asm; the music data ($6A37 on) is taken from the dump
m1-check: roms/mvs/039-m1.m1 m1/m1.asm
	@mkdir -p build
	tail -c +27192 $< > build/m1_music.bin
	z80asm -o build/039-m1.m1 m1/m1.asm
	$(PY) tools/romtool.py check build/039-m1.m1 15eb5ea10fecdbdbcfd06225ae6d88bb239592e7

# list of the tunes (docs/music_table.md); stops on a byte that the format does not explain
music: roms/mvs/039-m1.m1
	$(PY) tools/music.py $< docs/music_table.md

# graphics (S1, C1-C4) as indexed PNG tile sheets in build/gfx, and back
gfx-source:
	$(PY) tools/gfx.py extract roms/mvs build/gfx

gfx-check:
	$(PY) tools/gfx.py build build/gfx build/gfx_rom
	for f in s1.s1 c1.c1 c2.c2 c3.c3 c4.c4; do grep " roms/mvs/039-$$f$$" roms.sha1; done | sed 's|roms/mvs|build/gfx_rom|' | sha1sum -c

# samples (V2, V4) cut along m1/samples.csv in build/samples, and back
samples-source:
	$(PY) tools/samples.py extract roms/mvs m1/samples.csv build/samples

samples-check:
	$(PY) tools/samples.py build m1/samples.csv build/samples build/samples_rom
	for f in v2.v2 v4.v4; do grep " roms/mvs/039-$$f$$" roms.sha1; done | sed 's|roms/mvs|build/samples_rom|' | sha1sum -c

# stage data of the older revision and the prototype against retail (docs/prototype.md)
compare-builds: build/p1.bin
	$(PY) tools/compare_builds.py $< roms/mvs

rom-map: build/p1.bin
	$(PY) tools/rom_map.py $< docs/rom_map.png

scenery: build/p1.bin
	$(PY) tools/scenery.py $< docs/scenery_table.md

# code that nothing reaches
dead-code: build/prom.mame
	$(PY) tools/dead_code.py $< docs/dead_code.md

stage-scripts: build/p1.bin
	$(PY) tools/stage_scripts.py $< docs/stage_scripts.md

enemies: build/p1.bin
	$(PY) tools/enemies.py $< docs/enemy_table.md

stats: build/prom.mame
	$(PY) tools/stats.py $< src coverage

missed: build/prom.mame
	$(PY) tools/missed.py $< coverage

ram-access:
	$(PY) tools/ram_access.py src build/ram_access.csv build/ram_map.csv
