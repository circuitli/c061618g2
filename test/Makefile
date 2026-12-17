# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = project.sv

RAW_PDK_CELLS = $(PDK_ROOT)/ihp-sg13g2/libs.ref/sg13g2_stdcell/verilog/sg13g2_stdcell.v
CLEAN_LOCAL_CELLS = $(CURDIR)/sg13g2_stdcell_functional.v

# Build the cleaned stdcell lib only if the PDK actually exists on this runner
ifneq ($(wildcard $(RAW_PDK_CELLS)),)
    $(shell sed '/ifnone/d' $(RAW_PDK_CELLS) > $(CLEAN_LOCAL_CELLS))
endif

# =========================================================================
# COMMON SOURCE LIST — both simulators get the same RTL sources.
# This is the fix: the old verilator branch defined no VERILOG_SOURCES,
# so Verilator never saw project.sv and died on the DUT instantiation.
# Build the cleaned stdcell lib only if the PDK exists on this runner
# =========================================================================
ifneq ($(GATES),yes)
    SIM_BUILD = sim_build/rtl

    VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))
    VERILOG_SOURCES += $(wildcard $(PWD)/../macros/nl/*.v)

    # Only add the cell lib if it was actually produced above
    ifneq ($(wildcard $(CLEAN_LOCAL_CELLS)),)
        VERILOG_SOURCES += $(CLEAN_LOCAL_CELLS)
    endif
else
    SIM_BUILD = sim_build/gl
    COMPILE_ARGS += -DGL_TEST -DFUNCTIONAL -DSIM
    VERILOG_SOURCES += $(PWD)/gate_level_netlist.v
    VERILOG_SOURCES += $(wildcard $(PWD)/../macros/nl/*.v)
    VERILOG_SOURCES += $(RAW_PDK_CELLS)
endif

COMPILE_ARGS += -DCOCOTB_SIM

# =========================================================================
# SIMULATOR-SPECIFIC FLAGS ONLY
# =========================================================================
ifeq ($(SIM),verilator)
    COMPILE_ARGS += --timing --trace-fst --coverage
    COMPILE_ARGS += -Wno-fatal -Wno-UNOPTFLAT -Wno-BLKANDNBLK -Wno-MODDUP
else ifeq ($(SIM),icarus)
    COMPILE_ARGS += -DFUNCTIONAL -gno-specify -Ttyp
    COMPILE_ARGS += -Y .v
endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS += -I.. -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(PWD)/tb.v
TOPLEVEL = tb
COCOTB_TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
MODULE = test
COCOTB_TEST_MODULES = test

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim