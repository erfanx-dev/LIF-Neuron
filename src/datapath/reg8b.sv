module reg8b (
    input  logic clk,
    input  logic rst,
    input  logic ld,
    input  logic [7:0] D,
    output logic [7:0] Q
);
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            Q <= 8'b0;
        end else if (ld) begin
            Q <= D;
        end
    end
endmodule