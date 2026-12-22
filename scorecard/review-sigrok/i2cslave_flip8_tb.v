// Reviewer's repro for i2cSlave flip 8 (docs/review-scorecard-sigrok.md).
// The bench order for one point: the clean frame (write 00, 5A, A5: reg0 = 5A,
// reg1 = A5, register pointer left at 2), then the armed frame in the same
// simulation with no reset, where the flipped R/W bit makes the slave read
// while the chip still drives its data byte 00. The bench's recording rules
// are copied from scorecard/scorecard.v: bus bit = (sda === 0) ? 0 : 1,
// pull bit = (sdaOut === 0).
// Default: as the bench. -DDEFINED_READ: the first frame also writes reg2 and
// reg3, so the read hits myReg4 = 00, a defined value (control).
`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1, m_low = 0, scl = 1;
  tri1 sda;
  assign sda = m_low ? 1'b0 : 1'bz;
  wire [7:0] r0, r1, r2, r3;
  always #10.417 clk = ~clk;
  i2cSlave dut(.clk(clk), .rst(rst), .sda(sda), .scl(scl),
    .myReg0(r0), .myReg1(r1), .myReg2(r2), .myReg3(r3),
    .myReg4(8'h00), .myReg5(8'h00), .myReg6(8'h00), .myReg7(8'h00));
  integer phase = 0, byteno = 0;
  task half; #2500; endtask
  task start; begin m_low = 0; scl = 1; half; m_low = 1; half; scl = 0; half; end endtask
  task stop;  begin m_low = 1; half; scl = 1; half; m_low = 0; half; end endtask
  // send 8 bits MSB first, then a 9th clock with the master releasing SDA
  task sendbyte(input [7:0] b, input release_ack);
    integer i; begin
      for (i = 7; i >= 0; i = i - 1) begin
        m_low = !b[i]; half; scl = 1;
        #100 if (phase == 2) $display("armed byte %0d (%0s) bit %0d: master_low=%0d sdaOut=%b sda=%b bus_bit=%0d slave_low=%0d regAddr=%h reg2=%h",
               byteno, byteno == 0 ? "address 79" : "data", 7 - i, m_low, dut.sdaOut, sda, (sda === 1'b0) ? 0 : 1, (dut.sdaOut === 1'b0), dut.regAddr, r2);
        half; scl = 0; half;
      end
      if (phase == 2) byteno = byteno + 1;
      if (release_ack) m_low = 0;
      half; scl = 1;
      #100 if (phase >= 1) $display("  ack slot (phase %0d): sda=%b sdaOut=%b", phase, sda, dut.sdaOut);
      half; scl = 0; half;
    end endtask
  initial begin
    #500 rst = 0; #2000;
`ifdef DEFINED_READ
    phase = 1; start; sendbyte(8'h78,1); sendbyte(8'h00,1); sendbyte(8'h5a,1); sendbyte(8'ha5,1); sendbyte(8'h3c,1); sendbyte(8'hc3,1); stop;
`else
    phase = 1; start; sendbyte(8'h78,1); sendbyte(8'h00,1); sendbyte(8'h5a,1); sendbyte(8'ha5,1); stop;
`endif
    $display("after clean write: regAddr=%h reg0=%h reg1=%h reg2=%h", dut.regAddr, r0, r1, r2);
    #5000;
    // armed: R/W flipped to 1 on the wire, the master still sends 00 as its first data byte
    phase = 2; start; sendbyte(8'h79,1);
    sendbyte(8'h00,0);
    phase = 3; sendbyte(8'h5a,1); stop;
    $finish;
  end
endmodule
