// File: tb/datapath_tb/dff_tb.sv
`timescale 1ns/1ps

module dff_tb;
    logic clk;
    logic rst;
    logic ld;
    logic d_in;
    logic d_out;

    // نمونه‌سازی ماژول اصلی DFF
    dff dut (
        .clk(clk), 
        .rst(rst), 
        .ld(ld), 
        .d_in(d_in), 
        .d_out(d_out)
    );

    // تولید کلاک
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/waveform.vcd");
        $dumpvars(0, dff_tb);

        $display("--- Starting DFF Tests ---");

        // ۱. تست ریست
        clk = 0; rst = 1; ld = 0; d_in = 1;
        #10; 
        rst = 0;
        if (d_out !== 0) $error("[TEST 1] DFF Reset FAILED");
        else $display("[TEST 1] DFF Reset PASSED");
        
        // ۲. تست بارگذاری مقدار ۱
        ld = 1; d_in = 1;
        #10; 
        ld = 0;
        if (d_out !== 1) $error("[TEST 2] DFF Load 1 FAILED");
        else $display("[TEST 2] DFF Load 1 PASSED");
        
        // ۳. تست بارگذاری مقدار ۰
        ld = 1; d_in = 0;
        #10; 
        ld = 0;
        if (d_out !== 0) $error("[TEST 3] DFF Load 0 FAILED");
        else $display("[TEST 3] DFF Load 0 PASSED");

        $display("--- DFF Tests Completed ---");
        $finish;
    end
endmodule