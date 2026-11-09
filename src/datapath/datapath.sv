module datapath (
    input logic  clk,
    input logic  rst,
    input logic  ld_tempReg,
    input logic  init_tempReg,
    input logic  ld_VnReg,
    input logic  init_VnReg,
    input logic  ld_VRestReg,
    input logic  init_VRestReg,
    input logic  ld_VthReg,
    input logic  init_VthReg,
    input logic  ld_IinReg,
    input logic  init_IinReg,
    input logic  ld_SpikeInReg,
    input logic  init_SpikeInReg,
    input logic  ld_SpikeOutReg,
    input logic  init_SpikeOutReg,
    input logic  inc,
    input logic  init_counter,
    input logic  [1:0] mux_opc,
    input logic  [1:0] alu_opc,
    input logic  [11:0] V_n,
    input logic  [11:0] V_rest,
    input logic  [11:0] Vth,
    input logic  [7:0] input_spike,
    output logic [11:0] tempReg_out,
    output logic [11:0] VnReg_out,
    output logic [11:0] VRestReg_out,
    output logic [11:0] VthReg_out,
    output logic [11:0] IinReg_out,
    output logic [7:0] SpikeInReg_out,
    output logic spike_out
);
logic signed [11:0] mux_A_out, mux_B_out, alu_out;
    logic x;
    logic [2:0] i;
    logic co;
    logic [11:0] w;
    logic [11:0] mux_get_weighted_out;

    mux4to1 MuxA (.in0(VnReg_out),
                  .in1(tempReg_out),
                  .in2(tempReg_out),
                  .in3(tempReg_out),
                  .sel(mux_opc),
                  .out(mux_A_out));

    mux4to1 MuxB (.in0(VRestReg_out),
                  .in1(VthReg_out),
                  .in2(VnReg_out),
                  .in3(cal_Iin ? mux_get_weighted_out : IinReg_out),
                  .sel(mux_opc),
                  .out(mux_B_out));
        
    alu     Alu  (.A(mux_A_out),
                  .B(mux_B_out),
                  .Result(alu_out),
                  .ALUControl(alu_opc),
                  .Zero(x)); 

    reg12b  TempReg (.clk(clk),
                  .rst(rst),
                  .ld(ld_tempReg),
                  .init(init_tempReg),
                  .D(alu_out),
                  .Q(tempReg_out));

    reg12b VnReg  (.clk(clk),
                   .rst(rst),
                   .ld(ld_VnReg),
                   .init(init_VnReg),
                   .D(V_n),
                   .Q(VnReg_out));

    reg12b VRestReg  (.clk(clk),
                      .rst(rst),
                      .ld(ld_VRestReg),
                      .init(init_VRestReg),
                      .D(V_rest),
                      .Q(VRestReg_out));


    reg12b VthReg (.clk(clk),
                   .rst(rst),
                   .ld(ld_VthReg),
                   .init(init_VthReg),
                   .D(Vth),
                   .Q(VthReg_out));

    reg12b IinReg (.clk(clk),
                   .rst(rst),
                   .ld(ld_IinReg),
                   .init(init_IinReg),
                   .D(alu_out),
                   .Q(IinReg_out));

    reg8b SpikeInReg (.clk(clk),
                      .rst(rst),
                      .ld(ld_SpikeInReg),
                      .D(input_spike),
                      .Q(SpikeInReg_out));

    rom WeightsRom (.clk(clk),
                    .rst(rst), 
                    .index(i),
                    .data(w));

    counter3b Cnt (.clk(clk),
                    .rst(rst),
                    .inc(inc),
                    .init(init_counter),
                    .count_out(i),
                    .carry_out(co));

    mux2to1b12 MuxGetWheighted (.A(12'b0),
                                .B(w),
                                .sel(SpikeInReg_out[i]),
                                .Y(mux_get_weighted_out));

    dff SpikeOutReg ( .clk(clk),
                      .rst(rst),
                      .ld(ld_SpikeOutReg),
                      .D(~alu_out[0]),
                      .Q(spike_out));    


    



    




endmodule