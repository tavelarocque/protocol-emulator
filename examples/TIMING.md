# How long each loop takes

Generated from model/firmware.ml by bin/firmware_timing.ml, with the timing
checker in timing/timing.ml; CI regenerates it and fails if it differs.

An instruction takes one tick plus its delay field, unless it stalls on a
pin or a FIFO, so the time of a path through a program can be read off the
listing. For every label that starts a loop, the checker follows every path
through one turn of the loop and adds up its ticks; a counted loop inside it
(`l: ... jmp x-- l`) takes its counter plus one turns. `x` and `y` are the
registers' values when the turn starts, and a tick is one clock cycle, or
`clkdiv` cycles.

**fixed** means every path through the turn takes that time, whatever
branch the data takes, as long as the FIFOs keep up: that is what makes a
protocol's bit time exact. **varies** lists the times of the paths that
differ (a protocol whose bits differ in length, or a branch that does not
change the line). **not fixed** means a path waits for a pin, or counts a
value the program reads, so its time is set from outside. Counted loops
themselves are listed only in the totals.

A comment `; @period EXPR` on a label's line declares that loop's time, and
`pe_sim asm` then refuses the program if any path disagrees. The checker is
tested against the reference model on 300 random programs (timing.ml).

114 programs, 466 loops: 91 fixed, 25 varying, 76 not fixed, and 274 counted loops.

## uart_tx

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `bit` | fixed: y + 4 ticks |

## echo

| Loop | One turn |
|---|---|
| `loop` | fixed: 5 ticks |

## spi_controller

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `bit` | varies: 2*y + 9, 2*y + 14 ticks |

## spi_mode1

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `bit` | varies: 2*y + 9, 2*y + 14 ticks |

## spi_mode2

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `bit` | varies: 2*y + 9, 2*y + 14 ticks |

## spi_mode3

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `bit` | varies: 2*y + 9, 2*y + 14 ticks |

## spi_fast

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `byte` | fixed: 21 ticks |

## uart_rx

| Loop | One turn |
|---|---|
| `bit` | fixed: y + 4 ticks |

## jtag

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `word` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 5 ticks |

## swd

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `word` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 5 ticks |

## usb

| Loop | One turn |
|---|---|
| `next` | not fixed: waits for a pin |
| `bit` | fixed: 8 ticks |

## onewire

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `slot` | fixed: 76 ticks |

## can_tx

| Loop | One turn |
|---|---|
| `zo` | not fixed: waits for a pin |

## dmx_tx

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `brk` | fixed: 4*y + 7 ticks |
| `bit` | fixed: y + 4 ticks |

## wiegand_tx

| Loop | One turn |
|---|---|
| `frame` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 40 ticks |

## nec_tx

| Loop | One turn |
|---|---|
| `word` | not fixed: contains a loop it cannot count |
| `bit` | varies: 85, 170 ticks |

## mdio

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 4 ticks |

## dali_tx

| Loop | One turn |
|---|---|
| `hi` | not fixed: contains a loop it cannot count |
| `zero` | fixed: 16 ticks |

## rc5_tx

| Loop | One turn |
|---|---|
| `fetch` | not fixed: contains a loop it cannot count |
| `one` | fixed: 128 ticks |
| `gap` | fixed: 258 ticks |

## wiegand_rx

| Loop | One turn |
|---|---|
| `poll` | not fixed: waits for a pin |

## cec

| Loop | One turn |
|---|---|
| `bit` | fixed: 24 ticks |
| `abort` | fixed: 5 ticks |

## bitstream

| Loop | One turn |
|---|---|
| `cell` | fixed: 2 ticks |

## tdm_tx

| Loop | One turn |
|---|---|
| `sync` | not fixed: contains a loop it cannot count |

## tlc5620

| Loop | One turn |
|---|---|
| `next` | varies: 30, 35 ticks |

## sirc_tx

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `g` | fixed: 48 ticks |

## sle4442

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `cbit` | varies: 5, 10 ticks |
| `data` | fixed: 44 ticks |

## nes_pad

| Loop | One turn |
|---|---|
| `next` | fixed: 41 ticks |

## sbus_tx

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `bit` | fixed: y + 6 ticks |

## dshot

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `sum` | fixed: 2 ticks |
| `rev` | fixed: 3 ticks |
| `bit` | fixed: 8 ticks |

## xy2_x

| Loop | One turn |
|---|---|
| `frame` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 5 ticks |

## caliper

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 8 ticks |

