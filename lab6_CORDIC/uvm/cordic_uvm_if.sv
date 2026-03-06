import uvm_pkg::*;

interface cordic_uvm_if;
    logic        clock;
    logic        reset;

    // DUT input stream (packet bytes with SOF/EOF)
    logic         in_full;
    logic         in_wr_en;
    logic [31:0]  in_din;

    // Output stream (sin)
    logic         sin_rd_en;
    logic [15:0]  sin_dout;
    logic         sin_empty;

    // Output stream (cos)
    logic         cos_rd_en;
    logic [15:0]  cos_dout;
    logic         cos_empty;
endinterface

