# RC-6 Receiver Firmware Notes

## Files read

1. `TASK.md` (lines 1-234, in full)
2. `isa.md` (lines 1-784, in three parts: 1-250, 251-550, 551-784)

No files outside `/Users/tavelarocque/census3-kits/rc6` were opened, listed, or searched. No rules were broken.

## Design

### Key timing insight

In RC-6 mode 0 at 1 MHz (unit `T` in `[440.0, 448.9]` cycles), every mark starts on the exact grid `t0 + k*T` (falling edge on active-low P0) and ends at `t0 + j*T + e` with `e` in `[-138, +166]` (rising edge on P0).

I considered three designs:
1. **Hardware bit sampler (`-sampler`)**: Manchester mode with fixed `wrap` does not directly handle the double-width trailer bit without extra care, and at 1 MHz a bit is ~888 cycles, so pure firmware on thread 0 is simpler and has exact control.
2. **Measure `T` on the header (0 to 15T) and sample on a fixed grid**: Works (each unit has a 136-cycle safe window), but requires measuring `T` and accumulating cycle delays without drift across 36.5 units.
3. **Middle-edge tracking with `wait ... timeout` (chosen)**: Because every `wait ... timeout` measures from one bit's middle edge to the next edge of opposite polarity, it always spans between one exact falling edge and one distorted rising edge. The two marks' distortions (`e1` and `e2`) never compound, and timing resynchronizes on every single bit with zero drift and no need to measure `T`.

### Why middle-edge tracking has ~58-63 cycles of margin everywhere

From the middle edge of bit `i` (held in `X`: `X = 0` at a falling edge `(2k+1)T`, `X = 1` at a rising edge `(2k+1)T + e`):

- **Normal bit `0 -> next` (from falling edge `(2k+1)T`)**:
  - Same bit (`0 -> 0`): rising edge at `T + e`, range `301..616` cycles.
  - Flip (`0 -> 1`): rising edge at `2T + e`, range `741..1065` cycles.
  - Optimal cutoff: midpoint `(616 + 741) / 2 = 678` cycles (62 cycles left margin, 63 right).
- **Normal bit `1 -> next` (from rising edge `(2k+1)T + e`)**:
  - Same bit (`1 -> 1`): falling edge at `T - e`, range `273..588` cycles.
  - Flip (`1 -> 0`): falling edge at `2T - e`, range `713..1037` cycles.
  - Optimal cutoff: midpoint `(588 + 713) / 2 = 650` cycles (62 cycles left margin, 63 right).
- **`mb0 (0) -> trailer` (from exact falling edge at `15T`)**:
  - `trailer = 0`: rising edge at `T + e`, range `301..616` cycles.
  - `trailer = 1`: rising edge at `3T + e`, range `1181..1514` cycles.
  - Uses the exact same 678-cycle cutoff as normal `0 -> next` (62 cycles left margin, 503 right).
- **`trailer (0) -> addr7` (from exact falling edge at `18T`)**:
  - `addr7 = 0`: rising edge at `2T + e`, range `741..1065` cycles.
  - `addr7 = 1`: rising edge at `3T + e`, range `1181..1514` cycles.
  - Optimal cutoff: midpoint `(1065 + 1181) / 2 = 1123` cycles (58 cycles margin both ways), achieved by adding a 445-cycle pre-delay (`678 + 445 = 1123`).
- **`trailer (1) -> addr7` (from rising edge at `18T + e`)**:
  - `addr7 = 1`: falling edge at `2T - e`, range `713..1037` cycles.
  - `addr7 = 0`: falling edge at `3T - e`, range `1153..1486` cycles.
  - Optimal cutoff: midpoint `(1037 + 1153) / 2 = 1095` cycles (58 cycles margin both ways), achieved by the same 445-cycle pre-delay (`650 + 445 = 1095`).

A crucial detail caught during design: if you simply waited a fixed delay after a rising edge (`X = 1`) and sampled P0, a `1 -> 1` pair with `e1 = +166, e2 = -138, T = 440` has its second rising edge at `880 - 138 - 166 = 576` cycles, which overlaps the `588`-cycle max delay to the falling edge! Using `wait 0 pin 0 timeout` instead of sampling avoids that completely because it triggers on the falling edge (`273..588` cycles) rather than sampling after it.

