// butterfly_monitor_mod.sv
// Bound to every butterfly instance to collect sign-combination coverage.
// Implements both a SystemVerilog covergroup (for Questa GUI/UCDB) 
// and a static mask (for the clean summary table).

module butterfly_monitor_mod #(
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic reset,
    input logic signed [DATA_WIDTH-1:0] in1_re,
    input logic signed [DATA_WIDTH-1:0] in2_re,
    input logic signed [DATA_WIDTH-1:0] w_re
);

    import my_uvm_package::*;

    logic in1_pos, in2_pos, w_pos;
    assign in1_pos = (in1_re >= 0);
    assign in2_pos = (in2_re >= 0);
    assign w_pos   = (w_re >= 0);

    // 1. SystemVerilog Covergroup for Questa GUI (Progress Bars)
    covergroup butterfly_sign_cg;
        option.per_instance = 1; // Enable individual progress bars in GUI
        
        cp_in1: coverpoint in1_pos {
            bins POS = {1'b1};
            bins NEG = {1'b0};
        }
        cp_in2: coverpoint in2_pos {
            bins POS = {1'b1};
            bins NEG = {1'b0};
        }
        cp_w: coverpoint w_pos {
            bins POS = {1'b1};
            bins NEG = {1'b0};
        }
        cross_sign_combo: cross cp_in1, cp_in2, cp_w;
    endgroup

    butterfly_sign_cg cg_inst = new();

    // 2. Sample both the CG and the Global Mask
    always @(posedge clk) begin
        if (reset === 1'b0) begin
            cg_inst.sample();
            my_uvm_package::aggregate_hit_mask[{in1_pos, in2_pos, w_pos}] = 1'b1;
        end
    end

endmodule
