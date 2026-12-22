// The same frames and faults as tb_timing.v, given to a receiver that
// resynchronises as the CAN specification describes: round 1's OpenCores
// controller (../../can/, unmodified), at the same bit time and sample point
// as the FPGA-CAN settings. 10 MHz clock, BRP 0 (one time quantum is two
// clocks), TSEG1 14 tq and TSEG2 5 tq (1 + 14 + 5 = 20 tq = 40 clocks,
// sample point after 15 tq = 30 clocks, 75%), SJW = `SJW tq (default 4, the
// largest CAN 2.0 allows). No chip, no firmware, no injector.
//
// Plusargs: +tol=J sweeps the transmitter clock offset on frame J (0 or 1).
// +late=P sweeps the falling edge at wire bit P of frame 0 late
// by 1 to 39 clocks, printing the delays that lose the frame.
//
// A frame passes if the controller stores identifier 0x123 with the right
// data and drives the ACK. Every run resets and reconfigures the controller.
`timescale 1ns/1ps
`ifndef SJW
`define SJW 4
`endif

module tb;
  localparam real TCLK = 100.0;
  localparam integer NBT = 40;

  reg clk = 0;
  always #(TCLK / 2) clk = ~clk;
  reg rst = 1;
  reg ale = 0, rd = 0, wr = 0;
  reg [7:0] port_in = 0;
  wire [7:0] port_io = rd ? 8'bz : port_in;
  reg txd = 1;
  wire core_tx;
  wire bus = txd & core_tx;

  can_top dut (
    .clk_i(clk), .rst_i(rst), .ale_i(ale), .rd_i(rd), .wr_i(wr),
    .cs_can_i(1'b1), .port_0_io(port_io), .rx_i(bus), .tx_o(core_tx),
    .bus_off_on(), .irq_on(), .clkout_o()
  );

  task reg_write(input [7:0] a, input [7:0] v);
    begin
      @(negedge clk) port_in = a; ale = 1;
      @(negedge clk) ale = 0; port_in = v; wr = 1;
      @(negedge clk) wr = 0;
    end
  endtask
  task reg_read(input [7:0] a, output [7:0] v);
    begin
      @(negedge clk) port_in = a; ale = 1;
      @(negedge clk) ale = 0; rd = 1;
      @(negedge clk) v = port_io; rd = 0;
    end
  endtask

  // ---- the frames, as in tb_timing.v ----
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
      id = 11'h123;
      if (which == 0) begin dlc = 4'd3; data = 64'h010203 << 40; end
      else begin dlc = 4'd2; data = 64'h83c0 << 48; end
      exp_n = dlc;
      for (i = 0; i < 8; i = i + 1) exp_data[i] = data[63 - 8 * i -: 8];
      nraw = 0;
      raw[nraw] = 0; nraw = nraw + 1;
      for (i = 10; i >= 0; i = i - 1) begin raw[nraw] = id[i]; nraw = nraw + 1; end
      raw[nraw] = 0; nraw = nraw + 1;
      raw[nraw] = 0; nraw = nraw + 1;
      raw[nraw] = 0; nraw = nraw + 1;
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
      wbit[nbits] = 1; nbits = nbits + 1;
      ack_pos = nbits; wbit[nbits] = 1; nbits = nbits + 1;
      wbit[nbits] = 1; nbits = nbits + 1;
      for (i = 0; i < 7; i = i + 1) begin wbit[nbits] = 1; nbits = nbits + 1; end
    end
  endtask
  function falling(input integer p);
    falling = wbit[p] == 0 && (p == 0 || wbit[p - 1] == 1);
  endfunction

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

  reg acked;
  real ack_lo, ack_hi;
  always @(negedge core_tx)
    if ($realtime >= ack_lo && $realtime < ack_hi) acked = 1;

  task frame(input real df, input real phase_ns, input integer pos, input real d_clocks, output ok);
    integer i;
    reg [7:0] v, ir, rmc, info, id1, id2;
    begin
      rst = 1; txd = 1;
      #(10 * TCLK);
      rst = 0;
      #(10 * TCLK);
      reg_write(31, 8'h80);
      reg_write(0, 8'h09);
      reg_write(4, 8'h81);
      reg_write(6, ((`SJW - 1) << 6));
      reg_write(7, 8'h4d);
      for (i = 16; i < 20; i = i + 1) reg_write(i, 8'h00);
      for (i = 20; i < 24; i = i + 1) reg_write(i, 8'hff);
      reg_write(0, 8'h08);
      #(20 * NBT * TCLK + phase_ns);
      acked = 0;
      tbit_ns = NBT * TCLK * (1.0 + df);
      ack_lo = $realtime + (ack_pos - 1) * tbit_ns;
      ack_hi = $realtime + (ack_pos + 1) * tbit_ns;
      move_pos = pos; move_ns = d_clocks * TCLK;
      send;
      #(20 * NBT * TCLK);
      reg_read(29, rmc);
      ok = acked && rmc == 1;
      if (ok) begin
        reg_read(16, info); reg_read(17, id1); reg_read(18, id2);
        ok = info[3:0] == exp_n && {id1, id2[7:5]} == 11'h123;
        for (i = 0; i < exp_n; i = i + 1) begin
          reg_read(19 + i, v);
          if (v != exp_data[i]) ok = 0;
        end
      end
    end
  endtask

  real phases [0:3];
  integer p, d, k, j, worst, any_fail, ok_all, loss;
  reg ok;
  real df, hi;
  reg still;
  initial begin
    phases[0] = 0.0; phases[1] = 25.0; phases[2] = 50.0; phases[3] = 75.0;
    if ($value$plusargs("late=%d", p)) begin
      // One falling edge of frame 0, every delay from 1 to 39 clocks.
      build(0);
      loss = 99;
      for (d = 1; d < NBT; d = d + 1) begin
        any_fail = 0;
        for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], p, d, ok); if (!ok) any_fail = 1; end
        if (any_fail && loss == 99) loss = d;
        if (any_fail) $write(" %0d", d);
      end
      $display("");
      $display("RESULT SJW %0d tq, falling edge at %0d late: first loss at %0d clocks", `SJW, p, loss);
      $finish;
    end
    if ($value$plusargs("tol=%d", j)) begin
      // Transmitter clock offset, no other fault, on frame J.
      build(j);
      hi = -1; still = 1;
      for (k = 0; k <= 80 && still; k = k + 1) begin
        df = k * 0.0005;
        ok_all = 1;
        for (p = 0; p < 4; p = p + 1) begin
          frame(df, phases[p], -1, 0, ok); ok_all = ok_all & ok;
          frame(-df, phases[p], -1, 0, ok); ok_all = ok_all & ok;
        end
        if (ok_all) hi = df; else still = 0;
      end
      $display("RESULT SJW %0d tq, frame %0d clock offset: every frame passes for |df| up to %0.2f%%, first loss at %0.2f%%",
               `SJW, j, 100.0 * hi, 100.0 * (hi + 0.0005));
      $finish;
    end
    $display("CONFIG OpenCores CAN, BRP 0, TSEG1 14 tq, TSEG2 5 tq, SJW %0d tq (%0d clocks), 40 clocks a bit, sample point 30 clocks",
             `SJW, 2 * `SJW);
    for (j = 1; j >= 0; j = j - 1) begin
      build(j);
      ok_all = 1;
      for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], -1, 0, ok); ok_all = ok_all & ok; end
      $display("RESULT frame %0d clean: %s", j, ok_all ? "PASS" : "FAIL");
    end
    // The scorecard's hold: each falling edge of frame 0 late by 24 clocks.
    build(0);
    ok_all = 0; worst = 0;
    for (p = 0; p < ack_pos; p = p + 1) if (falling(p)) begin
      worst = worst + 1;
      any_fail = 0;
      for (k = 0; k < 4; k = k + 1) begin frame(0.0, phases[k], p, 24, ok); if (!ok) any_fail = 1; end
      if (!any_fail) ok_all = ok_all + 1;
      else $display("HOLD24 pos %0d: lost", p);
    end
    $display("RESULT falling edge late by 24 clocks: %0d of %0d positions pass", ok_all, worst);
    // The per-position sweep of late falling edges is the +late=P mode.
    $finish;
  end
endmodule
