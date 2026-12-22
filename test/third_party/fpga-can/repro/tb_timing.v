// Standalone bit-timing test of the vendored FPGA-CAN core (../can_top.v and
// its two submodules, unmodified). No chip, no firmware, no injector.
//
// The testbench builds a CAN 2.0A data frame from the specification
// (identifier 0x123, DLC 3, data 01 02 03, CRC-15 with polynomial 0x4599,
// stuff bits after five equal bits from SOF to the end of the CRC), and
// drives it onto a wired-AND bus with the core's can_tx. The core runs at
// 10 MHz. The transmitter's bit time is 40 core clocks times (1 + df).
//
// A frame "passes" if the core delivers identifier 0x123 with 01 02 03 and
// drives its ACK. Every run resets the core and gives it 12 idle bits.
//
// Plusargs:
//   +trace   one frame, printing every sample point of the core
//            (+frame=1: the long-gap frame; +pos=P +d=D: edge at wire bit P
//            moved D clocks, negative is early; +ppm=N: transmitter bit time
//            longer by N parts per million, negative is a faster transmitter)
//   +sweep   the sweeps below, one RESULT line each
`timescale 1ns/1ps
`ifndef PTS
`define PTS 29
`endif
`ifndef PBS1
`define PBS1 4
`endif
`ifndef PBS2
`define PBS2 6
`endif

