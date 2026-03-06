import uvm_pkg::*;

interface my_uvm_if;
    logic clk;
    logic reset;
    
    // Input interface (Streaming)
    logic [31:0] x_in;
    logic        valid_in;
    logic        ready_in;
    
    // Output interface
    logic [3:0]  best_class; // Assuming 10 classes, so 4 bits
    logic        valid_out;
endinterface
