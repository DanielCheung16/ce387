// Top module: input FIFO (with SOF/EOF) -> udp_parser -> output FIFO (with SOF/EOF)
// External: write raw packet bytes into input FIFO; read extracted datagram from output FIFO.
module udp_parser_top #(
    parameter DATA_WIDTH       = 8,
    parameter FIFO_BUFFER_SIZE = 32
) (
    input  logic                  clock,
    input  logic                  reset,

    // Input stream (e.g. from testbench / driver that strips PCAP headers)
    input  logic                  in_wr_en,
    input  logic                  in_wr_sof,
    input  logic                  in_wr_eof,
    input  logic [DATA_WIDTH-1:0] in_din,
    output logic                  in_full,

    // Output stream (extracted UDP datagram)
    input  logic                  out_rd_en,
    output logic                  out_rd_sof,
    output logic                  out_rd_eof,
    output logic [DATA_WIDTH-1:0] out_dout,
    output logic                  out_empty
);

    // Input FIFO read side -> udp_parser
    logic                  in_rd_en;
    logic                  in_empty;
    logic                  in_rd_sof;
    logic                  in_rd_eof;
    logic [DATA_WIDTH-1:0] in_dout;

    // udp_parser -> output FIFO write side
    logic                  out_wr_en;
    logic                  out_wr_sof;
    logic                  out_wr_eof;
    logic [DATA_WIDTH-1:0] out_din;
    logic                  out_full;

    // Input FIFO (fifo_ctrl): external writes packet bytes + SOF/EOF
    fifo_ctrl #(
        .FIFO_DATA_WIDTH  (DATA_WIDTH),
        .FIFO_BUFFER_SIZE (FIFO_BUFFER_SIZE)
    ) u_in_fifo (
        .reset   (reset),
        .wr_clk  (clock),
        .wr_en   (in_wr_en),
        .wr_sof  (in_wr_sof),
        .wr_eof  (in_wr_eof),
        .din     (in_din),
        .full    (in_full),
        .rd_clk  (clock),
        .rd_en   (in_rd_en),
        .rd_sof  (in_rd_sof),
        .rd_eof  (in_rd_eof),
        .dout    (in_dout),
        .empty   (in_empty)
    );

    // UDP parser: reads from input FIFO, writes datagram to output FIFO
    udp_parser #(
        .DATA_WIDTH (DATA_WIDTH)
    ) u_udp_parser (
        .clock      (clock),
        .reset      (reset),
        .in_rd_en   (in_rd_en),
        .in_empty   (in_empty),
        .in_rd_sof  (in_rd_sof),
        .in_rd_eof  (in_rd_eof),
        .in_dout    (in_dout),
        .out_wr_en  (out_wr_en),
        .out_wr_sof (out_wr_sof),
        .out_wr_eof (out_wr_eof),
        .out_din    (out_din),
        .out_full   (out_full)
    );

    // Output FIFO (fifo_ctrl): parser writes datagram + SOF/EOF; external reads
    fifo_ctrl #(
        .FIFO_DATA_WIDTH  (DATA_WIDTH),
        .FIFO_BUFFER_SIZE (FIFO_BUFFER_SIZE)
    ) u_out_fifo (
        .reset   (reset),
        .wr_clk  (clock),
        .wr_en   (out_wr_en),
        .wr_sof  (out_wr_sof),
        .wr_eof  (out_wr_eof),
        .din     (out_din),
        .full    (out_full),
        .rd_clk  (clock),
        .rd_en   (out_rd_en),
        .rd_sof  (out_rd_sof),
        .rd_eof  (out_rd_eof),
        .dout    (out_dout),
        .empty   (out_empty)
    );

endmodule