module tb;
  localparam real TCLK = 100.0;
  localparam integer NBT = `PTS + `PBS1 + `PBS2 + 1;

  reg clk = 0;
  always #(TCLK / 2) clk = ~clk;
  reg rstn = 0;
  reg txd = 1;
  wire can_tx, rx_valid, rx_last, rx_ide, tx_ready;
  wire [7:0] rx_data;
  wire [28:0] rx_id;
  wire bus = txd & can_tx;

  can_top #(.default_c_PTS(`PTS), .default_c_PBS1(`PBS1), .default_c_PBS2(`PBS2)) dut (
    .rstn(rstn), .clk(clk), .can_rx(bus), .can_tx(can_tx),
    .tx_valid(1'b0), .tx_ready(tx_ready), .tx_data(32'b0),
    .rx_valid(rx_valid), .rx_last(rx_last), .rx_data(rx_data), .rx_id(rx_id), .rx_ide(rx_ide)
  );

  // ---- the frame, from the specification ----
  reg wbit [0:199];
  integer nbits, ack_pos;
  reg [7:0] exp_data [0:7];
  integer exp_n;
  task build(input integer which);
    reg raw [0:127];
    integer nraw, i, run;
    reg last, nxt;
    reg [14:0] crc;
    reg [10:0] id;
    reg [3:0] dlc;
    reg [63:0] data;
    begin
      // Frame 0 is the scorecard's: identifier 0x123, data 01 02 03.
      // Frame 1 has the longest gap CAN allows between recessive-to-dominant
      // edges: 0 0000 [stuff 1] 1111 [stuff 0], ten bit times.
      id = 11'h123;
      if (which == 0) begin dlc = 4'd3; data = 64'h010203 << 40; end
      else begin dlc = 4'd2; data = 64'h83c0 << 48; end
      exp_n = dlc;
      for (i = 0; i < 8; i = i + 1) exp_data[i] = data[63 - 8 * i -: 8];
      nraw = 0;
      raw[nraw] = 0; nraw = nraw + 1;                                    // SOF
      for (i = 10; i >= 0; i = i - 1) begin raw[nraw] = id[i]; nraw = nraw + 1; end
      raw[nraw] = 0; nraw = nraw + 1;                                    // RTR
      raw[nraw] = 0; nraw = nraw + 1;                                    // IDE
      raw[nraw] = 0; nraw = nraw + 1;                                    // r0
      for (i = 3; i >= 0; i = i - 1) begin raw[nraw] = dlc[i]; nraw = nraw + 1; end
      for (i = 63; i > 63 - 8 * dlc; i = i - 1) begin raw[nraw] = data[i]; nraw = nraw + 1; end
      crc = 0;
      for (i = 0; i < nraw; i = i + 1) begin
        nxt = raw[i] ^ crc[14];
        crc = {crc[13:0], 1'b0};
        if (nxt) crc = crc ^ 15'h4599;
      end
      for (i = 14; i >= 0; i = i - 1) begin raw[nraw] = crc[i]; nraw = nraw + 1; end
      nbits = 0; run = 0; last = 1'bx;
      for (i = 0; i < nraw; i = i + 1) begin
        wbit[nbits] = raw[i]; nbits = nbits + 1;
        if (raw[i] === last) run = run + 1; else begin run = 1; last = raw[i]; end
        if (run == 5) begin
          wbit[nbits] = ~last; nbits = nbits + 1; last = ~last; run = 1;
        end
      end
      wbit[nbits] = 1; nbits = nbits + 1;                                // CRC delimiter
      ack_pos = nbits; wbit[nbits] = 1; nbits = nbits + 1;               // ACK slot
      wbit[nbits] = 1; nbits = nbits + 1;                                // ACK delimiter
      for (i = 0; i < 7; i = i + 1) begin wbit[nbits] = 1; nbits = nbits + 1; end  // EOF
    end
  endtask

  function falling(input integer p);
    falling = wbit[p] == 0 && (p == 0 || wbit[p - 1] == 1);
  endfunction
  function rising(input integer p);
    rising = p > 0 && wbit[p] == 1 && wbit[p - 1] == 0;
  endfunction

  // ---- transmitter ----
  real t0, tbit_ns, move_ns;
  integer move_pos;
  task send;
    integer i;
    real t;
    begin
      t0 = $realtime;
      for (i = 0; i < nbits; i = i + 1) begin
        t = t0 + i * tbit_ns + ((i == move_pos) ? move_ns : 0.0);
        if (t > $realtime) #(t - $realtime);
        txd = wbit[i];
      end
      #(tbit_ns);
      txd = 1;
    end
  endtask

  // ---- what the core delivers ----
  integer got_n;
  reg [7:0] got [0:15];
  reg [10:0] got_id;
  reg got_last, acked, tracing;
  always @(posedge clk) if (rx_valid) begin
    if (got_n < 16) got[got_n] = rx_data;
    got_id = rx_id[10:0];
    got_n = got_n + 1;
    if (rx_last) got_last = 1;
  end
  always @(negedge can_tx) acked = 1;

  // ---- sample points ----
  // At the clock where stat is PBS1 and cnt is 1, the core takes rbit from
  // rx_buf, which holds can_rx from the clock before.
  integer nsample;
  real ts;
  always @(posedge clk) if (tracing && dut.u_can_level_packet.u_can_level_bit.stat == 2'd1
                            && dut.u_can_level_packet.u_can_level_bit.cnt == 17'd1) begin
    ts = $realtime - TCLK - t0;
    if (ts >= 0 && nsample < nbits) begin
      $display("SAMPLE %0d at %0.1f clocks from SOF = wire bit %0d + %0.0f%%, line %b, wire bit %0d is %b%s",
               nsample, ts / TCLK, $rtoi(ts / tbit_ns), 100.0 * (ts / tbit_ns - $rtoi(ts / tbit_ns)),
               dut.u_can_level_packet.u_can_level_bit.rx_buf, nsample, wbit[nsample],
               $rtoi(ts / tbit_ns) != nsample ? "  <-- not this bit" : "");
      nsample = nsample + 1;
    end
  end

  task frame(input real df, input real phase_ns, input integer pos, input real d_clocks, output ok);
    integer i;
    begin
      rstn = 0; txd = 1;
      #(10 * TCLK);
      rstn = 1;
      #(12 * NBT * TCLK + phase_ns);
      got_n = 0; got_last = 0; acked = 0; got_id = 0; nsample = 0;
      tbit_ns = NBT * TCLK * (1.0 + df);
      move_pos = pos; move_ns = d_clocks * TCLK;
      send;
      #(20 * NBT * TCLK);
      ok = got_n == exp_n && got_last && got_id == 11'h123 && acked;
      for (i = 0; i < exp_n && i < 16; i = i + 1) if (got[i] != exp_data[i]) ok = 0;
    end
  endtask

  // ---- sweeps ----
  real phases [0:3];
  integer p, d, k, n_fall, worst, best, any_fail, ok_all, ok_count, j;
  reg ok;
  real df;
  integer loss [0:199];
  initial begin
    phases[0] = 0.0; phases[1] = 25.0; phases[2] = 50.0; phases[3] = 75.0;
    tracing = 0;
    $display("CONFIG PTS=%0d PBS1=%0d PBS2=%0d, %0d clocks a bit, sample point %0d clocks after the bit's sync clock",
             `PTS, `PBS1, `PBS2, NBT, `PTS + 1);
    for (j = 1; j >= 0; j = j - 1) begin
      build(j);
      $write("FRAME %0d: %0d bits, ACK slot at %0d, falling edges at", j, nbits, ack_pos);
      worst = 0; best = 0;
      for (p = 0; p < ack_pos; p = p + 1) if (falling(p)) begin
        $write(" %0d", p);
        if (p - best > worst) worst = p - best;
        best = p;
      end
      $display(", longest gap %0d bits", worst);
    end
    // build(0) is now in place
    if ($test$plusargs("trace")) begin
      if ($value$plusargs("frame=%d", j) && j == 1) build(1);
      if (!$value$plusargs("pos=%d", p)) p = -1;
      if (!$value$plusargs("d=%d", d)) d = 0;
      if (!$value$plusargs("ppm=%d", k)) k = 0;
      tracing = 1;
      frame(k * 1.0e-6, 0.0, p, d, ok);
      $display("TRACE ppm=%0d pos=%0d d=%0d: delivered %0d bytes, id %h, acked %0d: %s",
               k, p, d, got_n, got_id, acked, ok ? "PASS" : "LOST");
      $finish;
    end

    // A. both clean frames, four phases of the transmitter against the core clock
    for (j = 1; j >= 0; j = j - 1) begin
      build(j);
      ok_all = 1;
      for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], -1, 0, ok); ok_all = ok_all & ok; end
      $display("RESULT frame %0d clean: %s", j, ok_all ? "PASS" : "FAIL");
    end
    // B to D use frame 0, the scorecard's frame.

    // B. one falling edge late by d clocks, the rest on time
    worst = 99; n_fall = 0;
    for (p = 0; p < ack_pos; p = p + 1) if (falling(p)) begin
      n_fall = n_fall + 1;
      loss[p] = 99;
      for (d = 1; d < NBT && loss[p] == 99; d = d + 1) begin
        any_fail = 0;
        for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], p, d, ok); if (!ok) any_fail = 1; end
        if (any_fail) loss[p] = d;
      end
      $display("LATE_FALL pos %0d: first loss at %0d clocks", p, loss[p]);
      if (loss[p] < worst) worst = loss[p];
      if (loss[p] > best || n_fall == 1) best = loss[p];
    end
    $display("RESULT late falling edge: %0d edges before the ACK slot, smallest losing delay %0d clocks (%0d%% of a bit), largest %0d",
             n_fall, worst, 100 * worst / NBT, best);

    // C. one rising edge late by d clocks
    worst = 99;
    for (p = 0; p < ack_pos; p = p + 1) if (rising(p)) begin
      loss[p] = 99;
      for (d = 1; d < NBT && loss[p] == 99; d = d + 1) begin
        any_fail = 0;
        for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], p, d, ok); if (!ok) any_fail = 1; end
        if (any_fail) loss[p] = d;
      end
      if (loss[p] < worst) worst = loss[p];
    end
    $display("RESULT late rising edge: smallest losing delay %0d clocks", worst);

    // D. one falling edge early by d clocks (not SOF)
    worst = 99;
    for (p = 1; p < ack_pos; p = p + 1) if (falling(p)) begin
      loss[p] = 99;
      for (d = 1; d < NBT && loss[p] == 99; d = d + 1) begin
        any_fail = 0;
        for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], p, -d, ok); if (!ok) any_fail = 1; end
        if (any_fail) loss[p] = d;
      end
      if (loss[p] < worst) worst = loss[p];
    end
    $display("RESULT early falling edge: smallest losing advance %0d clocks", worst);

    // E. transmitter clock offset, no other fault, on both frames
    for (k = 1; k >= 0; k = k - 1) begin : tol
      real hi;
      reg still;
      integer q;
      build(k);
      hi = -1; still = 1;
      for (j = 0; j <= 80 && still; j = j + 1) begin
        df = j * 0.0005;  // 0 to 4% in steps of 0.05%, both signs
        ok_all = 1;
        for (q = 0; q < 4; q = q + 1) begin
          frame(df, phases[q], -1, 0, ok); ok_all = ok_all & ok;
          frame(-df, phases[q], -1, 0, ok); ok_all = ok_all & ok;
        end
        if (ok_all) hi = df; else still = 0;
      end
      $display("RESULT frame %0d clock offset: every frame passes for |df| up to %0.2f%%, first loss at %0.2f%%",
               k, 100.0 * hi, 100.0 * (hi + 0.0005));
    end
    build(0);

    // F. a clock offset and one falling edge moved by s clocks, both signs
    begin : combo
      real offs [0:2];
      integer s, si, fails, runs;
      offs[0] = 0.0; offs[1] = 0.005; offs[2] = 0.0098;
      for (j = 0; j < 3; j = j + 1) begin
        for (s = 1; s <= 6; s = s + 1) begin
          fails = 0; runs = 0;
          for (p = 0; p < ack_pos; p = p + 1) if (falling(p)) begin
            for (k = 0; k < 4; k = k + 1) for (si = 0; si < 4; si = si + 1) begin
              if ((p > 0 || si < 2) && (j > 0 || si % 2 == 0)) begin
                frame(si % 2 ? -offs[j] : offs[j], phases[k], p, si < 2 ? s : -s, ok);
                runs = runs + 1;
                if (!ok) fails = fails + 1;
              end
            end
          end
          $display("RESULT offset %0.2f%% with one falling edge moved %0d clocks: %0d of %0d frames lost",
                   100.0 * offs[j], s, fails, runs);
        end
      end
    end
    $finish;
  end
endmodule
