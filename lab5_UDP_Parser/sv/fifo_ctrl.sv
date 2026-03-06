// FIFO controller with SOF/EOF sideband signals on both write and read paths.
// Internally instantiates a data FIFO and a 2‑bit control FIFO that stores
// {eof, sof} per data beat.
module fifo_ctrl #(
    parameter FIFO_DATA_WIDTH = 8,
    parameter FIFO_BUFFER_SIZE = 1024
) (
    input  logic                        reset,

    // Write side
    input  logic                        wr_clk,
    input  logic                        wr_en,
    input  logic                        wr_sof,
    input  logic                        wr_eof,
    input  logic [FIFO_DATA_WIDTH-1:0]  din,
    output logic                        full,

    // Read side
    input  logic                        rd_clk,
    input  logic                        rd_en,
    output logic                        rd_sof,
    output logic                        rd_eof,
    output logic [FIFO_DATA_WIDTH-1:0]  dout,
    output logic                        empty
);

    // Data FIFO
    logic                        data_full;
    logic                        data_empty;
    logic [FIFO_DATA_WIDTH-1:0]  data_dout;

    fifo #(
        .FIFO_DATA_WIDTH (FIFO_DATA_WIDTH),
        .FIFO_BUFFER_SIZE(FIFO_BUFFER_SIZE)
    ) u_data_fifo (
        .reset  (reset),
        .wr_clk (wr_clk),
        .wr_en  (wr_en),
        .din    (din),
        .full   (data_full),
        .rd_clk (rd_clk),
        .rd_en  (rd_en),
        .dout   (data_dout),
        .empty  (data_empty)
    );

    // Control FIFO: 2‑bit wide {eof, sof}
    logic       ctrl_full;
    logic       ctrl_empty;
    logic [1:0] ctrl_dout;

    fifo #(
        .FIFO_DATA_WIDTH (2),
        .FIFO_BUFFER_SIZE(FIFO_BUFFER_SIZE)
    ) u_ctrl_fifo (
        .reset  (reset),
        .wr_clk (wr_clk),
        .wr_en  (wr_en),
        .din    ({wr_eof, wr_sof}),
        .full   (ctrl_full),
        .rd_clk (rd_clk),
        .rd_en  (rd_en),
        .dout   (ctrl_dout),
        .empty  (ctrl_empty)
    );

    // Combine status signals.
    // A conservative implementation declares the FIFO full/empty when either
    // internal FIFO reports that status.
    assign full  = data_full  | ctrl_full;
    assign empty = data_empty | ctrl_empty;

    // Outputs
    assign dout   = data_dout;
    assign rd_sof = ctrl_dout[0];
    assign rd_eof = ctrl_dout[1];

endmodule

