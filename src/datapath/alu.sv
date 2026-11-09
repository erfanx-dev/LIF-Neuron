module alu (
    input  logic signed [11:0] A,
    input  logic signed [11:0] B,
    input  logic        [1:0]  ALUControl,
    output logic signed [11:0] Result,
    output logic               Zero
);

    always_comb begin
        case (ALUControl)
            2'b00: Result = A + B;    // ADD (For Voltage + Current)
            2'b01: Result = A - B;    // SUB (For Leakage)
            2'b10: Result = A >>> 2;  // Arithmetic Right Shift A (Divide by 4)
            2'b11: Result = (A >= B) ? 12'sd1 : 12'sd0; // Compare (For Threshold)
            default: Result = 12'sd0;
        endcase

        Zero = (Result == 12'sd0);
    end
endmodule