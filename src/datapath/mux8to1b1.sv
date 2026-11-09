module mux8to1b1 (
    input  wire [11:0] inputs,
    input  wire        sel,
    output wire [11:0] Y
);

    assign Y = inputs[sel];

endmodule