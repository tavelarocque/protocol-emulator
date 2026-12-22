# ultraembedded UART

Test only, not part of the chip. Used by round 2 of the injector scorecard
([docs/scorecard2-prereg.md](../../../docs/scorecard2-prereg.md)).

- [ultraembedded/cores](https://github.com/ultraembedded/cores/tree/cf4d771b5fbfa5ba9a34d58b127af54832c17545/uart) at `cf4d771b5fbfa5ba9a34d58b127af54832c17545` (2021-07-01), checked 2026-12-21. The `uart/` directory last changed in `80241c773f54492e72e98d7a45ca174ab637840b`.
- Unmodified `uart/rtl/uart.v`, the core of the Wishbone UART. The
  Wishbone register wrapper is not used.
- GPL 2 or later, as stated in the source header. Upstream has no
  standalone licence file. The included GPL 2 text is the one GCC 16.2.0
  ships as `COPYING`.
