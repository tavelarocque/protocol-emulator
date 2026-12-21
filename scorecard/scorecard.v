`timescale 1ns/1ps
`default_nettype none
module scorecard;
  reg clk, rst_n, ena;
  reg [7:0] ui_in, uio_in;
  reg [3:0] dev_mode;
  wire [7:0] uo_out, uio_out, uio_oe, inputs;
  tt_um_tavelarocque_protocol_emulator chip (
    .clk(clk), .rst_n(rst_n), .ena(ena), .ui_in(ui_in), .uo_out(uo_out),
    .uio_in(dev_mode == 15 ? uio_in : inputs), .uio_oe(uio_oe), .uio_out(uio_out)
  );

  // Observe both sides of the injector even when the pin is released.
  wire [7:0] logical = chip.u_protocol_emulator.pin_out;
  wire [7:0] pads = chip.u_protocol_emulator.inj_pads;
  wire [7:0] lines;
  reg [15:0] sample;

`ifdef CASE_can
  localparam PIN = 1;
  reg ale = 0, rd = 0, wr = 0;
  reg [7:0] port_in = 0;
  wire [7:0] port_io = rd ? 8'bz : port_in;
  wire tx;
  wire bus_level = (!uio_oe[1] || uio_out[1]) && tx;
  assign inputs = {7'h7f, bus_level};
  assign lines = {6'b0, tx, bus_level};
  can_top receiver (
    .clk_i(clk), .rst_i(!rst_n), .ale_i(ale), .rd_i(rd), .wr_i(wr),
    .cs_can_i(1'b1), .port_0_io(port_io), .rx_i(bus_level), .tx_o(tx)
  );
`elsif CASE_usb
  localparam PIN = 2;
  reg usb_clk = 0, usb_rst = 1;
  wire host_oe = (dev_mode == 7) && uio_oe[4] && !uio_out[4];
  // The real VO pad drives BOTH rails through a transceiver. Model the
  // preregistered single-rail fault separately (docs/scorecard.md, #1).
  wire host_dp = (!uio_out[3] && logical[2]) ^ (uio_out[2] ^ logical[2]);
  wire host_dm = !uio_out[3] && !logical[2];
  wire vp, vm, oe_n, dp_pullup, dev_dm_pullup;
  wire usb_dp = host_oe && !oe_n ? 1'bx : host_oe ? host_dp : !oe_n ? vp : dp_pullup;
  wire usb_dm = host_oe && !oe_n ? 1'bx : host_oe ? host_dm : !oe_n ? vm : dev_dm_pullup;
  assign inputs = {6'h3f, usb_dm, usb_dp};
  assign lines = {3'b0, uio_out[3], !oe_n, host_oe, usb_dm, usb_dp};
  usbDevice device (
    .clk(usb_clk), .rst(usb_rst), .usbSlaveVP_in(usb_dp), .usbSlaveVM_in(usb_dm),
    .usbSlaveVP_out(vp), .usbSlaveVM_out(vm), .usbSlaveOE_n(oe_n),
    .usbDPlusPullup(dp_pullup), .usbDMinusPullup(dev_dm_pullup), .vBusDetect(1'b1)
  );
  // Device clock domain. Capture every SIE receive status, packet PID
  // submitted to the transmitter, and EP0 FIFO write (including rejected data).
  reg [31:0] usb_event;
  always @(negedge usb_clk) begin
    usb_event <= 0;
    if (device.usbSlaveInst.RxDataOutWEn && device.usbSlaveInst.RxCtrlOut == 2)
      usb_event[8:0] <= {1'b1, device.usbSlaveInst.RxDataFromSIE};
    if (device.usbSlaveInst.SIEPortWEnFromSlave && device.usbSlaveInst.SIEPortCtrlInFromSlave == 2)
      usb_event[17:9] <= {1'b1, device.usbSlaveInst.SIEPortDataInFromSlave};
    if (device.usbSlaveInst.RxFifoEP0WEn)
      usb_event[26:18] <= {1'b1, device.usbSlaveInst.slaveRxFifoData};
  end
`elsif CASE_i2c
  localparam PIN = 0;
  wire scl_o, sda_o, addressed, valid, last;
  wire [7:0] data;
  wire scl = !uio_oe[1] && scl_o;
  wire sda = !uio_oe[0] && sda_o;
  assign inputs = {6'h3f, scl, sda};
  assign lines = {3'b0, addressed, scl_o, sda_o, scl, sda};
  i2c_slave receiver (
    .clk(clk), .rst(!rst_n), .enable(1'b1), .release_bus(1'b0),
    .device_address(7'h2a), .device_address_mask(7'h7f),
    .scl_i(scl), .scl_o(scl_o), .sda_i(sda), .sda_o(sda_o),
    .bus_addressed(addressed), .s_axis_data_tdata(8'b0),
    .s_axis_data_tvalid(1'b0), .s_axis_data_tlast(1'b0),
    .m_axis_data_tready(1'b1), .m_axis_data_tvalid(valid),
    .m_axis_data_tdata(data), .m_axis_data_tlast(last)
  );
  reg [9:0] rx_event;
  always @(negedge clk) rx_event <= valid ? {1'b1, last, data} : 10'b0;
`else
  localparam PIN = 0;
  wire serial = !uio_oe[0] || uio_out[0];
  assign inputs = 8'hff;
`ifdef CASE_uart
  wire frame_error, overrun, valid;
  wire [7:0] data;
  reg [15:0] prescale = 5;
  uart_rx #(.DATA_WIDTH(8)) receiver (
    .clk(clk), .rst(!rst_n), .prescale(prescale), .rxd(serial),
    .m_axis_tdata(data), .m_axis_tvalid(valid), .m_axis_tready(1'b1),
    .frame_error(frame_error), .overrun_error(overrun)
  );
  assign lines = {5'b0, overrun, frame_error, serial};
  reg [8:0] rx_event;
  always @(negedge clk) rx_event <= valid ? {1'b1, data} : 9'b0;
`else
  assign lines = {7'b0, serial};
`endif
`endif
  always @(negedge clk) sample <= {logical[PIN], pads[PIN], lines, 6'b0};
endmodule
