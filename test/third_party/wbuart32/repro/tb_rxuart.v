// Standalone test of the vendored rxuart.v (unmodified), with no chip,
// firmware or injector. Frames are built here from the UART format: a low
// start bit, 8 data bits LSB first, an optional parity bit, one or two high
// stop bits, 100 clocks a bit. Each case sends three characters back to
// back, then 40 idle bit times, and prints every o_wr with the flags in
// that clock, and every rising edge of an error flag.
//
//   +case=NAME   one of the cases below
// Times are in clocks from the first start bit of the case.
`timescale 1ns/1ps
`default_nettype none
module tb_rxuart;
  localparam BIT = 100;
  // i_setup fields (rxuart.v header): [30] no flow control, [29:28] data
  // bits (00 = 8), [27] two stop bits, [26] parity, [25] fixed parity,
  // [24] even parity, [23:0] clocks per baud.
  localparam [30:0] S8E2 = 31'h4D000064, S8N1 = 31'h40000064, S8E1 = 31'h45000064;

  reg clk = 0, reset = 1, rx = 1;
  reg [30:0] setup;
  wire wr, brk, perr, ferr, ck;
  wire [7:0] data;
  always #50 clk = !clk;

  rxuart #(.INITIAL_SETUP(S8E2)) dut (
    .i_clk(clk), .i_reset(reset), .i_setup(setup), .i_uart_rx(rx),
    .o_wr(wr), .o_data(data), .o_break(brk),
    .o_parity_err(perr), .o_frame_err(ferr), .o_ck_uart(ck)
  );

  integer t0 = 0, now = 0, last_edge = 0;
  reg [8*12-1:0] name;
  reg pp = 0, pf = 0, pb = 0;
  always @(posedge clk) now <= now + 1;
  always @(rx) last_edge = now;
  // Sample the outputs between clock edges, as a consumer clocked on i_clk
  // would see them in that cycle.
  always @(negedge clk) if (!reset) begin
    if (wr) $display("WR t=%0d data=%02x perr=%0d ferr=%0d break=%0d since_last_edge=%0d",
                     now - t0, data, perr, ferr, brk, now - last_edge);
    if (perr && !pp) $display("FLAG parity t=%0d wr=%0d", now - t0, wr);
    if (ferr && !pf) $display("FLAG frame t=%0d wr=%0d", now - t0, wr);
    if (brk && !pb) $display("FLAG break t=%0d", now - t0);
    if (!perr && pp) $display("CLEAR parity t=%0d wr=%0d", now - t0, wr);
    {pp, pf, pb} <= {perr, ferr, brk};
  end

  task bits(input integer n, input level);
    begin rx = level; repeat (n * BIT) @(posedge clk); end
  endtask

  // One character. bad: 1 inverts the parity bit, 2 the first stop bit,
  // 3 the second stop bit.
  task char(input [7:0] d, input integer parity, input integer stops, input integer bad);
    integer i;
    begin
      bits(1, 0);
      for (i = 0; i < 8; i = i + 1) bits(1, d[i]);
      if (parity) bits(1, ^d ^ (bad == 1));  // even parity
      bits(1, !(bad == 2));
      if (stops == 2) bits(1, !(bad == 3));
    end
  endtask

  integer parity, stops, bad;
  initial begin
    if (!$value$plusargs("case=%s", name)) name = "e2_clean";
    case (name)
      "e2_clean":  begin setup = S8E2; parity = 1; stops = 2; bad = 0; end
      "e2_parity": begin setup = S8E2; parity = 1; stops = 2; bad = 1; end
      "e2_stop1":  begin setup = S8E2; parity = 1; stops = 2; bad = 2; end
      "e2_stop2":  begin setup = S8E2; parity = 1; stops = 2; bad = 3; end
      "n1_clean":  begin setup = S8N1; parity = 0; stops = 1; bad = 0; end
      "n1_stop":   begin setup = S8N1; parity = 0; stops = 1; bad = 2; end
      "e1_clean":  begin setup = S8E1; parity = 1; stops = 1; bad = 0; end
      "e1_parity": begin setup = S8E1; parity = 1; stops = 1; bad = 1; end
      default: begin $display("unknown case"); $finish; end
    endcase
    repeat (5) @(posedge clk);
    reset = 0;
    // More than the 16 idle bit times the receiver waits for after reset.
    bits(20, 1);
    $display("CASE %0s setup=%08x", name, setup);
    t0 = now;
    // The faulted character is the second one (0xC5, four ones: parity 0).
    char(8'h3A, parity, stops, 0);
    char(8'hC5, parity, stops, bad);
    char(8'h5A, parity, stops, 0);
    bits(40, 1);
    $display("END t=%0d", now - t0);
    $finish;
  end
endmodule
