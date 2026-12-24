# How it thinks

**It looks at a single move.** It tries every one it can make, and none of yours. What it does do is look very carefully at how the board is left after each.

## Step by step

1. It makes a trial move, on a copy of the board.
2. It notes **how many pieces of each side reach each square**, and which of them is the cheapest.
3. From that it works out three sums (`evalua`, 0x5D2D): **what it takes**, **what you could take from it** and **what it could take from you afterwards**.
4. It keeps the one that comes out best (`decide`, 0x676C): the one that loses least, or the one that takes more than it loses.

If several tie, it prefers the one with more promoted pieces, then the one that threatens most, then the one that attacks most near your king.

**It never adds up each side's pieces to see who is winning.** It only looks at what is at stake right then.

## What each piece is worth

| | Normal | Promoted |
|---|---|---|
| King | 40 | |
| Rook | 17 | 22 |
| Bishop | 16 | 20 |
| Gold | 8 | |
| Silver | 8 | 8 |
| Knight | 4 | 6 |
| Lance | 4 | 5 |
| Pawn | 1 | 2 |

Those are the points for taking it. It has three more tables, slightly different, for what it threatens and what it risks.

## Some twenty rules

On top of the sums, it corrects. A few:

- Moving to where it will be taken, taking nothing: 20 off.
- Dropping a good piece far from both kings: 2 off.
- Moving the king is frowned upon.
- **It promotes whenever it can.** It never considers anything else.

When it has enough pieces to attack, it changes: **it accepts losing something in exchange for threatening more**.

## Checkmate

It is the only thing for which it looks one step further. If it gives check **from one or two squares away from the king**, it checks whether you have a way out (`es_mate`, 0x693D). If not, it plays that.

From further away it does not check. It can mate you **without noticing**: it says "check", makes you move, and then takes the king.

## The openings

Its first moves are written down: **thirteen books**. There is one for each handicap, and without a handicap **it draws lots** among three (`elige_apertura`, 0x4C65). That is **the only chance in the whole game**. After that, it always answers the same thing the same way.

It leaves the book when the blows start, and after 51 moves at most.

## How long it takes

Measured over 700 moves, on our emulator:

| | |
|---|---|
| The quickest | a tenth of a second |
| The usual | 5 seconds |
| The slowest | **26.6 seconds** |

The more pieces it has taken, the longer it takes: it tries dropping each of them on every empty square.

## How we know

We wrote its way of thinking out again, in a separate program (`tools/piensa.py`), and had it choose in the same positions as the cartridge: **672 turns in a row, over 12 games, and always the same move**.
