# Reviewer's checks of the wbuart row

These files go with [docs/review-scorecard2-wbuart.md](../../docs/review-scorecard2-wbuart.md).
They were written for the review and import nothing from `scorecard/`.

- `recount.py` reads the raw JSON records in `scorecard/results2/wbuart/`
  (or a directory given as its argument), rebuilds the K/O/D plan from the
  clean gate's wire, classifies every cell by the addendum's rules, and
  prints every number the report gives for the row: the tables, the
  second count, the 21 cells, the 33 frame-error cells, delivered bytes,
  the delay of late deliveries, and the cell-by-cell comparison with
  `u16550` (whose records it also classifies itself, from the LSR reads).
  `recount.log` is its output on the committed records.

      python scorecard/review-wbuart/recount.py
      python scorecard/review-wbuart/recount.py <scratch>/scorecard/results2/wbuart

- `tb_review_rxuart.v` drives the vendored, unmodified
  `test/third_party/wbuart32/rxuart.v` with characters built here. The line
  changes on the falling clock edge, outputs are read just after each
  rising edge, and every `o_wr` and flag change is printed. Cases: parity
  polarity in our setting, each 8E2 fault on the middle of three
  back-to-back characters, parity and first stop wrong together, 8N1,
  8E1 and 8N2, each followed by two clean characters after an idle gap.
  `review_rxuart.log` is its output.

      iverilog -g2012 -o /tmp/rv.vvp scorecard/review-wbuart/tb_review_rxuart.v \
        test/third_party/wbuart32/rxuart.v && vvp -n /tmp/rv.vvp

Tools used: Icarus Verilog 13.0, Python 3.12.
