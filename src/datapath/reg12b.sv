module reg12b(
    input logic clk,
    input logic rst,
    input logic ld,
    input logic init,
    input logic [11:0] D,
    output logic [11:0] Q
);
    always @(posedge clk, posedge rst) begin
        if (rst) begin
            Q <= 12'b0;
        end 
        else if (init) begin
            Q <= 12'b0;
        end 
        else if (ld) begin
            Q <= D;
        end
    end
endmodule