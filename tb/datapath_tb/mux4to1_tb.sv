`timescale 1ns/1ps

module mux4to1_tb;
    logic signed [11:0] in0, in1, in2, in3, out;
    logic [1:0] sel;

    mux4to1 dut (.in0(in0), .in1(in1), .in2(in2), .in3(in3), .sel(sel), .out(out));

    task check(input logic signed [11:0] exp, input string name);
        #1;
        if (out !== exp) $error("[%s] FAILED", name);
        else $display("[%s] PASSED", name);
    endtask

    initial begin
        in0 = 12'sd10; in1 = 12'sd20; in2 = 12'sd30; in3 = -12'sd40;
        
        sel = 2'b00; check(12'sd10, "Select 0");
        sel = 2'b01; check(12'sd20, "Select 1");
        sel = 2'b10; check(12'sd30, "Select 2");
        sel = 2'b11; check(-12'sd40, "Select 3");
        
        $display("--- MUX4to1 Tests Completed ---");
        $finish;
    end
endmodule