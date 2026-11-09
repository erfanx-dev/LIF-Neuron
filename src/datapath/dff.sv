module dff (
    input  logic clk,
    input  logic rst,
    input  logic ld,
    input  logic D,
    output logic Q
);
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            Q <= 1'b0;
        end else if (ld) begin
            Q <= D;
        end
    end
endmodule