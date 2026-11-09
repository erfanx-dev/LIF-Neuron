module rom (
    input  logic clk,
    input  logic rst,
    input  logic [2:0] index, 
    output logic signed [11:0] data
);
    logic signed [11:0] rom [0:7];

    initial begin
        $readmemb("/home/mohammad-erfan/Darsi/Computer_Architecture/CAs/CA1/docs/Weights.mif", rom);
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            data <= 12'sd0;
        end else begin
            data <= rom[index];
        end
    end
    
endmodule

