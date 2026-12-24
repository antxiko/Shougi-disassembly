# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `shougi.rom` (32,768 bytes, sha1 `83df4081529fe5b8bb0a3601614d36c8384c9202`):

    make comprueba    # the sha256 of the dump
    make              # the listing, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

The listing, the names and the comments are in Spanish.

## The figures

| | |
|---|---|
| bytes | 32,768 |
| of which, code | 12,930 |
| and data, named | 19,838 |
| unidentified bytes | 0 |
| instructions | 5,881 |
| commented instructions | 3,065 (52.1%) |
| routines and labels | 621 |

The program and its data end at 0x915D. **What is left, 11,938 bytes, is filler.**

## The checks

- **672 turns** of the computer worked out separately, with its rules: always the same move.
- **44,353 screens** painted from the ROM and compared with the cartridge running: 0 pixels of difference.
- The rules, one by one, with you and with the computer.

Everything is measured on our emulator, not on an MSX.

## The memory

| Zone | What is there |
|---|---|
| 0xD000 | the list of moves, three bytes each |
| 0xE000 | which of the player's and the computer's pieces reach each square |
| 0xE14F | the player's board, 11 by 11 counting the edge |
| 0xE1C8 | the computer's |
| 0xE241 | the pieces taken |
| 0xE24F | the copy for trying moves |

## The main routines

| Address | What it does |
|---|---|
| 0x481A | take back |
| 0x5446 | the demo |
| 0x5667 | show the computer's move |
| 0x5D2D | the sums for a move |
| 0x676C | decide whether it beats the one it had |
| 0x693D | check for mate |
| 0x6C7B | check your move |
| 0x7FC2 | the title screen |
