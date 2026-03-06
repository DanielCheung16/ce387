import uvm_pkg::*;

interface udp_uvm_if;
    logic        clock;
    logic        reset;

    // DUT input stream (packet bytes with SOF/EOF)
    logic        in_full;
    logic        in_wr_en;
    logic        in_wr_sof;
    logic        in_wr_eof;
    logic [7:0]  in_din;

    // DUT output stream (datagram bytes with SOF/EOF)
    logic        out_empty;
    logic        out_rd_en;
    logic        out_rd_sof;
    logic        out_rd_eof;
    logic [7:0]  out_dout;
endinterface

