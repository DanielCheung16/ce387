import uvm_pkg::*;

interface my_uvm_if;
    logic clk;
    logic reset;
    // Input interface
    logic in_valid;
    logic signed [31:0] in_re;
    logic signed [31:0] in_im;
    logic in_ready;
    // Output interface
    logic out_valid;
    logic signed [31:0] out_re;
    logic signed [31:0] out_im;        
    logic out_ready;
endinterface
