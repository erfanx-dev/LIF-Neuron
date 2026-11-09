module mux2to1 (
    input  logic signed [11:0] in0, in1,
    input  logic               sel,
    output logic signed [11:0] out
);
    assign out = sel ? in1 : in0;
endmodule