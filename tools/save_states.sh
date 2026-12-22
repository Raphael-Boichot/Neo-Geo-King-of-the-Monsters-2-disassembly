#!/bin/bash
# Makes or checks a MAME save state for every battle, with one and with two players (docs/save_states.md).
# Usage: save_states.sh make|check DIR [BATTLE...]     (from the repository root; DIR gets sta/, pictures and logs; JOBS=n runs at once)
# Battle 8 is the versus game (two players only). States only load in the MAME version, with the ROM set and the system ROM that made them.
set -e
[ $# -ge 2 ] || { sed -n 2,4p "$0"; exit 1; }
export WHAT=$1 DIR=$(realpath -m "$2"); shift 2
MAME=$(command -v mame || echo /usr/games/mame); export MAME
one() {
  local b=$1 p=$2 bgs=(x 0 2 3 4 1 5 6 7)
  local n=battle${b}_${p}p; [ "$b" = 8 ] && n=versus_2p
  mkdir -p "$DIR/run/$n" "$DIR/pictures" "$DIR/sta"
  export P2=$((p - 1)) BG=${bgs[$b]} OUT=$DIR/run/$n/out.txt LAST=1000000 STEP=1000000 BATTLE=$b NAME=$n
  [ "$b" = 7 ] && [ "$WHAT" = make ] && export WEAK=120
  go() { "$MAME" kotm2 -bios euro -rompath mame/roms -video none -sound none -nothrottle -skip_gameinfo -state_directory "$DIR/sta" -snapshot_directory "$DIR/pictures" \
    -cfg_directory "$DIR/run/$n/cfg" -nvram_directory "$DIR/run/$n/nvram" -autoboot_delay 0 -autoboot_script "$1" 2>&1 | grep -E '^(battle|versus)|rror:.*(state|lua)' || true; }
  if [ "$WHAT" = make ]; then go tools/mame_save_states.lua
  else for s in start boss famardy; do [ -f "$DIR/sta/kotm2/${n}_$s.sta" ] && TILELOG=$DIR/run/$n/tiles_$s.txt STATE=${n}_$s go tools/mame_state_check.lua || true; done; fi
  rm -f "$DIR"/pictures/fight_*.png
}
export -f one
for b in ${@:-1 2 3 4 5 6 7 8}; do for p in 1 2; do [ "$b$p" = 81 ] || echo "$b $p"; done; done | xargs -P "${JOBS:-4}" -L1 bash -c 'one $0 $1'
