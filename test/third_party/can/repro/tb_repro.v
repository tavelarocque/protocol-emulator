// Standalone reproduction of a receive-path defect in the OpenCores CAN
// controller (freecores/can 470f0e7, rtl/verilog/can_bsp.v).
//
// Nothing from the protocol emulator is used: no chip, no firmware, no
// injector. The testbench bit-bangs two CAN 2.0A data frames straight onto
// the controller's rx_i pin, computed here from the CAN specification
// (CRC-15, bit stuffing, ACK, EOF):
//
//   1. ID 0x123, DLC 8, data 11 22 33 44 55 66 77 88 with byte K replaced by
//      00 (K = +abort=K, default 1), and ONE wire bit inverted: the stuff bit
//      that follows five 0s inside data byte K. The receiver sees six equal
//      bits, flags a stuff error and discards the frame. Bytes 0..K-1 have
//      already been written to tmp_fifo[0..K-1].
//   2. ID 0x456, DLC 3, data A1 B2 C3, clean.
//
// The controller acknowledges frame 2 and stores it in its receive FIFO.
// The testbench then reads the receive buffer over the 8051 bus and prints
// what was stored. Compile with -DPATCHED against repro/can_bsp_patched.v to
// rerun with the one-line fix.
`timescale 1ns/10ps
`default_nettype none
module tb_repro;
  localparam CLK_NS = 10;          // 100 MHz system clock
  localparam BIT = 40;             // clocks per CAN bit: BRP=0 (tq = 2 clk), 1+14+5 tq
  localparam MAXBITS = 200;

  reg clk = 0;
  always #(CLK_NS/2) clk = ~clk;
  reg rst = 1;

  // 8051-style multiplexed bus (can_top default, CAN_WISHBONE_IF undefined).
  reg ale = 0, rd = 0, wr = 0;
  reg [7:0] port_in = 0;
  wire [7:0] port_io = rd ? 8'bz : port_in;

  // Open-drain bus: dominant (0) wins.
  reg tb_tx = 1;
  wire core_tx;
  wire bus = tb_tx & core_tx;

  can_top dut (
    .clk_i(clk), .rst_i(rst), .ale_i(ale), .rd_i(rd), .wr_i(wr),
    .cs_can_i(1'b1), .port_0_io(port_io), .rx_i(bus), .tx_o(core_tx),
    .bus_off_on(), .irq_on(), .clkout_o()
  );

  // ---------------------------------------------------------------------
  // 8051 register access, as in can_top's non-Wishbone interface.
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

  // ---------------------------------------------------------------------
  // Frame construction from the CAN 2.0A specification.
  reg raw [0:MAXBITS-1];     // unstuffed SOF..CRC
  integer nraw;
  reg wire_bits [0:MAXBITS-1]; // stuffed SOF..CRC, then CRC delim, ACK, ACK delim, EOF
  reg is_stuff [0:MAXBITS-1];
  integer data_start [0:MAXBITS-1]; // raw index of each wire bit (-1 for stuff bits)
  integer nwire, nstuffed;

  task push_raw(input b); begin raw[nraw] = b; nraw = nraw + 1; end endtask

  task build(input [10:0] id, input [3:0] dlc, input [63:0] data);
    integer i, j, run;
    reg [14:0] crc;
    reg nxt, last;
    begin
      nraw = 0;
      push_raw(0);                                   // SOF
      for (i = 10; i >= 0; i = i - 1) push_raw(id[i]);
      push_raw(0); push_raw(0); push_raw(0);         // RTR, IDE, r0
      for (i = 3; i >= 0; i = i - 1) push_raw(dlc[i]);
      for (j = 0; j < dlc; j = j + 1)
        for (i = 7; i >= 0; i = i - 1) push_raw(data[63 - 8*j - (7 - i)]);
      crc = 0;                                       // CRC-15, poly 0x4599
      for (i = 0; i < nraw; i = i + 1) begin
        nxt = raw[i] ^ crc[14];
        crc = {crc[13:0], 1'b0};
        if (nxt) crc = crc ^ 15'h4599;
      end
      for (i = 14; i >= 0; i = i - 1) push_raw(crc[i]);
      // Bit stuffing over SOF..CRC: after five equal bits insert the complement.
      nwire = 0; run = 0; last = 1'bx;
      for (i = 0; i < nraw; i = i + 1) begin
        wire_bits[nwire] = raw[i]; is_stuff[nwire] = 0; data_start[nwire] = i;
        nwire = nwire + 1;
        if (raw[i] === last) run = run + 1; else begin run = 1; last = raw[i]; end
        if (run == 5) begin
          wire_bits[nwire] = ~last; is_stuff[nwire] = 1; data_start[nwire] = -1;
          nwire = nwire + 1;
          last = ~last; run = 1;
        end
      end
      nstuffed = nwire;
      wire_bits[nwire] = 1; nwire = nwire + 1;       // CRC delimiter
      wire_bits[nwire] = 1; nwire = nwire + 1;       // ACK slot (receiver drives 0)
      wire_bits[nwire] = 1; nwire = nwire + 1;       // ACK delimiter
      for (i = 0; i < 7; i = i + 1) begin wire_bits[nwire] = 1; nwire = nwire + 1; end
      for (i = nstuffed; i < nwire; i = i + 1) begin is_stuff[i] = 0; data_start[i] = -1; end
    end
  endtask

  // Transmit wire_bits, optionally inverting one wire bit. Behaves like a
  // compliant transmitter: if it reads back dominant while sending recessive
  // (outside the ACK slot) it sends a 6-bit error flag and releases the bus.
  // From wire bit `quiet_from` on (if >= 0) the transmitter falls silent instead,
  // as if it had dropped off the bus.
  integer acked, tx_error_at;
  task send(input integer flip, input integer quiet_from);
    integer i;
    reg b, silent;
    begin
      acked = 0; tx_error_at = -1;
      for (i = 0; i < nwire && tx_error_at < 0; i = i + 1) begin
        silent = quiet_from >= 0 && i >= quiet_from;
        b = silent ? 1'b1 : wire_bits[i] ^ (i == flip);
        tb_tx = b;
        repeat (BIT/2) @(posedge clk);
        if (silent) ;
        else if (i == nstuffed + 1) acked = (bus == 0);
        else if (b == 1 && bus == 0) tx_error_at = i;
        repeat (BIT - BIT/2) @(posedge clk);
      end
      if (tx_error_at >= 0) begin
        tb_tx = 0; repeat (6*BIT) @(posedge clk);   // active error flag
      end
      tb_tx = 1;
    end
  endtask

  // Index of the first stuff bit inside data byte `byte_idx` (raw positions
  // 19 + 8*byte_idx .. +7 for a standard frame).
  function integer stuff_bit_in_byte(input integer byte_idx);
    integer i, lo, hi;
    begin
      stuff_bit_in_byte = -1;
      lo = 19 + 8*byte_idx; hi = lo + 7;
      for (i = 1; i < nstuffed && stuff_bit_in_byte < 0; i = i + 1)
        if (is_stuff[i] && data_start[i-1] >= lo && data_start[i-1] <= hi)
          stuff_bit_in_byte = i;
    end
  endfunction

  // ---------------------------------------------------------------------
  // Probe: every write into the temporary byte buffer.
  always @(posedge clk)
    if (dut.i_can_bsp.write_data_to_tmp_fifo)
      $display("  %t  tmp_fifo[%0d] <= %02h", $time,
               dut.i_can_bsp.byte_cnt, dut.i_can_bsp.tmp_data);

  // ---------------------------------------------------------------------
  reg [7:0] v, ir, ecc, rmc, info;
  reg [7:0] got [0:12];
  integer i, flip, n, fails, abort, quiet_from;
  reg [63:0] data1;
  reg [8*12-1:0] label;
  initial begin
    if (!$value$plusargs("abort=%d", abort)) abort = 1;
    quiet_from = -1;
    if (!$test$plusargs("novcd")) begin
      $dumpfile(`VCD);
      $dumpvars(1, tb_repro);   // clk, rst, bus, tb_tx, core_tx, 8051 bus
      $dumpvars(0, dut.i_can_bsp.sample_point, dut.i_can_bsp.sampled_bit,
                dut.i_can_bsp.bit_de_stuff, dut.i_can_bsp.rx_data, dut.i_can_bsp.rx_crc,
                dut.i_can_bsp.go_error_frame, dut.i_can_bsp.go_rx_crc_lim,
                dut.i_can_bsp.stuff_err, dut.i_can_bsp.tmp_data,
                dut.i_can_bsp.write_data_to_tmp_fifo, dut.i_can_bsp.byte_cnt,
                dut.i_can_bsp.data_cnt, dut.i_can_bsp.wr_fifo, dut.i_can_bsp.data_for_fifo);
      for (i = 0; i < 8; i = i + 1) $dumpvars(0, dut.i_can_bsp.tmp_fifo[i]);
    end
    fails = 0;
    $timeformat(-9, 0, " ns", 9);
`ifdef PATCHED
    $display("=== can_bsp_patched.v (byte_cnt also cleared on go_error_frame) ===");
`else
    $display("=== vendored can_bsp.v, unmodified (freecores/can 470f0e7) ===");
`endif
    repeat (5) @(posedge clk); rst = 0; repeat (5) @(posedge clk);

    // PeliCAN mode, single open acceptance filter, RX + bus-error interrupts,
    // BTR0 = 0 (BRP 0), BTR1 = 0x4d (TSEG1 14 tq, TSEG2 5 tq, single sample).
    reg_write(31, 8'h80);   // clock divider: extended (PeliCAN) mode
    reg_write(0, 8'h09);    // mode: reset, single filter
    reg_write(4, 8'h81);    // IER: BEIE | RIE
    reg_write(6, 8'h00);    // BTR0
    reg_write(7, 8'h4d);    // BTR1
    for (i = 16; i < 20; i = i + 1) reg_write(i, 8'h00);  // acceptance code
    for (i = 20; i < 24; i = i + 1) reg_write(i, 8'hff);  // acceptance mask: all
    reg_write(0, 8'h08);    // leave reset mode
    reg_read(0, v);
    if (v !== 8'h08) begin $display("FAIL: mode register %02h", v); $finish; end
    tb_tx = 1; repeat (20*BIT) @(posedge clk);   // 11 recessive bits for bus integration

    if ($test$plusargs("crc")) begin
      // Frame 1: DLC 4, all four data bytes sent, then the transmitter falls
      // silent at the first bit of the CRC sequence.
      data1 = 64'h1122334400000000;
      build(11'h123, 4'd4, data1);
      for (i = 0; i < nstuffed && quiet_from < 0; i = i + 1)
        if (data_start[i] == 19 + 8*4) quiet_from = i;
      $sformat(label, "crc");
      $display("frame 1: ID 123, DLC 4, data 11 22 33 44; transmitter silent from wire bit %0d (first CRC bit)",
               quiet_from);
      send(-1, quiet_from);
    end else begin
      // Frame 1: damaged inside data byte `abort`.
      data1 = 64'h1122334455667788;
      data1[63 - 8*abort -: 8] = 8'h00;
      build(11'h123, 4'd8, data1);
      flip = stuff_bit_in_byte(abort);
      if (flip < 0) begin $display("FAIL: no stuff bit in data byte %0d", abort); $finish; end
      $sformat(label, "abort=%0d", abort);
      $display("frame 1: ID 123, DLC 8, data %016h; wire bit %0d (stuff bit in data byte %0d) inverted",
               data1, flip, abort);
      send(flip, -1);
      $display("  transmitter saw the receiver's error flag at wire bit %0d", tx_error_at);
    end
    repeat (30*BIT) @(posedge clk);   // error delimiter + intermission + idle
    reg_read(3, ir); reg_read(12, ecc); reg_read(29, rmc);
    $display("  after frame 1: IR=%02h ECC=%02h RMC=%0d byte_cnt=%0d", ir, ecc, rmc,
             dut.i_can_bsp.byte_cnt);
    if (!(ir & 8'h80)) begin $display("FAIL: no bus error reported"); fails = fails + 1; end
    if ((ecc & 8'hc0) != 8'h80) begin $display("FAIL: error code is not a stuff error"); fails = fails + 1; end
    if (rmc != 0) begin $display("FAIL: damaged frame was stored"); fails = fails + 1; end

    // Frame 2: clean.
    build(11'h456, 4'd3, {8'ha1, 8'hb2, 8'hc3, 40'h0});
    $display("frame 2: ID 456, DLC 3, data A1 B2 C3, clean");
    send(-1, -1);
    $display("  acknowledged by the controller: %0s", acked ? "yes" : "NO");
    if (!acked || tx_error_at >= 0) begin $display("FAIL: clean frame not accepted"); fails = fails + 1; end
    repeat (20*BIT) @(posedge clk);
    reg_read(3, ir); reg_read(29, rmc);
    $display("  after frame 2: IR=%02h RMC=%0d byte_cnt=%0d", ir, rmc, dut.i_can_bsp.byte_cnt);
    if (rmc != 1) begin $display("FAIL: expected exactly one stored message"); fails = fails + 1; end

    // Read the receive buffer (extended mode, standard frame: 16 = info,
    // 17-18 = ID, 19.. = data).
    reg_read(16, info);
    n = info & 8'h0f;
    for (i = 0; i < 2 + n; i = i + 1) reg_read(17 + i, got[i]);
    $display("  stored: info=%02h ID=%03h data=%02h %02h %02h", info,
             {got[0], got[1][7:5]}, got[2], got[3], got[4]);
    reg_write(1, 8'h04);   // release receive buffer

    if (info !== 8'h03 || {got[0], got[1][7:5]} !== 11'h456)
      begin $display("FAIL: header wrong"); fails = fails + 1; end
    if ({got[2], got[3], got[4]} === 24'ha1b2c3)
      $display("RESULT %0s: stored A1 B2 C3, matches the wire", label);
    else
      $display("RESULT %0s: stored %02h %02h %02h, wire carried A1 B2 C3", label,
               got[2], got[3], got[4]);
    if (fails) $display("SETUP FAILURES: %0d", fails);
    $finish;
  end

  initial begin #20_000_000 $display("TIMEOUT"); $finish; end
endmodule
`default_nettype wire  // the vendored core relies on implicit nets