## i3c

| Loop | One turn |
|---|---|
| `next` | fixed: 6 ticks |

## sent_tx

| Loop | One turn |
|---|---|
| `data` | varies: 24, 26, 28, 30, 32, 34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 54 ticks |

## j1850_tx

| Loop | One turn |
|---|---|
| `pas` | not fixed: contains a loop it cannot count |
| `quiet` | not fixed: contains a loop it cannot count |
| `rev` | fixed: 3 ticks |

## cjtag

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `word` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 13 ticks |

## pjdl

| Loop | One turn |
|---|---|
| `first` | not fixed: contains a loop it cannot count |
| `hbit` | fixed: 13 ticks |
| `mbit` | fixed: 13 ticks |
| `pnext` | not fixed: contains a loop it cannot count |
| `pbit` | fixed: 13 ticks |
| `ebit` | fixed: 13 ticks |

## lfast

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `word` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 5 ticks |
| `crc` | fixed: 5 ticks |

## mil1553_bc

| Loop | One turn |
|---|---|
| `bit` | varies: 10, 50 ticks |

## arinc429_tx

| Loop | One turn |
|---|---|
| `rev` | fixed: 3 ticks |
| `bit` | varies: 20, 22 ticks |

## spacewire_chars

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `nulls` | fixed: 16 ticks |
| `dbit` | fixed: 3 ticks |

## spacewire_ds

| Loop | One turn |
|---|---|
| `even` | fixed: 10 ticks |

## iso7816

| Loop | One turn |
|---|---|
| `rst1` | fixed: 529 ticks |
| `rbit` | fixed: 372 ticks |
| `ta` | not fixed: waits for a pin |
| `sbit` | not fixed: waits for a pin |

## iso7816_clk

| Loop | One turn |
|---|---|
| `clk` | fixed: 2 ticks |

## knx_tx

| Loop | One turn |
|---|---|
| `char` | not fixed: contains a loop it cannot count |
| `bit` | fixed: 104 ticks |
| `abit` | fixed: 104 ticks |
| `qo` | fixed: 514 ticks |

## mvb

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `bitn` | fixed: 24 ticks |
| `bitl` | fixed: 24 ticks |
| `cb` | fixed: 24 ticks |

## ltc

| Loop | One turn |
|---|---|
| `bit` | not fixed: contains a loop it cannot count |
| `bo` | fixed: 200 ticks |

## dcc

| Loop | One turn |
|---|---|
| `pre` | not fixed: contains a loop it cannot count |
| `sb2` | not fixed: contains a loop it cannot count |
| `nxt` | varies: 116, 200 ticks |

## opentherm

| Loop | One turn |
|---|---|
| `hi` | fixed: 3 ticks |
| `lo` | fixed: 3 ticks |
| `bit` | fixed: 20 ticks |
| `mgap` | fixed: 514 ticks |

## adb_host

| Loop | One turn |
|---|---|
| `bit` | varies: 20, 73, 78 ticks |

## adb_keyboard

| Loop | One turn |
|---|---|
| `bit` | not fixed: waits for a pin |
| `zero` | not fixed: waits for a pin |
| `more` | not fixed: waits for a pin |

## joybus_console

| Loop | One turn |
|---|---|
| `cbit` | fixed: 16 ticks |
| `pad` | fixed: 3 ticks |

## joybus_controller

| Loop | One turn |
|---|---|
| `sbit` | fixed: 16 ticks |
| `ibit` | fixed: 16 ticks |

## iebus_master

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |

## railcom_station

| Loop | One turn |
|---|---|
| `pre` | not fixed: contains a loop it cannot count |
| `sb2` | not fixed: contains a loop it cannot count |
| `nxt` | varies: 116, 200 ticks |

## railcom_detector

| Loop | One turn |
|---|---|
| `bit` | fixed: 16 ticks |
| `bit2` | fixed: 16 ticks |

## kaseikyo_tx

| Loop | One turn |
|---|---|
| `b0` | varies: 64, 128 ticks |
| `b1` | varies: 64, 128 ticks |
| `b2` | varies: 64, 128 ticks |
| `lo` | fixed: 178 ticks |

## denon_tx

| Loop | One turn |
|---|---|
| `bit` | not fixed: contains a loop it cannot count |
| `lo` | fixed: 173 ticks |

## lego_pf

| Loop | One turn |
|---|---|
| `start` | not fixed: waits for a pin |
| `tv` | not fixed: waits for a pin |
| `nx` | varies: 32, 54 ticks |
| `zc` | varies: 14, 36 ticks |