### Program structure

- **Header (`frame_start`, instructions 0-7)**: Every mode 0 frame has 4 complete marks before `mb0`'s middle edge (`0..6`, `8..9`, `11..12`, `13..14`) followed by `mb0`'s exact falling edge at `15T`. A 4-iteration `wait 0 / wait 1` loop followed by `wait 0 pin 0` lands on `15T`, with `X = 0` (`mb0 = 0`) and `Y = 0` (sentinel for trailer).
- **Bit transitions (`next_bit`, `state_1`, `state_0`, instructions 8-15)**:
  - `timeout = 645`, `timeout_vector = 27`.
  - In `state_1` (`X = 1`), 5 cycles elapse from the previous middle edge to `wait 0 pin 0 timeout`, giving an exact cutoff of `5 + 645 = 650`.
  - In `state_0` (`X = 0`), two `nop` delays (`nop [15]`, `nop [11]`) add 28 cycles, giving an exact cutoff of `5 + 28 + 645 = 678`.
  - `wait 0 pin 0 [1]` at instruction 15 matches the 1-cycle `jmp got_bit` on all other paths so every path reaches `got_bit` 2 cycles after its middle edge.
- **Timeout handler (`timeout_vec`, instructions 27-33)**: Branches on `!x` (`X` is preserved across `wait ... timeout`), flips `X`, waits for the new bit's middle edge, and jumps to `got_bit`.
- **Shift, trailer handling, and push (`got_bit`, `is_trailer`, instructions 16-26)**:
  - `in x, 1` shifts the bit into the ISR (`in_msb_first=1`, `threshold=16`).
  - Waiting for each bit's middle edge before shifting/pushing also guarantees that Word 1 is never pushed before `16T` (pushed at `18T + e + 7 >= 16T + 749`) and Word 2 is never pushed before `50T` (pushed at `51T + e + 7 >= 50T + 309`), even when `e = -138`.
  - `jmp y-- next_bit` loops for the 15 data transitions (`Y = 15..1`). When `Y = 0`, it falls through for both the trailer bit and `cmd0`; `jmp !isrf is_trailer` distinguishes them (ISR count is 1 < 16 for trailer, 16 == 16 for `cmd0`).
  - `is_trailer` pushes Word 1 (trailer bit), delays 445 cycles using `Y`, sets `Y = 15`, and jumps to `next_bit`.
  - After `cmd0`, `push` sends Word 2 (`(addr << 8) | cmd`), `wait 1 pin 0` ensures P0 has returned high if `cmd0 = 0`, and `jmp frame_start` prepares for the next frame.
- **Configuration (`run_args.txt`)**: `-config in_msb_first=1,threshold=16,timeout=645,timeout_vector=27`. All pins remain inputs (default), synchroniser stays enabled (its constant 2-cycle delay cancels out between edges), and thread 1 is not used.

## `pe_sim` runs

Total runs: 30.

