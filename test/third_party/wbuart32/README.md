# ZipCPU wbuart32 `rxuart`

Test only, not part of the chip. Used by the later addition to round 2 of
the injector scorecard
([docs/scorecard2-addendum.md](../../../docs/scorecard2-addendum.md)).

- [ZipCPU/wbuart32](https://github.com/ZipCPU/wbuart32/tree/f43a6b83c3a70fb2ac0696a45c5545b233fb860b) at `f43a6b83c3a70fb2ac0696a45c5545b233fb860b` (2024-01-29), checked 2026-12-21. `rtl/rxuart.v` last changed in `3baafc7db12e5e307f3dd3aa69d31816bdfb7c07` (2024-01-12).
- Unmodified `rtl/rxuart.v`, the full receiver (Dan Gisselquist). Not
  `rxuartlite.v`, which has no error outputs, and not the `wbuart.v` bus
  wrapper. Compared byte for byte with the file at the pinned commit on
  2026-12-21.
- Licence: the source header says GPL version 3 "or (at your option) any
  later version", and "License: GPL, v3". `LICENSE` is the repository's
  licence file, unmodified: the text of the GNU General Public License,
  version 3.
- Needs `-g2012` in Icarus Verilog 13.0: the module declares `localparam`s
  in its parameter port list.
- No change was needed to simulate it.
- Also unmodified from the same commit, for the standalone test in
  [repro/](repro/) only (not used by the scorecard): `rtl/wbuart.v` (the
  author's Wishbone wrapper), `rtl/ufifo.v` and `rtl/txuart.v`, which it
  instantiates. Same licence header. Each compared byte for byte with the
  pinned commit on 2026-12-21.
