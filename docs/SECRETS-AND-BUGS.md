# Secrets and bugs

## The keys it does not tell you about

**F1** takes back, **F3** saves, **F4** loads, **F5** replays the game, and while watching it **RETURN** lets you carry on playing from there. Nowhere on screen does it say so. They are explained in [the game](THE-GAME.html).

There are no others: we looked at the whole list of keys it attends to.

## The mate that should not count

Giving mate by dropping a pawn is forbidden in shogi. Here it counts, and the computer does it too. It is told in [the rules](THE-RULES.html).

## The bugs

- **TAPE ERRO!** It is one R short.
- **Move 1,000.** The counter has three digits. On reaching a thousand, the first one comes from another drawing (`pinta_contador`, 0x52FD).

![the broken counter](imagenes/fallo_jugada_1001.png)

- **Extremely long games break.** The list of moves has no limit. With 1,364 it can no longer be saved, and some 120 later it tramples the board itself.
- **With another cartridge in an earlier slot, it does not start properly.** To find itself it looks for a slot that begins with the letter A, and every cartridge does. We tested it with the routine on its own, not with two cartridges in an MSX.
- **A reward it never gives.** It was going to value taking the piece you have just moved more highly, but it erases the mark before looking at it.

## The leftovers

- **Two sounds** nothing asks for: they are in [the sound](THE-SOUND.html).
- **A clock** nobody starts.
- **Five tiles** that are on no screen we know of, one of them a letter B.

## The other copies

- **The one marked [a]** changes five bytes of the slot search. It works with another cartridge in front, but in expanded slots it never finds itself. The game comes out the same. It looks to us like a patch made by hand on ours.
- **The one marked [f slot handling]** fixes that search properly.

## The relatives

- **Tanigawa Kouji no Shougi Shinan** (Pony Canyon, 1986) is an expansion of this one: 8,206 identical bytes, with the openings and the demo.
- **Shougi Meijin** (Toshiba-EMI, 1985) has **the same tables of piece values**, byte for byte, and pieces of the program. The drawings are different.

System Soft signs this cartridge. That it also made the Toshiba-EMI one is a guess of ours. [Generation MSX](https://www.generation-msx.nl/software/system-soft/shogi/765/) lists the game as theirs, with no people's names.