1. `./pe_sim run rc6.s -help`: confirmed CLI flags and `-config` field names.
2. `./pe_sim asm rc6.s`: assembled cleanly into 34 words (addresses 0..33); verified `timeout_vec` at address 27 (`0x1b`), `state_0` at 12, `is_trailer` at 22, `flip_to_1` at 31.
3. `TASK.md` example (`t0=5000, T=444.444, trailer=0, addr=0x2A, cmd=0x5C, e=0`): PASS. Pushed `0x0000` at cycle 13007 (`+896` after `16T`) and `0x2A5C` at cycle 27674 (`+452` after `50T`).
4. Cutoff probe `bit0_to_next` dur=677: caught (`addr6=0`).
5. Cutoff probe `bit0_to_next` dur=678: caught (`addr6=0`).
6. Cutoff probe `bit0_to_next` dur=679: timed out (`addr6=1`). Confirmed exact cutoff 678.
7. Cutoff probe `bit1_to_next` dur=649: caught (`addr6=1`).
8. Cutoff probe `bit1_to_next` dur=650: caught (`addr6=1`).
9. Cutoff probe `bit1_to_next` dur=651: timed out (`addr6=0`). Confirmed exact cutoff 650.
10. Cutoff probe `trailer0_to_addr7` dur=1123: caught (`addr7=0`).
11. Cutoff probe `trailer0_to_addr7` dur=1124: timed out (`addr7=1`). Confirmed exact cutoff 1123.
12. Cutoff probe `trailer1_to_addr7` dur=1095: caught (`addr7=1`).
13. Cutoff probe `trailer1_to_addr7` dur=1096: timed out (`addr7=0`). Confirmed exact cutoff 1095.
14. Stress suite `T440_all_e-138` (6 frames, min 20T gap, `0x0000/0xFFFF/0xAA55/0x55AA`, both trailers): PASS (12 words, min `+309` after start, `-2433` before deadline).
15. Stress suite `T440_all_e+166` (6 frames): PASS (12 words, min `+447` / `-2267`).
16. Stress suite `T440_alt_adv` (6 frames, alternating `-138/+166` and adversarial short stretches): PASS (12 words, min `+309` / `-2267`).
17. Stress suite `T448.9_all_e-138` (6 frames, `t0=20000`): PASS (12 words, min `+318` / `-2442`).
18. Stress suite `T448.9_all_e+166` (6 frames, `t0=20000`): PASS (12 words, min `+456` / `-2276`).
19. Stress suite `T448.9_alt_adv` (6 frames, alternating and adversarial long stretches): PASS (12 words, min `+318` / `-2276`).
20. Stress suite `repeat_106.7ms_cmd0=0` (6 identical frames, 188T gap, 571,446 cycles): PASS (12 words, min `+452` / `-2437`).
21. Stress suite `max_125ms_gap_cmd0=1` (6 identical frames, 280T gap, 791,840 cycles): PASS (12 words, min `+314` / `-2576`).
22. Stress suite `rand_1` (6 random frames, `T=448.9`, random gaps and per-mark distortion): PASS (12 words).
23. Stress suite `rand_2` (6 random frames, `T=440.0`): PASS (12 words).
24. Stress suite `rand_3` (6 random frames, `T=440.0`): PASS (12 words).
25. Stress suite `rand_4` (6 random frames, `T=448.9`): PASS (12 words).
26. Stress suite `rand_5` (6 random frames, `T=440.0`): PASS (12 words).
27. Single frame `cmd0=0, trailer=1, t0=2000, T=440.0, e=+166`: PASS (2 words).
28. Single frame `cmd0=1, trailer=0, t0=20000, T=448.9, e=-138`: PASS (2 words).
29. Beyond-spec margin test `T=440.0`, adversarial `e in [-185, +215]` (~48 cycles beyond spec): PASS (6 frames, 12 words).
30. Beyond-spec margin test `T=448.9`, adversarial `e in [-185, +215]` (~48 cycles beyond spec): PASS (6 frames, 12 words).

Every run also confirmed that `pins` only emitted the initial `pins 0 ff` line and no `rx1` output appeared. Temporary test files were deleted after testing.

## Program length

**34 instructions** (thread 0 only, in `rc6.s`; thread 1 unused).

## Notes on `isa.md` and the chip

Nothing in `isa.md` contradicted `pe_sim` in any of the features used here; cycle counts, `wait ... timeout`, `jmp y--`, `jmp !isrf`, `in_msb_first`, `push`, and the 2-cycle input synchroniser all matched the specification to the exact cycle.

A few small points worth noting:
- **No `jmp pin` instruction**: Unlike RP2040 PIO, there is no direct conditional branch on a pin level. `wait ... timeout` works very cleanly as a timed edge branch when one timeout value suffices, though having only a single `timeout_vector` per thread requires saving state in `X` or `Y` when multiple `wait ... timeout` sites share the vector.
- **`timeout_vector` is numeric only**: `-config timeout_vector=N` takes a raw instruction address rather than a label from the assembly file, so editing instructions above the handler requires updating `run_args.txt` manually.
- **`wait ... timeout` boundary phrasing**: `isa.md` says a wait with `timeout = T` "stalls for T ticks at most and jumps on tick T + 1", which is accurate, though explicitly noting that the pin is sampled on ticks `0` through `T` (so a change on tick `T` succeeds and a change on tick `T + 1` times out) would save a quick mental check.
- **Hex prefix inconsistency in `pe_sim` flags**: `-inputs 0xNN` requires `0x` while `-stimulus FILE` accepts hex without `0x`. `isa.md` documents this clearly, though it is easy to overlook.
