# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
FST ?= -fst # Use more efficient FST format
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = project.v protocol_emulator.v sram_bb.v

# Behavioural models of the IHP SRAM macros (RTL and gate level simulation).
# SIM also skips the macro's blackbox declaration in src/sram_bb.v.
SRAM_MODEL = $(PWD)/sram_model/RM_IHPSG13_1P_256x16_c2_bm_bist.v $(PWD)/sram_model/RM_IHPSG13_1P_1024x16_c2_bm_bist.v $(PWD)/sram_model/RM_IHPSG13_1P_core_behavioral_bm_bist.v
VERILOG_SOURCES += $(SRAM_MODEL)
COMPILE_ARGS += -DSIM
ifeq ($(SDF),)
COMPILE_ARGS += -DFUNCTIONAL
endif

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD				= sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))

else

# Gate level simulation:
ifneq ($(SDF),)
SDF_MTM				?= TYPICAL
# One build per corner: the corner's delays are fixed when Icarus compiles
# (-Tmin/-Ttyp/-Tmax), so a shared build would rerun the first corner.
SIM_BUILD				= sim_build/gl_sdf_$(SDF_MTM)
SDF_TFLAG			:= $(if $(filter MAXIMUM,$(SDF_MTM)),-Tmax,$(if $(filter MINIMUM,$(SDF_MTM)),-Tmin,-Ttyp))
COMPILE_ARGS    += -gspecify $(SDF_TFLAG) -DSDF_FILE=\"$(SDF)\" -DSDF_MTM=\"$(SDF_MTM)\"
else
SIM_BUILD				= sim_build/gl
endif
COMPILE_ARGS    += -DGL_TEST
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13cmos5l/libs.ref/sg13cmos5l_io/verilog/sg13cmos5l_io.v
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/verilog/sg13cmos5l_udp.v
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/verilog/sg13cmos5l_stdcell.v

# this gets copied in by the GDS action workflow
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v

endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(PWD)/tb.v

# usbhostslave's USB device (third-party, LGPL, test only), compiled first:
# Icarus carries `default_nettype none` from our files into later ones, and
# this code relies on implicit nets.
# In the order its macros need (usbDevice/sim/filelist.icarus upstream).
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
USB_DEVICE = $(addprefix $(PWD)/usbhostslave/,$(USB_DEVICE_FILES))
VERILOG_SOURCES := $(USB_DEVICE) $(VERILOG_SOURCES)
COMPILE_ARGS += -I$(PWD)/usbhostslave/include -DSIM_COMPILE
TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
COCOTB_TEST_MODULES = test

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim
