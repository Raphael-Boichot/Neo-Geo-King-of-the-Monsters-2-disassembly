#!/bin/bash
# Makes a GIF of a building knocked down, at the speed of the game: the Twin Towers (docs/screens/twin_towers.gif) or the unplaced Statue of Liberty.
# Usage: collapse_gif.sh towers|statue STATES OUT.gif     (from the repository root; STATES: directory of tools/save_states.sh, with sta/; needs ffmpeg)
set -e
[ $# = 3 ] || { sed -n 2,3p "$0"; exit 1; }
MAME=$(command -v mame || echo /usr/games/mame)
W=build/collapse; rm -rf "$W"; mkdir -p "$W"
film() { # WHAT, directory of the states
  WHAT=$1 "$MAME" kotm2 -bios euro -rompath mame/roms -video none -sound none -nothrottle -skip_gameinfo -state_directory "$2" -snapshot_directory "$W/$1" \
    -cfg_directory "$W/cfg_$1" -nvram_directory "$W/nvram_$1" -autoboot_delay 0 -autoboot_script tools/mame_collapse.lua 2>&1 | grep -E 'steps done|^statue|rror:.*lua' || true
}
if [ "$1" = towers ]; then
  STATE=battle1_1p_boss film towers "$2/sta"
else
  BATTLE=1 NAME=statue BG=0 OUT=$W/log.txt LAST=1000000 STEP=1000000 film make_statue "$W/sta"
  STATE=statue_start film statue "$W/sta"
fi
ffmpeg -y -loglevel error -framerate 20 -pattern_type glob -i "$W/$1/f_*.png" -filter_complex \
  "split[b][c];[b]palettegen=max_colors=255[p];[c][p]paletteuse=dither=none:diff_mode=rectangle" -loop 0 "$3"
