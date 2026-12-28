# Targets that only King of the Monsters 2 has; the Makefile of the shared kit reads this file.
.PHONY: spr-map ngcd-check scenery stage-scripts dead-code enemies unused-tiles unused-pictures unused-actions unreached-callers rom-map compare-builds relocate-mame

build/p1.bin: $(wildcard src/*.s src/*.inc)
	$(PY) $(T)/build.py program

# the CD files against ngcd/files.csv, then which cartridge sprite tile every .SPR tile is (build/ngcd/spr_map.csv)
ngcd-check: ngcd-files
	diff ngcd/files.csv build/ngcd/files.csv && echo "OK ngcd files"
spr-map: ngcd-check
	$(PY) $(T)/spr_match.py match build/ngcd/spr_map.csv roms/mvs/039-c1.c1 roms/mvs/039-c2.c2 \
		roms/mvs/039-c3.c3 roms/mvs/039-c4.c4 -- build/ngcd/files/*.SPR

# the moved test build as a MAME set: see "Can the program be moved?" in HOW_TO_DISASSEMBLE.md
relocate-mame: relocate
	@mkdir -p build/reloc/roms/kotm2
	cp mame/roms/kotm2/039-* build/reloc/roms/kotm2/
	cp build/reloc/039-p1.p1 build/reloc/039-p2.p2 build/reloc/roms/kotm2/

unused-tiles: build/p1.bin
	$(PY) $(T)/unused_tiles.py $< docs/unreached $(LOGS)
unused-pictures: build/p1.bin
	$(PY) $(T)/unused_pictures.py $< docs/unreached
# code that can show the unreached tiles
unreached-callers:
	$(PY) $(T)/unreached_callers.py docs/unreached/callers.csv
unused-actions: build/p1.bin
	$(PY) $(T)/unused_actions.py $< docs/unreached/actions_seen.csv docs/unreached/unused_actions.csv

# stage data of the older revision and the prototype against retail (docs/prototype.md)
compare-builds: build/p1.bin
	$(PY) $(T)/compare_builds.py $< roms/mvs
rom-map: build/p1.bin
	$(PY) $(T)/rom_map.py $< docs/rom_map.png
scenery: build/p1.bin
	$(PY) $(T)/scenery.py $< docs/scenery_table.md
# code that nothing reaches
dead-code: build/prom.mame
	$(PY) $(T)/dead_code.py $< docs/dead_code.md
stage-scripts: build/p1.bin
	$(PY) $(T)/stage_scripts.py $< docs/stage_scripts.md
enemies: build/p1.bin
	$(PY) $(T)/enemies.py $< docs/enemy_table.md
