module LFI_Neuron (
    input logic clk,
    input logic start,
    input logic Vth_en,
    input logic Vreset_en,
    input logic [11:0] Vth,
    input logic [11:0] Vreset,
    input logic [7:0] input_spike,
    output logic spike_out,
    output logic valid
);
endmodule