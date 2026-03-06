module cordic_top #(
    parameter FIFO_BUFFER_SIZE = 16
) (
    input  logic                  clock,
    input  logic                  reset,

    // Input stream
    input  logic                  in_wr_en,
    input  logic [32-1:0]         in_din,
    output logic                  in_full,

    // Output stream (sin)
    input  logic                  sin_rd_en,
    output logic [16-1:0]         sin_dout,
    output logic                  sin_empty,

    // Output stream (cos)
    input  logic                  cos_rd_en,
    output logic [16-1:0]         cos_dout,
    output logic                  cos_empty
);

    // Input FIFO read side -> cordic
    logic                  in_rd_en;
    logic                  in_empty;
    logic [32-1:0]         in_dout;

    // cordic -> output FIFOs write side
    logic                  out_wr_en;
    logic [16-1:0]         sin_out;
    logic [16-1:0]         cos_out;
    logic                  sin_full;
    logic                  cos_full;
    logic                  out_full;

    // Both output FIFOs share the same wr_en, so cordic must stall if either is full
    assign out_full = sin_full | cos_full;

    // Input FIFO (32-bit angle data)
    fifo #(
        .FIFO_DATA_WIDTH  (32),
        .FIFO_BUFFER_SIZE (FIFO_BUFFER_SIZE)
    ) u_in_fifo (
        .reset   (reset),
        .wr_clk  (clock),
        .wr_en   (in_wr_en),
        .din     (in_din),
        .full    (in_full),
        .rd_clk  (clock),
        .rd_en   (in_rd_en),
        .dout    (in_dout),
        .empty   (in_empty)
    );

    // CORDIC pipeline
    cordic #(
        .FIFO_BUFFER_SIZE (FIFO_BUFFER_SIZE)
    ) u_cordic (
        .clock      (clock),
        .reset      (reset),
        .in_rd_en   (in_rd_en),
        .in_empty   (in_empty),
        .in_dout    (in_dout),
        .out_wr_en  (out_wr_en),
        .sin_out    (sin_out),
        .cos_out    (cos_out),
        .out_full   (out_full)
    );

    // Output FIFO for sin (16-bit)
    fifo #(
        .FIFO_DATA_WIDTH  (16),
        .FIFO_BUFFER_SIZE (FIFO_BUFFER_SIZE)
    ) u_sin_fifo (
        .reset   (reset),
        .wr_clk  (clock),
        .wr_en   (out_wr_en),
        .din     (sin_out),
        .full    (sin_full),
        .rd_clk  (clock),
        .rd_en   (sin_rd_en),
        .dout    (sin_dout),
        .empty   (sin_empty)
    );

    // Output FIFO for cos (16-bit)
    fifo #(
        .FIFO_DATA_WIDTH  (16),
        .FIFO_BUFFER_SIZE (FIFO_BUFFER_SIZE)
    ) u_cos_fifo (
        .reset   (reset),
        .wr_clk  (clock),
        .wr_en   (out_wr_en),
        .din     (cos_out),
        .full    (cos_full),
        .rd_clk  (clock),
        .rd_en   (cos_rd_en),
        .dout    (cos_dout),
        .empty   (cos_empty)
    );

endmodule
