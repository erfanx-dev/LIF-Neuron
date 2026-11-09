# ==========================================
# Makefile for Icarus Verilog & GTKWave
# ==========================================

WORK_DIR = sim


SRC_FILES = $(wildcard src/datapath/*.sv)
TB_FILES = $(wildcard tb/datapath_tb/*.sv) 


TEST ?= ALU_tb
TB_FILE = tb/datapath_tb/$(TEST).sv

OUT_FILE = $(WORK_DIR)/design.vvp
WAVE_FILE = $(WORK_DIR)/waveform.vcd

all: compile


$(WORK_DIR):
	mkdir -p $(WORK_DIR)


compile src: $(WORK_DIR)
	@echo "Compiling SystemVerilog files with iverilog..."
	iverilog -g2012 -o $(OUT_FILE) $(SRC_FILES) $(TB_FILE)

compile tb: $(WORK_DIR)
	@echo "Compiling SystemVerilog files with iverilog..."
	iverilog -g2012 -o $(OUT_FILE) $(TB_FILES) $(TB_FILE)

run: compile
	@echo "Running simulation..."
	vvp $(OUT_FILE)


wave: run
	@echo "Opening GTKWave..."
	gtkwave $(WAVE_FILE) &


clean:
	@echo "Cleaning up..."
	rm -rf $(WORK_DIR)/*.vvp $(WORK_DIR)/*.vcd

.PHONY: all compile run wave clean


test-all:
	@for tb in tb/datapath_tb/*_tb.sv; do \
		tb_name=$$(basename $$tb .sv); \
		echo "\n========================================="; \
		echo " Testing: $$tb_name"; \
		echo "========================================="; \
		make run TEST=$$tb_name; \
	done