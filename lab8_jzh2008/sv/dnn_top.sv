// dnn_top.sv
module dnn_top #(
    parameter DATA_WIDTH = 32,
    parameter QUANT_BITS = 14,
    parameter N_INPUTS = 784,
    parameter N_LAYER0_NEURONS = 10,
    parameter N_LAYER1_NEURONS = 10
) (
    input  logic                     clock,
    input  logic                     reset,
    
    // Input interface (Streaming)
    input  logic [DATA_WIDTH-1:0]    x_in,
    input  logic                     valid_in,
    output logic                     ready_in,
    
    // Output interface
    output logic [$clog2(N_LAYER1_NEURONS)-1:0] best_class,
    output logic                     valid_out
);

    // Forward declarations for fifo1 signals (used by Layer 0's ready_out)
    logic [DATA_WIDTH-1:0] fifo1_dout;
    logic fifo1_empty, fifo1_full;
    logic fifo1_rd_en;

    // =========================================================================
    // FIFO 0 (Input FIFO)
    // =========================================================================
    logic [DATA_WIDTH-1:0] fifo0_dout;
    logic fifo0_empty, fifo0_full;
    logic fifo0_rd_en;

    fifo #(
        .FIFO_DATA_WIDTH(DATA_WIDTH),
        .FIFO_BUFFER_SIZE(16)
    ) u_fifo0 (
        .reset(reset),
        .wr_clk(clock),
        .wr_en(valid_in),
        .din(x_in),
        .full(fifo0_full),
        .rd_clk(clock),
        .rd_en(fifo0_rd_en),
        .dout(fifo0_dout),
        .empty(fifo0_empty)
    );

    assign ready_in   = ~fifo0_full;
    assign fifo0_rd_en = ~fifo0_empty;

    logic fifo0_valid_d;
    always_ff @(posedge clock or posedge reset) begin
        if (reset) fifo0_valid_d <= 1'b0;
        else       fifo0_valid_d <= fifo0_rd_en;
    end

    // =========================================================================
    // Layer 0   (784 inputs -> 10 neurons)
    // =========================================================================
    logic [DATA_WIDTH-1:0] l0_out;
    logic l0_valid_out;

    layer #(
        .DATA_WIDTH(DATA_WIDTH),
        .N_INPUTS(N_INPUTS),
        .N_NEURONS(N_LAYER0_NEURONS),
        .QUANT_BITS(QUANT_BITS),
        .WEIGHTS_FILE("layer_0_weights_biases.txt")
    ) u_layer0 (
        .clock(clock),
        .reset(reset),
        .x(fifo0_dout),
        .valid_in(fifo0_valid_d),
        .ready_in(),
        .y(l0_out),
        .valid_out(l0_valid_out),
        .ready_out(~fifo1_full)
    );

    // =========================================================================
    // FIFO 1 (between Layer 0 and Layer 1)
    // =========================================================================
    fifo #(
        .FIFO_DATA_WIDTH(DATA_WIDTH),
        .FIFO_BUFFER_SIZE(16)
    ) u_fifo1 (
        .reset(reset),
        .wr_clk(clock),
        .wr_en(l0_valid_out),
        .din(l0_out),
        .full(fifo1_full),
        .rd_clk(clock),
        .rd_en(fifo1_rd_en),
        .dout(fifo1_dout),
        .empty(fifo1_empty)
    );

    assign fifo1_rd_en = ~fifo1_empty;

    logic fifo1_valid_d;
    always_ff @(posedge clock or posedge reset) begin
        if (reset) fifo1_valid_d <= 1'b0;
        else       fifo1_valid_d <= fifo1_rd_en;
    end

    // =========================================================================
    // Layer 1   (10 inputs -> 10 neurons)
    // =========================================================================
    logic [DATA_WIDTH-1:0] l1_out;
    logic l1_valid_out;

    layer #(
        .DATA_WIDTH(DATA_WIDTH),
        .N_INPUTS(N_LAYER0_NEURONS),
        .N_NEURONS(N_LAYER1_NEURONS),
        .QUANT_BITS(QUANT_BITS),
        .WEIGHTS_FILE("layer_1_weights_biases.txt")
    ) u_layer1 (
        .clock(clock),
        .reset(reset),
        .x(fifo1_dout),
        .valid_in(fifo1_valid_d),
        .ready_in(),
        .y(l1_out),
        .valid_out(l1_valid_out),
        .ready_out(1'b1)
    );

    // =========================================================================
    // ArgMax
    // =========================================================================
    argmax #(
        .DATA_WIDTH(DATA_WIDTH),
        .N_CLASSES(N_LAYER1_NEURONS)
    ) u_argmax (
        .clock(clock),
        .reset(reset),
        .x(l1_out),
        .valid_in(l1_valid_out),
        .best_class(best_class),
        .max_val(),
        .valid_out(valid_out)
    );

endmodule
