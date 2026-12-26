#!/bin/bash
# Makes docs/screens/towers_statue.gif: the towers (left) and the unplaced statue (right) knocked down, at the speed of the game.
# Usage: collapse_gif.sh STATES OUT.gif     (from the repository root; STATES: directory of tools/save_states.sh, with sta/; needs ffmpeg)
set -e
[ $# = 2 ] || { sed -n 2,3p "$0"; exit 1; }
MAME=$(command -v mame || echo /usr/games/mame)
W=build/collapse; rm -rf "$W"; mkdir -p "$W"
film() { # WHAT, directory of the states
  WHAT=$1 "$MAME" kotm2 -bios euro -rompath mame/roms -video none -sound none -nothrottle -skip_gameinfo -state_directory "$2" -snapshot_directory "$W/$1" \
    -cfg_directory "$W/cfg_$1" -nvram_directory "$W/nvram_$1" -autoboot_delay 0 -autoboot_script tools/mame_collapse.lua 2>&1 | grep -E 'steps done|^statue|rror:.*lua' || true
}
STATE=battle1_1p_boss film towers "$1/sta" &
BATTLE=1 NAME=statue BG=0 OUT=$W/log.txt LAST=1000000 STEP=1000000 film make_statue "$W/sta"
STATE=statue_start film statue "$W/sta"
wait
ffmpeg -y -loglevel error -framerate 20 -pattern_type glob -i "$W/towers/f_*.png" -framerate 20 -pattern_type glob -i "$W/statue/f_*.png" -filter_complex \
  "[0]pad=328:224:0:0:white[a];[a][1]hstack=shortest=1,split[b][c];[b]palettegen=max_colors=255[p];[c][p]paletteuse=dither=none:diff_mode=rectangle" -loop 0 "$2"
