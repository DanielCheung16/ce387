// argmax.sv
module argmax #(
    parameter DATA_WIDTH = 32,
    parameter N_CLASSES = 10
) (
    input  logic                     clock,
    input  logic                     reset,
    input  logic [DATA_WIDTH-1:0]    x,
    input  logic                     valid_in,
    output logic [$clog2(N_CLASSES)-1:0] best_class,
    output logic [DATA_WIDTH-1:0]    max_val,
    output logic                     valid_out
);
    logic signed [DATA_WIDTH-1:0] current_max;
    logic [$clog2(N_CLASSES)-1:0] current_index;
    logic [$clog2(N_CLASSES)-1:0] counter;

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            current_max <= 'sh80000000;
            current_index <= 0;
            counter <= 0;
            valid_out <= 1'b0;
            best_class <= 0;
            max_val <= 0;
        end else begin
            if (valid_in) begin
                // Compare with current max
                // If it's the first element (counter==0), or greater than max
                if (counter == 0 || $signed(x) > current_max) begin
                    current_max <= $signed(x);
                    current_index <= counter;
                end
                
                if (counter == N_CLASSES - 1) begin
                    counter <= 0;
                    // Output the final result
                    best_class <= (counter == 0 || $signed(x) > current_max) ? counter : current_index;
                    max_val <= (counter == 0 || $signed(x) > current_max) ? $signed(x) : current_max;
                    valid_out <= 1'b1;
                    // Reset max for next prediction
                    current_max <= 'sh80000000;
                end else begin
                    counter <= counter + 1;
                    valid_out <= 1'b0;
                end
            end else begin
                valid_out <= 1'b0;
            end
        end
    end

endmodule
