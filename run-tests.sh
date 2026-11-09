#!/bin/bash

# Create a directory for test logs if it doesn't exist
LOG_DIR="docs/test_logs"
mkdir -p "$LOG_DIR"

# Array of testbench files with correct filenames
test_benches=(
    "tb/datapath_tb/mux4to1_tb.sv"
    "tb/datapath_tb/mux2to1_tb.sv"
    "tb/datapath_tb/Register_8bit_tb.sv"
    "tb/datapath_tb/dff_tb.sv"
    "tb/datapath_tb/counter_3Bit_tb.sv" 
    "tb/datapath_tb/Register_12Bit_tb.sv" 
    "tb/datapath_tb/ALU_tb.sv"
    "tb/datapath_tb/rom_tb.sv"
)

echo "Starting module tests..."
echo "========================================="

# Loop through each testbench
for tb in "${test_benches[@]}"; do
    # Extract the base name of the testbench
    tb_name=$(basename "$tb" .sv)
    
    # Define the log file path for this specific test
    log_file="$LOG_DIR/${tb_name}_log.txt"
    
    echo "Testing: $tb_name"
    echo "Saving results to: $log_file"
    
    # Run the test using the Makefile target
    make run TEST="$tb_name" > "$log_file" 2>&1
    
    # Display a brief status message based on the exit code
    if [ $? -eq 0 ]; then
        echo "  -> Completed (Check log for PASSED/FAILED)"
    else
        echo "  -> ERROR during execution (Check log)"
    fi
    echo "-----------------------------------------"
done

echo "All module tests completed."
echo "Results are stored in the $LOG_DIR directory."