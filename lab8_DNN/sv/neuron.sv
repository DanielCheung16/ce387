// neuron.sv
// Streaming neuron: receives one (x, w) pair per clock when valid_in=1.
// After N_INPUTS valid inputs, outputs the ReLU result.
// Matches C logic:
//   acc = bias;
//   for (i = 0..N-1) acc += (int)(x[i]*w[i]) / QUANT_VAL;  // truncation
//   output = acc >> BITS;
//   if (output < 0) output = 0;  // ReLU
module neuron #(
    parameter DATA_WIDTH = 32,
    parameter N_INPUTS   = 784,
    parameter QUANT_BITS = 14
) (
    input  logic                     clock,
    input  logic                     reset,
    input  logic signed [DATA_WIDTH-1:0] x,
    input  logic signed [DATA_WIDTH-1:0] w,
    input  logic signed [DATA_WIDTH-1:0] bias,
    input  logic                     valid_in,
    input  logic                     is_last,
    output logic signed [DATA_WIDTH-1:0] y,
    output logic                     valid_out
);

    logic signed [63:0] acc;
    logic first_input;  // Flag to load bias on first input

    // Combinational: current cycle's MAC product (truncated)
    logic signed [63:0] mac_product;
    assign mac_product = ($signed(x) * $signed(w)) >>> QUANT_BITS;

    // Combinational: new accumulator = acc + mac_product
    // On first input of a new image, acc should start from bias
    logic signed [63:0] new_acc;
    logic signed [DATA_WIDTH-1:0] raw_y;
    assign new_acc = first_input ? ($signed(bias) + mac_product) : (acc + mac_product);
    assign raw_y = (new_acc >>> QUANT_BITS);

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            acc         <= '0;
            valid_out   <= 1'b0;
            y           <= '0;
            first_input <= 1'b1;  // First input after reset needs bias
        end else begin
            valid_out <= 1'b0;   // default

            if (valid_in) begin
                acc         <= new_acc;
                first_input <= 1'b0;

                if (is_last) begin
                    // ReLU activation
                    y         <= (raw_y > 0) ? raw_y : '0;
                    valid_out <= 1'b1;

                    // Flag that next input starts a new image (needs bias)
                    first_input <= 1'b1;
                    acc         <= '0;  // Will be overridden by first_input logic
                end
            end
        end
    end

endmodule