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
`elsif CASE_fpgacan
  // Round 2. 40 clocks a bit with the sample point near 75%; 80 for the
  // pre-registered fallback.
  localparam PIN = 1;
  localparam [15:0] PTS = `BITTIME == 80 ? 59 : 29;
  localparam [15:0] PBS1 = `BITTIME == 80 ? 8 : 4;
  localparam [15:0] PBS2 = `BITTIME == 80 ? 12 : 6;
  wire tx, valid, last;
  wire [7:0] data;
  wire [28:0] id;
  wire ide, tx_ready;
  wire bus_level = (!uio_oe[1] || uio_out[1]) && tx;
  assign inputs = {7'h7f, bus_level};
  assign lines = {6'b0, tx, bus_level};
  can_top #(.default_c_PTS(PTS), .default_c_PBS1(PBS1), .default_c_PBS2(PBS2)) receiver (
    .rstn(rst_n), .clk(clk), .can_rx(bus_level), .can_tx(tx),
    .tx_valid(1'b0), .tx_ready(tx_ready), .tx_data(32'b0),
    .rx_valid(valid), .rx_last(last), .rx_data(data), .rx_id(id), .rx_ide(ide)
  );
  reg [20:0] rx_event;
  always @(negedge clk) rx_event <= valid ? {1'b1, last, id[10:0], data} : 21'b0;
`elsif CASE_spi
  localparam PIN = 1;
  wire miso, valid;
  wire [7:0] data;
  wire sck = uio_out[0], mosi = uio_out[1], cs_n = uio_out[3];
  assign inputs = {5'h1f, miso === 1'b0 ? 1'b0 : 1'b1, 2'b11};
  assign lines = {5'b0, cs_n, sck, mosi};
  SPI_Slave #(.SPI_MODE(0)) receiver (
    .i_Rst_L(rst_n), .i_Clk(clk), .o_RX_DV(valid), .o_RX_Byte(data),
    .i_TX_DV(1'b0), .i_TX_Byte(8'h00),
    .i_SPI_Clk(sck), .o_SPI_MISO(miso), .i_SPI_MOSI(mosi), .i_SPI_CS_n(cs_n)
  );
  reg [8:0] rx_event;
  always @(negedge clk) rx_event <= valid ? {1'b1, data} : 9'b0;
`elsif CASE_i2cslave
  localparam PIN = 0;
  reg aux_clk = 0;
  tri1 sda;
  wire scl = !uio_oe[1];
  assign sda = uio_oe[0] ? 1'b0 : 1'bz;
  wire [7:0] reg0, reg1, reg2, reg3;
  assign inputs = {6'h3f, scl, sda === 1'b0 ? 1'b0 : 1'b1};
  wire slave_low = receiver.sdaOut === 1'b0;
  assign lines = {5'b0, slave_low, scl, sda === 1'b0 ? 1'b0 : 1'b1};
  i2cSlave receiver (
    .clk(aux_clk), .rst(!rst_n), .sda(sda), .scl(scl),
    .myReg0(reg0), .myReg1(reg1), .myReg2(reg2), .myReg3(reg3),
    .myReg4(8'h00), .myReg5(8'h00), .myReg6(8'h00), .myReg7(8'h00)
  );
  // The serial interface's writes into the register file, once each.
  reg write_seen = 0;
  reg [16:0] rx_event = 0;
  always @(negedge aux_clk) begin
    write_seen <= receiver.writeEn === 1'b1;
    rx_event <= receiver.writeEn === 1'b1 && !write_seen ?
      {1'b1, receiver.regAddr, receiver.dataToRegIF} : 17'b0;
  end
`elsif CASE_usb
  localparam PIN = 2;
  reg usb_clk = 0, usb_rst = 1;
  wire host_oe = (dev_mode == 7) && uio_oe[4] && !uio_out[4];
  // Same VO/FSE0 transceiver as test/tb.v, driven by the actual P2 pad.
  wire host_dp = !uio_out[3] && uio_out[2];
  wire host_dm = !uio_out[3] && !uio_out[2];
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
    .s_axis_data_tvalid(1'b1), .s_axis_data_tlast(1'b0),
    .m_axis_data_tready(1'b1), .m_axis_data_tvalid(valid),
    .m_axis_data_tdata(data), .m_axis_data_tlast(last)
  );
  reg [9:0] rx_event;
  always @(negedge clk) rx_event <= valid ? {1'b1, last, data} : 10'b0;
`else
  localparam PIN = 0;
  wire serial = !uio_oe[0] || uio_out[0];
  assign inputs = 8'hff;
`ifdef CASE_u16550
  // Round 2. SBUS rests low: an inverter in front of the UART, as usual,
  // and a pull-down while the pin is not driven yet.
  wire sbus_line = uio_oe[0] && uio_out[0];
  reg aux_clk = 0;
  reg [2:0] wb_adr = 0;
  reg [7:0] wb_dat = 0;
  reg wb_we = 0, wb_stb = 0;
  wire [7:0] wb_out;
  wire wb_ack, int_o, stx, rts, dtr;
  uart_top receiver (
    .wb_clk_i(aux_clk), .wb_rst_i(!rst_n), .wb_adr_i(wb_adr), .wb_dat_i(wb_dat),
    .wb_dat_o(wb_out), .wb_we_i(wb_we), .wb_stb_i(wb_stb), .wb_cyc_i(wb_stb),
    .wb_sel_i(4'b1111), .wb_ack_o(wb_ack), .int_o(int_o),
    .srx_pad_i(!sbus_line), .stx_pad_o(stx), .rts_pad_o(rts), .cts_pad_i(1'b1),
    .dtr_pad_o(dtr), .dsr_pad_i(1'b1), .ri_pad_i(1'b1), .dcd_pad_i(1'b1)
  );
  assign lines = {7'b0, sbus_line};
`elsif CASE_wbuart
  // Round 2, added later (docs/scorecard2-addendum.md). The same SBUS line
  // as u16550. 8 data bits, two stop bits, even parity, 100 clocks a bit
  // on the chip's clock; bit 30 (no flow control) is ignored by rxuart.
  localparam [30:0] SETUP = 31'h4D000064;
  wire sbus_line = uio_oe[0] && uio_out[0];
  wire rx_wr, rx_break, rx_perr, rx_ferr, rx_ck;
  wire [7:0] data;
  rxuart #(.INITIAL_SETUP(SETUP)) receiver (
    .i_clk(clk), .i_reset(!rst_n), .i_setup(SETUP), .i_uart_rx(!sbus_line),
    .o_wr(rx_wr), .o_data(data), .o_break(rx_break),
    .o_parity_err(rx_perr), .o_frame_err(rx_ferr), .o_ck_uart(rx_ck)
  );
  assign lines = {4'b0, rx_break, rx_ferr, rx_perr, sbus_line};
  reg [11:0] rx_event;
  always @(negedge clk) rx_event <= rx_wr ? {1'b1, rx_break, rx_ferr, rx_perr, data} : 12'b0;
`elsif CASE_ueuart
  wire rx_err, valid, txd, busy;
  wire [7:0] data;
  uart #(.UART_DIVISOR_W(9)) receiver (
    .clk_i(clk), .rst_i(!rst_n), .bit_div_i(9'd`BITTIME - 9'd1), .stop_bits_i(1'b0),
    .wr_i(1'b0), .data_i(8'h00), .tx_busy_o(busy),
    .rd_i(1'b1), .data_o(data), .rx_ready_o(valid), .rx_err_o(rx_err),
    .rxd_i(serial), .txd_o(txd)
  );
  assign lines = {6'b0, rx_err, serial};
  reg [8:0] rx_event;
  always @(negedge clk) rx_event <= valid ? {1'b1, data} : 9'b0;
`elsif CASE_uart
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
