`timescale 1ns/1ps

module mux2to1_tb;
    logic signed [11:0] in0, in1, out;
    logic sel;

    mux2to1 dut (.in0(in0), .in1(in1), .sel(sel), .out(out));

    initial begin
        in0 = 12'sd15; in1 = -12'sd25;
        
        sel = 0; #1;
        if (out !== 12'sd15) $error("MUX2to1 Sel 0 FAILED");
        else $display("MUX2to1 Sel 0 PASSED");

        sel = 1; #1;
        if (out !== -12'sd25) $error("MUX2to1 Sel 1 FAILED");
        else $display("MUX2to1 Sel 1 PASSED");

        $finish;
    end
endmodule