`timescale 1ns/1ps

module Register_8bit_tb;
    logic clk, rst, ld;
    logic [7:0] d_in, d_out;

    Register_8bit dut (
        .clk(clk),
        .rst(rst),
        .ld(ld), 
        .d_in(d_in), 
        .d_out(d_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/waveform.vcd");
        $dumpvars(0, Register_8bit_tb);

        clk = 0; rst = 1; ld = 0; d_in = 8'b10101010;
        #10; rst = 0;
        if (d_out !== 8'b0) $error("Reg8 Reset FAILED");
        
        ld = 1;
        #10; ld = 0;
        if (d_out !== 8'b10101010) $error("Reg8 Load FAILED");
        
        d_in = 8'b11110000;
        #10;
        if (d_out !== 8'b10101010) $error("Reg8 Hold FAILED");
        
        $display("--- Reg8 Tests Completed ---");
        $finish;
    end
endmodule