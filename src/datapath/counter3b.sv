module counter3b (input logic clk,
                    input logic rst,
                    input logic inc,
                    input logic init,
                    output logic [2:0] count_out,
                    output logic carry_out
);

    always @(posedge clk, posedge rst) begin
        if (rst) begin
            {carry_out, count_out} <= 4'b0;
        end else if (init) begin
            {carry_out, count_out} <= 4'b0;
        end else if (inc) begin
            {carry_out, count_out} <= count_out + 3'b001;
        end
    end
endmodule