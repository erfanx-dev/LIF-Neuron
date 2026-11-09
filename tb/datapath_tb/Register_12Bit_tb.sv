`timescale 1ns/1ps

module REG12_tb;

    logic clk;
    logic rst;
    logic init;
    logic ld;
    logic signed [11:0] d_in;
    logic signed [11:0] d_out;

    Register_12bit dut (
        .clk(clk),
        .rst(rst),
        .init(init),
        .ld(ld),
        .D(d_in),
        .Q(d_out)
    );

    always #5 clk = ~clk;


    initial begin

        $dumpfile("sim/waveform.vcd");
        $dumpvars(0, REG12_tb);

        $display("--- Starting REG12 Tests ---");


        clk = 0; rst = 1; init = 0; ld = 0; d_in = 12'sd50;
        #10; 
        rst = 0; 
        if (d_out !== 12'sd0) $error("[TEST 1] Reset FAILED"); 
        else $display("[TEST 1] Reset PASSED");

        
        ld = 1; d_in = 12'sd100;
        #10; 
        ld = 0; 
        if (d_out !== 12'sd100) $error("[TEST 2] Load FAILED"); 
        else $display("[TEST 2] Load PASSED");

        d_in = 12'sd200; 
        #10;
        if (d_out !== 12'sd100) $error("[TEST 3] Hold FAILED"); 
        else $display("[TEST 3] Hold PASSED");

        init = 1; 
        #10; 
        init = 0;
        if (d_out !== 12'sd0) $error("[TEST 4] Init FAILED"); 
        else $display("[TEST 4] Init PASSED");

        $display("--- All REG12 Tests Completed ---");
        $finish;
    end

endmodule