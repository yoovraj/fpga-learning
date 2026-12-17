BUILD_DIR := build
VVP       := $(BUILD_DIR)/counter.vvp
VCD       := $(BUILD_DIR)/counter.vcd
SRCS      := counter.v tb_counter.v

.PHONY: all sim wave clean

all: sim

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(VVP): $(SRCS) | $(BUILD_DIR)
	iverilog -g2012 -Wall -o $(VVP) $(SRCS)

sim: $(VVP)
	vvp $(VVP)

wave: $(VCD)
	surfer $(VCD) &

$(VCD): sim

clean:
	rm -rf $(BUILD_DIR)
