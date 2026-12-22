// Reviewer's own testbench for the vendored, unmodified rxuart.v.
// Written independently of test/third_party/wbuart32/repro/.
//
// The line is driven with nonblocking assignments on the falling clock edge,
// so the core never samples it in the same delta as it changes. Outputs are
// sampled 1 ns after each rising edge (after the core's registers update),
// so each printed line is what a consumer clocked on i_clk sees in that
// cycle. Every o_wr and every change of the three flags is printed with the
// clock count since the line's last edge.
//
// Each case: 20 idle bits, then a list of characters back to back, then
// 30 idle bits, then two clean characters (to show recovery and that no flag
// leaks into the next frame), then 30 idle bits.
`timescale 1ns/1ps
`default_nettype none
module tb_review_rxuart;
  localparam integer BIT = 100;
  reg clk = 0, reset = 1, line = 1;
  reg [30:0] setup;
  wire wr, brk, perr, ferr, ck;
  wire [7:0] data;
  always #50 clk = ~clk;

  rxuart #(.INITIAL_SETUP(31'h4D000064)) dut (
    .i_clk(clk), .i_reset(reset), .i_setup(setup), .i_uart_rx(line),
    .o_wr(wr), .o_data(data), .o_break(brk),
    .o_parity_err(perr), .o_frame_err(ferr), .o_ck_uart(ck));

  integer cyc = 0, edge_at = 0, nwr = 0, nwr_flag = 0, nrise = 0;
  reg pl = 1, pp = 0, pf = 0, pb = 0;
  always @(posedge clk) begin
    cyc <= cyc + 1;
    #1;
    if (line != pl) begin edge_at = cyc; pl = line; end
    if (!reset) begin
      if (wr) begin
        nwr = nwr + 1;
        nwr_flag = nwr_flag + (perr | ferr | brk);
        $display("  o_wr  data=%02h perr=%0d ferr=%0d brk=%0d  (%0d clocks after the line's last edge)",
                 data, perr, ferr, brk, cyc - edge_at);
      end
      if (perr != pp) $display("  perr -> %0d  wr=%0d", perr, wr);
      if (ferr != pf) $display("  ferr -> %0d  wr=%0d", ferr, wr);
      if (brk  != pb) $display("  brk  -> %0d", brk);
      nrise = nrise + ((perr & !pp) | (ferr & !pf) | (brk & !pb));
      pp = perr; pf = ferr; pb = brk;
    end
  end

  task hold(input integer nbits, input level);
    begin @(negedge clk) line <= level; repeat (nbits * BIT) @(negedge clk); end
  endtask

  // frame bits: start, 8 data LSB first, optional parity, stop bits.
  // flip: index of one bit to invert (-1 for none), 0 = start bit.
  // par: 0 none, 1 even, 2 odd.  stops: 1 or 2.
  task char(input [7:0] d, input integer par, input integer stops, input integer flip);
    integer i, n;
    reg [11:0] b;
    begin
      b[0] = 0;
      for (i = 0; i < 8; i = i + 1) b[i + 1] = d[i];
      n = 9;
      if (par == 1) begin b[n] = ^d; n = n + 1; end
      if (par == 2) begin b[n] = ~^d; n = n + 1; end
      for (i = 0; i < stops; i = i + 1) begin b[n] = 1; n = n + 1; end
      if (flip >= 0) b[flip] = ~b[flip];
      for (i = 0; i < n; i = i + 1) hold(1, b[i]);
    end
  endtask

  task start_case(input [8*40-1:0] label, input [30:0] s);
    begin
      $display("CASE %0s  i_setup=%08h", label, s);
      setup = s; reset = 1; line <= 1; repeat (4) @(negedge clk); reset = 0;
      nwr = 0; nwr_flag = 0; nrise = 0;
      hold(20, 1);
    end
  endtask

  task finish_case(input integer par, input integer stops);
    begin
      hold(30, 1);
      $display("  -- two clean characters after recovery:");
      char(8'h12, par, stops, -1); char(8'h34, par, stops, -1);
      hold(30, 1);
      $display("  END o_wr=%0d, o_wr with a flag=%0d, flag rises=%0d", nwr, nwr_flag, nrise);
    end
  endtask

  localparam [30:0] E2 = 31'h4D000064, O2 = 31'h4C000064, N1 = 31'h40000064,
                    E1 = 31'h45000064, N2 = 31'h48000064;
  initial begin
    setup = E2;
    // 1. Parity polarity of our configuration: even parity, T = i_setup[24] = 1.
    start_case("8E2 polarity: even-parity chars", E2);
    char(8'h00, 1, 2, -1); char(8'h01, 1, 2, -1); char(8'hA5, 1, 2, -1); char(8'hFF, 1, 2, -1);
    finish_case(1, 2);
    start_case("8E2 polarity: odd-parity chars into E2", E2);
    char(8'h00, 2, 2, -1); char(8'h01, 2, 2, -1);
    finish_case(1, 2);
    start_case("8O2 (bit 24 = 0) with odd-parity chars", O2);
    char(8'h00, 2, 2, -1); char(8'h01, 2, 2, -1);
    finish_case(2, 2);
    // 2. 8E2 faults on the middle of three back-to-back characters (0x5C).
    start_case("8E2 data bit 3 flipped", E2);
    char(8'hA1, 1, 2, -1); char(8'h5C, 1, 2, 4); char(8'h3E, 1, 2, -1);
    finish_case(1, 2);
    start_case("8E2 parity bit flipped", E2);
    char(8'hA1, 1, 2, -1); char(8'h5C, 1, 2, 9); char(8'h3E, 1, 2, -1);
    finish_case(1, 2);
    start_case("8E2 first stop low", E2);
    char(8'hA1, 1, 2, -1); char(8'h5C, 1, 2, 10); char(8'h3E, 1, 2, -1);
    finish_case(1, 2);
    start_case("8E2 second stop low", E2);
    char(8'hA1, 1, 2, -1); char(8'h5C, 1, 2, 11); char(8'h3E, 1, 2, -1);
    finish_case(1, 2);
    start_case("8E2 parity wrong and first stop low", E2);
    char(8'hA1, 1, 2, -1);
    begin : both
      reg [7:0] d; integer i;
      d = 8'h5C;
      hold(1, 0); for (i = 0; i < 8; i = i + 1) hold(1, d[i]);
      hold(1, ~^d); hold(1, 0); hold(1, 1);
    end
    char(8'h3E, 1, 2, -1);
    finish_case(1, 2);
    start_case("8E2 first stop low, last character", E2);
    char(8'hA1, 1, 2, -1); char(8'h5C, 1, 2, 10);
    finish_case(1, 2);
    // 3. One stop bit.
    start_case("8N1 stop low", N1);
    char(8'hA1, 0, 1, -1); char(8'h5C, 0, 1, 9); char(8'h3E, 0, 1, -1);
    finish_case(0, 1);
    start_case("8E1 parity bit flipped", E1);
    char(8'hA1, 1, 1, -1); char(8'h5C, 1, 1, 9); char(8'h3E, 1, 1, -1);
    finish_case(1, 1);
    start_case("8E1 stop low", E1);
    char(8'hA1, 1, 1, -1); char(8'h5C, 1, 1, 10); char(8'h3E, 1, 1, -1);
    finish_case(1, 1);
    // 4. Two stop bits, no parity: second stop low.
    start_case("8N2 second stop low", N2);
    char(8'hA1, 0, 2, -1); char(8'h5C, 0, 2, 10); char(8'h3E, 0, 2, -1);
    finish_case(0, 2);
    $finish;
  end
endmodule
