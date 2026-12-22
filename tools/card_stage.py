#!/usr/bin/env python3
"""Change the battle stored in a King of the Monsters 2 save on a memory card image (docs/memory_card.md).

usage: card_stage.py <card image> <new image> <0-7>     0 to 6 = battles 1 to 7, 7 = ending

The image must already hold a save made by the game (2 KB `.neo` file of MAME). The 64-byte record is found by its title;
its last two bytes are the checksum: minus the sum of the first 62 bytes, then the sum.
"""
import sys

TITLE = b'KING MONSTERS 2 '


def main():
    data, stage = bytearray(open(sys.argv[1], 'rb').read()), int(sys.argv[3])
    if not 0 <= stage <= 7:
        sys.exit('the battle must be 0 to 7')
    at = data.find(TITLE)
    if at < 0 or at + 64 > len(data):
        sys.exit('no King of the Monsters 2 save on this card')
    rec = data[at:at + 64]
    total = sum(rec[:62]) & 0xFF
    if rec[62] != -total & 0xFF or rec[63] != total:
        sys.exit('the checksum of the save is wrong: not changed')
    print(f'battle {rec[21]} -> {stage}')
    rec[20], rec[21] = 0, stage
    total = sum(rec[:62]) & 0xFF
    rec[62], rec[63] = -total & 0xFF, total
    data[at:at + 64] = rec
    open(sys.argv[2], 'wb').write(data)


if __name__ == '__main__':
    main()
