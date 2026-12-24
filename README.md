# Shougi - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Shougi** (Pony Canyon, 1985) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 12,930 bytes of code and 19,838 of named data; not one byte unassigned.
- **52.1 %** of the instructions commented, 621 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- What the computer looks at before moving, with the value of each piece: [HOW IT THINKS](docs/HOW-IT-THINKS.md). Which rules it keeps and which it skips: [THE RULES](docs/THE-RULES.md).
- The keys it never mentions on screen and the checkmate that should not count: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Shougi-disassembly/>
(in Spanish: <https://antxiko.github.io/Shougi-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `shougi.rom` (sha1 `83df4081...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
