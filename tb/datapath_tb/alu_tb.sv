// File: tb/datapath_tb/alu_tb.sv
`timescale 1ns/1ps

module alu_tb;

    // Signals
    logic signed [11:0] A;
    logic signed [11:0] B;
    logic        [1:0]  ALUControl;
    logic signed [11:0] Result;
    logic               Zero;

    // Instantiate DUT (Device Under Test)
    alu dut (
        .A(A),
        .B(B),
        .ALUControl(ALUControl),
        .Result(Result),
        .Zero(Zero)
    );

    // Task for automated checking
    task check_result(input logic signed [11:0] expected, input string test_name);
        #1; // Wait 1ns for combinational logic to settle
        if (Result !== expected) begin
            $error("[%s] FAILED! Expected: %d, Got: %d", test_name, expected, Result);
        end else begin
            $display("[%s] PASSED.", test_name);
        end
    endtask

    initial begin
        $dumpfile("sim/ALU_tb.vcd"); 
        $dumpvars(0, alu_tb);

        $display("--- Starting ALU Automated Tests ---");

        // 1. Test Addition (10 + 5 = 15)
        A = 12'sd10; B = 12'sd5; ALUControl = 2'b00;
        #10 check_result(12'sd15, "ADD: 10 + 5");

        // 2. Test Subtraction (10 - 5 = 5)
        A = 12'sd10; B = 12'sd5; ALUControl = 2'b01;
        #10 check_result(12'sd5, "SUB: 10 - 5");

        // 3. Test Arithmetic Shift Right Positive (16 >>> 2 = 4)
        A = 12'sd16; B = 12'sd0; ALUControl = 2'b10;
        #10 check_result(12'sd4, "SHIFT: 16 >>> 2");

        // 4. Test Arithmetic Shift Right Negative (-16 >>> 2 = -4)
        A = -12'sd16; B = 12'sd0; ALUControl = 2'b10;
        #10 check_result(-12'sd4, "SHIFT: -16 >>> 2");

        // 5. Test Compare Greater (10 >= 5 -> 1)
        A = 12'sd10; B = 12'sd5; ALUControl = 2'b11;
        #10 check_result(12'sd1, "COMPARE: 10 >= 5");

        // 6. Test Compare Less (5 >= 10 -> 0)
        A = 12'sd5; B = 12'sd10; ALUControl = 2'b11;
        #10 check_result(12'sd0, "COMPARE: 5 >= 10");

        $display("--- All ALU Tests Completed ---");
        $finish;
    end

endmodule