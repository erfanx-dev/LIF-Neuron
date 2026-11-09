// File: tb/datapath_tb/counter_3Bit_tb.sv
`timescale 1ns/1ps

module counter_3Bit_tb;

    logic clk;
    logic rst;
    logic inc;
    logic init;
    logic [2:0] count_out;
    logic carry_out;

    counter_3Bit dut (
        .clk(clk),
        .rst(rst),
        .inc(inc),
        .init(init),
        .count_out(count_out),
        .carry_out(carry_out)
    );

    always #5 clk = ~clk;

    // ۴. بلوک تست
    initial begin

        $dumpfile("sim/waveform.vcd");
        $dumpvars(0, counter_3Bit_tb);

        $display("--- Starting 3-Bit Counter Tests ---");

        clk = 0; rst = 1; init = 0; inc = 0;
        #10; 
        rst = 0;
        if (count_out !== 3'b000) $error("[TEST 1] Reset FAILED");
        else $display("[TEST 1] Reset PASSED");

        inc = 1;
        $display("Counting up...");
        for (int i = 0; i < 7; i++) begin
            #10; 
            $display("  -> count: %d, carry: %b", count_out, carry_out);
        end
        if (count_out !== 3'b111) $error("[TEST 2] Count to 7 FAILED");
        else $display("[TEST 2] Count to 7 PASSED");

        #10;
        if (count_out !== 3'b000 || carry_out !== 1'b1) $error("[TEST 3] Carry/Overflow FAILED");
        else $display("[TEST 3] Carry/Overflow PASSED (Count=0, Carry=1)");

        #10;
        if (count_out !== 3'b001 || carry_out !== 1'b0) $error("[TEST 4] Carry Clear FAILED");
        else $display("[TEST 4] Carry Clear PASSED (Count=1, Carry=0)");

        inc = 0;
        #10;
        if (count_out !== 3'b001) $error("[TEST 5] Hold FAILED");
        else $display("[TEST 5] Hold PASSED (Count remained 1)");

        init = 1;
        #10;
        init = 0;
        if (count_out !== 3'b000) $error("[TEST 6] Sync Init FAILED");
        else $display("[TEST 6] Sync Init PASSED");

        $display("--- All Counter Tests Completed ---");
        $finish;
    end

endmodule