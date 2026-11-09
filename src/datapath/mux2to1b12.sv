module mux2to1b12 (
    input  wire [11:0] A,
    input  wire [11:0] B,
    input  wire        sel,
    output wire [11:0] Y
);

    assign Y = sel ? B : A;

endmodule