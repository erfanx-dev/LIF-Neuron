module mux4to1 (
    input  logic signed [11:0] in0, in1, in2, in3,
    input  logic        [1:0]  sel,
    output logic signed [11:0] out
);
    always_comb begin
        case(sel)
            2'b00: out = in0;
            2'b01: out = in1;
            2'b10: out = in2;
            2'b11: out = in3;
            default: out = 12'sd0;
        endcase
    end
endmodule