`timescale 1ns/1ps

module rom_tb;
    logic clk;
    logic rst;
    logic [2:0] index;
    logic signed [11:0] data;

    rom dut (
        .clk(clk),
        .rst(rst),
        .index(index),
        .data(data)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/waveform.vcd");
        $dumpvars(0, rom_tb);

        $display("--- Starting ROM Automated Tests ---");

        clk = 0;
        rst = 1;
        index = 3'd0;
        #10;
        rst = 0;
        
        if (data !== 12'sd0) 
            $error("[TEST 1] Reset FAILED: Expected 0, Got %d", data);
        else 
            $display("[TEST 1] Reset PASSED");

        #5;
        for (int i = 0; i < 8; i++) begin
            index = i[2:0];
            @(posedge clk);
            #1; 
            $display("  -> Index [%d] = Binary: %b | Decimal (Q4.8): %d", i, data, data);
        end

        $display("--- All ROM Tests Completed ---");
        $finish;
    end

endmodule