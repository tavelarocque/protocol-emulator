SIM = icarus
TOPLEVEL_LANG = verilog
COCOTB_TOPLEVEL = scorecard
COCOTB_TEST_MODULES = bench
SIM_BUILD ?= build/$(RX)
COCOTB_RESULTS_FILE = $(SIM_BUILD)/results.xml
TEST = $(abspath ../test)
CORES = $(TEST)/third_party
SRC = $(abspath ../src)
BIT ?= 40
COMPILE_ARGS += -DSIM -DFUNCTIONAL -DCASE_$(RX) -DBITTIME=$(BIT)
export PYTHONDONTWRITEBYTECODE = 1
export PYTHONPATH := $(TEST):$(PYTHONPATH)
export RX JOB_DIR
ifeq ($(RX),can)
COMPILE_ARGS += -g2005 -I$(CORES)/can
VERILOG_SOURCES += $(wildcard $(CORES)/can/can_*.v)
else ifeq ($(RX),uart)
VERILOG_SOURCES += $(CORES)/verilog-uart/uart_rx.v
else ifeq ($(RX),i2c)
VERILOG_SOURCES += $(CORES)/verilog-i2c/i2c_slave.v
else ifeq ($(RX),u16550)
COMPILE_ARGS += -g2005 -I$(CORES)/uart16550
VERILOG_SOURCES += $(wildcard $(CORES)/uart16550/*.v)
else ifeq ($(RX),wbuart)
# rxuart.v declares localparams in its parameter port list (SystemVerilog).
COMPILE_ARGS += -g2012
VERILOG_SOURCES += $(CORES)/wbuart32/rxuart.v
else ifeq ($(RX),ueuart)
VERILOG_SOURCES += $(CORES)/ultraembedded-uart/uart.v
else ifeq ($(RX),fpgacan)
VERILOG_SOURCES += $(wildcard $(CORES)/fpga-can/can_*.v)
else ifeq ($(RX),spi)
# SPI_Slave.v drives an output reg continuously, which needs SystemVerilog.
COMPILE_ARGS += -g2012
VERILOG_SOURCES += $(CORES)/nandland-spi-slave/SPI_Slave.v
else ifeq ($(RX),i2cslave)
COMPILE_ARGS += -I$(CORES)/i2cslave
VERILOG_SOURCES += $(addprefix $(CORES)/i2cslave/,i2cSlave.v serialInterface.v registerInterface.v)
else ifeq ($(RX),usb)
COMPILE_ARGS += -I$(TEST)/usbhostslave/include -DSIM_COMPILE
USB_DEVICE_FILES = \
  dpMem_dc.v \
  fifoRTL.v \
  RxFifoBI.v \
  TxFifoBI.v \
  RxFifo.v \
  TxFifo.v \
  wishBoneBI.v \
  hostSlaveMuxBI.v \
  lineControlUpdate.v \
  processRxBit.v \
  processRxByte.v \
  processTxByte.v \
  readUSBWireData.v \
  siereceiver.v \
  SIETransmitter.v \
  updateCRC5.v \
  updateCRC16.v \
  usbSerialInterfaceEngine.v \
  usbTxWireArbiter.v \
  writeUSBWireData.v \
  USBSlaveControlBI.v \
  endpMux.v \
  fifoMux.v \
  sctxportarbiter.v \
  slaveDirectcontrol.v \
  slaveGetpacket.v \
  slaveRxStatusMonitor.v \
  slaveSendpacket.v \
  slavecontroller.v \
  usbSlaveControl.v \
  usbSlave.v \
  checkLineState.v \
  EP0.v \
  EP1Mouse.v \
  usbDevice.v \
  usbROM.v \
  wishboneArb.v
VERILOG_SOURCES += $(addprefix $(TEST)/usbhostslave/,$(USB_DEVICE_FILES))
endif
VERILOG_SOURCES += $(wildcard $(TEST)/sram_model/*.v) \
  $(addprefix $(SRC)/,project.v protocol_emulator.v sram_bb.v) $(CURDIR)/scorecard.v
include $(shell cocotb-config --makefiles)/Makefile.sim