## rc_mm

| Loop | One turn |
|---|---|
| `next` | varies: 64, 88, 112, 136 ticks |
| `lb` | fixed: 24 ticks |
| `fx` | fixed: 129 ticks |

## fdxb

| Loop | One turn |
|---|---|
| `zero` | fixed: 38 ticks |
| `data` | varies: 38, 76 ticks |
| `frame` | not fixed: contains a loop it cannot count |
| `hunt` | not fixed: contains a loop it cannot count |
| `fbit` | not fixed: contains a loop it cannot count |
| `fok` | not fixed: contains a loop it cannot count |
| `f9` | not fixed: contains a loop it cannot count |
| `fcrc` | not fixed: contains a loop it cannot count |
| `fkeep` | not fixed: contains a loop it cannot count |
| `fnext` | not fixed: contains a loop it cannot count |
| `hz` | not fixed: contains a loop it cannot count |
| `hz0` | not fixed: contains a loop it cannot count |

## mfm_encode

| Loop | One turn |
|---|---|
| `next` | not fixed: contains a loop it cannot count |
| `r1` | fixed: 3 ticks |
| `r2` | fixed: 3 ticks |
| `c1` | fixed: 7 ticks |
| `bit` | fixed: 7 ticks |
| `a1` | not fixed: contains a loop it cannot count |
| `a2` | fixed: 2 ticks |

## mfm_write

| Loop | One turn |
|---|---|
| `cell` | fixed: 8 ticks |

## bissc_master

| Loop | One turn |
|---|---|
| `ackl` | fixed: 8 ticks |
| `strl` | fixed: 8 ticks |

## hdq_host

| Loop | One turn |
|---|---|
| `bit` | varies: 42, 84, 86 ticks |

## hdq_gauge

| Loop | One turn |
|---|---|
| `poll` | fixed: 5 ticks |

## svi2_cpu

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `second` | fixed: 16 ticks |

## rvswd_probe

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `wl` | fixed: 16 ticks |

## keeloq_cipher

| Loop | One turn |
|---|---|
| `low` | not fixed: waits for a pin |

## keeloq_tx

| Loop | One turn |
|---|---|
| `bit` | fixed: 48 ticks |

## keeloq_key

| Loop | One turn |
|---|---|
| `back` | not fixed: waits for a pin |

## keeloq_low

| Loop | One turn |
|---|---|
| `round` | fixed: 36 ticks |
| `send` | fixed: 3 ticks |

## adat_frame

| Loop | One turn |
|---|---|
| `block` | fixed: 56 ticks |

## adat_line

| Loop | One turn |
|---|---|
| `bit` | fixed: 5 ticks |

## swire_master

| Loop | One turn |
|---|---|
| `next` | not fixed: waits for a pin |

## tm1637_bus

| Loop | One turn |
|---|---|
| `fresh` | fixed: 3 ticks |

## tm1637_regs

| Loop | One turn |
|---|---|
| `next` | varies: 8, 11, 15, 19, 22, 23, 25, 28 ticks |

## tm1637_ctl

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |

## onkyo_ri_tx

| Loop | One turn |
|---|---|
| `gap` | fixed: 79 ticks |
| `pulse` | varies: 40, 60 ticks |

## rc6_tx

| Loop | One turn |
|---|---|
| `ld1` | fixed: 64 ticks |
| `l1` | not fixed: contains a loop it cannot count |
| `d0` | fixed: 64 ticks |
| `l1b` | fixed: 64 ticks |
| `d0b` | fixed: 64 ticks |

## qi_tx

| Loop | One turn |
|---|---|
| `bit` | not fixed: contains a loop it cannot count |
| `ppe` | not fixed: contains a loop it cannot count |
| `ppo` | fixed: 4 ticks |
| `pre` | fixed: 200 ticks |
| `er1` | fixed: 514 ticks |

## morse_tx

| Loop | One turn |
|---|---|
| `el` | varies: 20, 40 ticks |
| `tail` | not fixed: contains a loop it cannot count |

## pxx1_crc

| Loop | One turn |
|---|---|
| `loop` | varies: 18, 36 ticks |

## pxx1_tx

| Loop | One turn |
|---|---|
| `idle` | not fixed: contains a loop it cannot count |
| `send_0` | not fixed: contains a loop it cannot count |
| `next_bit` | fixed: 48 ticks |
