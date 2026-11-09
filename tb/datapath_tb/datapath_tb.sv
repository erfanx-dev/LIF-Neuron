`timescale 1ns/1ps

module datapath_tb;
    logic clk = 0;
    logic rst;

    // ورودی‌های داده
    logic [7:0] input_spikes;
    logic signed [11:0] Vth, Vrest;

    // سیگنال‌های کنترلی (مشابه خروجی‌های Controller)
    logic ld_v_rest, ld_v_th, ld_spike_in;
    logic ld_v_in, ld_i_in, ld_aluOut, ld_spike_out;
    logic init_counter, init_i, inc;
    logic [1:0] sel_mux1, sel_mux2, sel_alu;
    logic sel_mux3;

    // خروجی‌های وضعیت و نهایی
    logic co, spike_bit, spike_out;

    // نمونه‌سازی از Datapath
    datapath dut (.*); // اتصال خودکار پورت‌های هم‌نام

    always #5 clk = ~clk;

    // پایش خودکار سیگنال‌ها در هر لبه پایین‌رونده کلاک (بعد از تثبیت مقادیر)
    always @(negedge clk) begin
        if (!rst) begin
            $display("Time=%0t | muxA=%d, muxB=%d, ALU_Op=%b -> ALU_Out=%d | co=%b, s=%b, spike_out=%b",
                     $time, dut.mux_A_out, dut.mux_B_out, sel_alu, dut.alu_out, co, spike_bit, spike_out);
        end
    end

    // تسک کمکی برای صفر کردن تمام سیگنال‌های کنترلی بین هر مرحله
    task clear_controls();
        ld_v_rest = 0; ld_v_th = 0; ld_spike_in = 0;
        ld_v_in = 0; ld_i_in = 0; ld_aluOut = 0; ld_spike_out = 0;
        init_counter = 0; init_i = 0; inc = 0;
        sel_mux1 = 0; sel_mux2 = 0; sel_mux3 = 0; sel_alu = 0;
    endtask

    initial begin
        $dumpfile("sim/datapath_tb.vcd");
        $dumpvars(0, datapath_tb);

        // ۱. ریست اولیه
        clear_controls();
        rst = 1;
        Vth = 12'b000100000000;   // +1.0 (256 in Q4.8)
        Vrest = 12'b111111100110; // -0.1015625 (-26 in Q4.8)
        input_spikes = 8'b11111011; // گام اول از فایل تست
        #15;
        rst = 0;

        $display("=== Step 1: Load Config (S1) ===");
        @(posedge clk); clear_controls();
        ld_v_rest = 1; ld_v_th = 1; ld_spike_in = 1;

        $display("=== Step 2: Init V[n] to Vrest (S2) ===");
        @(posedge clk); clear_controls();
        sel_mux3 = 1; // انتخاب Vrest (بسته به طراحی mux3 شما 0 یا 1)
        ld_v_in = 1;

        $display("=== Step 3..5: Leakage V[n] - (V[n] >>> 2) ===");
        @(posedge clk); clear_controls();
        sel_mux1 = 2'b00; // V[n]
        sel_alu  = 2'b10; // Shift >>> 2
        ld_aluOut = 1;

        @(posedge clk); clear_controls();
        sel_mux1 = 2'b00; // V[n]
        sel_mux2 = 2'b00; // aluOut
        sel_alu  = 2'b01; // SUB
        ld_aluOut = 1;

        @(posedge clk); clear_controls();
        sel_mux3 = 0;     // انتخاب aluOut
        ld_v_in = 1;

        #20;
        $display("=== End of Datapath Partial Trace ===");
        $finish;
    end
endmodule