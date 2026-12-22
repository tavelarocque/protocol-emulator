// The author's bus wrapper, wbuart.v, unmodified, around the same rxuart.v:
// what software reading the RXDATA register sees. Same frames as
// tb_rxuart.v. A Wishbone master reads RXDATA (address 2) every POLL
// clocks; each read returns {E, B, F, P, S, RWORD} in bits 12 to 0, where
// S (bit 8) is clear when RWORD holds a received byte (doc/src/spec.tex).
//
//   compile with -DE1 for 8E1, otherwise 8E2
//   +case=NAME  clean, parity (bad parity bit), stop1, stop2 (that stop low)
//   +poll=N     clocks between reads (default 1)
`timescale 1ns/1ps
`default_nettype none
module tb_wbuart;
  localparam BIT = 100;
`ifdef E1
  localparam [30:0] SETUP = 31'h45000064;
  localparam STOPS = 1;
`else
  localparam [30:0] SETUP = 31'h4D000064;
  localparam STOPS = 2;
`endif
  reg clk = 0, reset = 1, rx = 1;
  reg stb = 0;
  wire stall, ack, tx, rts, rx_int, tx_int, rxf_int, txf_int;
  wire [31:0] rdata;
  always #50 clk = !clk;

  wbuart #(.INITIAL_SETUP(SETUP), .HARDWARE_FLOW_CONTROL_PRESENT(1'b0)) dut (
    .i_clk(clk), .i_reset(reset),
    .i_wb_cyc(1'b1), .i_wb_stb(stb), .i_wb_we(1'b0), .i_wb_addr(2'b10),
    .i_wb_data(32'h0), .i_wb_sel(4'hf),
    .o_wb_stall(stall), .o_wb_ack(ack), .o_wb_data(rdata),
    .i_uart_rx(rx), .o_uart_tx(tx), .i_cts_n(1'b0), .o_rts_n(rts),
    .o_uart_rx_int(rx_int), .o_uart_tx_int(tx_int),
    .o_uart_rxfifo_int(rxf_int), .o_uart_txfifo_int(txf_int)
  );

  integer t0 = 0, now = 0, poll = 1, count = 0, preads = 0, freads = 0;
  reg [1:0] last = 0;
  reg [8*8-1:0] name;
  always @(posedge clk) now <= now + 1;
  // The reader: one strobe every POLL clocks.
  always @(posedge clk)
    if (reset) begin stb <= 0; count <= 0; end
    else begin
      count <= count + 1 == poll ? 0 : count + 1;
      stb <= count == 0;
    end
  // Print each byte read, and each change of P or F between reads.
  always @(posedge clk) if (ack && t0) begin
    if (!rdata[8])
      $display("BYTE t=%0d data=%02x P=%0d F=%0d B=%0d", now - t0, rdata[7:0], rdata[9], rdata[10], rdata[11]);
    else if (rdata[10:9] != last)
      $display("FLAGS t=%0d (no byte) P=%0d F=%0d", now - t0, rdata[9], rdata[10]);
    last = rdata[10:9];
    preads = preads + rdata[9];
    freads = freads + rdata[10];
  end

  task bits(input integer n, input level);
    begin rx = level; repeat (n * BIT) @(posedge clk); end
  endtask

  task char(input [7:0] d, input integer bad);
    integer i;
    begin
      bits(1, 0);
      for (i = 0; i < 8; i = i + 1) bits(1, d[i]);
      bits(1, ^d ^ (bad == 1));
      bits(1, !(bad == 2));
      if (STOPS == 2) bits(1, !(bad == 3));
    end
  endtask

  integer bad;
  initial begin
    if (!$value$plusargs("case=%s", name)) name = "clean";
    if (!$value$plusargs("poll=%d", poll)) poll = 1;
    bad = name == "parity" ? 1 : name == "stop1" ? 2 : name == "stop2" ? 3 : 0;
    repeat (5) @(posedge clk);
    reset = 0;
    bits(20, 1);
    $display("CASE %0s setup=%08x poll=%0d", name, SETUP, poll);
    t0 = now;
    char(8'h3A, 0);
    char(8'hC5, bad);
    char(8'h5A, 0);
    bits(40, 1);
    $display("END reads with P set: %0d, with F set: %0d", preads, freads);
    $finish;
  end
endmodule
