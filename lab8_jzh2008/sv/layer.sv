// layer.sv
module layer #(
    parameter DATA_WIDTH = 32,
    parameter N_INPUTS = 784,
    parameter N_NEURONS = 10,
    parameter QUANT_BITS = 14,
    parameter WEIGHTS_FILE = "layer_weights.txt"
) (
    input  logic                     clock,
    input  logic                     reset,
    input  logic [DATA_WIDTH-1:0]    x,
    input  logic                     valid_in,
    output logic                     ready_in,
    output logic [DATA_WIDTH-1:0]    y,
    output logic                     valid_out,
    input  logic                     ready_out
);
    // Weight and Bias ROM
    localparam TOTAL_WEIGHTS = N_NEURONS * N_INPUTS;
    localparam TOTAL_LINES = TOTAL_WEIGHTS + N_NEURONS;
    logic signed [DATA_WIDTH-1:0] rom [0:TOTAL_LINES-1];
    
    initial begin
        $readmemh(WEIGHTS_FILE, rom);
    end

    // Input Counter
    logic [$clog2(N_INPUTS)-1:0] in_count;
    logic is_last;
    assign is_last = (in_count == N_INPUTS - 1);

    always_ff @(posedge clock or posedge reset) begin
        if (reset) in_count <= 0;
        else if (valid_in) begin
            if (is_last) in_count <= 0;
            else in_count <= in_count + 1;
        end
    end

    // Weights for current cycle
    logic [DATA_WIDTH-1:0] current_weights [0:N_NEURONS-1];
    logic [DATA_WIDTH-1:0] neuron_biases [0:N_NEURONS-1];
    
    for (genvar i = 0; i < N_NEURONS; i++) begin
        assign current_weights[i] = rom[i*N_INPUTS + in_count];
        assign neuron_biases[i] = rom[TOTAL_WEIGHTS + i];
    end

    // Connections from neurons
    logic [DATA_WIDTH-1:0] neuron_outputs [0:N_NEURONS-1];
    logic [N_NEURONS-1:0]  neuron_valids;
    
    // Instantiate neurons
    genvar n;
    generate
        for (n = 0; n < N_NEURONS; n++) begin : gen_neurons
            neuron #(
                .DATA_WIDTH(DATA_WIDTH),
                .N_INPUTS(N_INPUTS),
                .QUANT_BITS(QUANT_BITS)
            ) u_neuron (
                .clock(clock),
                .reset(reset),
                .x(x),
                .w(current_weights[n]),
                .bias(neuron_biases[n]),
                .valid_in(valid_in),
                .is_last(is_last),
                .y(neuron_outputs[n]),
                .valid_out(neuron_valids[n])
            );
        end
    endgenerate

    // Serializer: Send neuron results one by one
    typedef enum logic [1:0] {IDLE, SENDING} state_t;
    state_t state;
    logic [$clog2(N_NEURONS)-1:0] out_count;
    logic [DATA_WIDTH-1:0] out_buffer [0:N_NEURONS-1];

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            out_count <= 0;
            valid_out <= 1'b0;
            y <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (&neuron_valids) begin
                        for (int j = 0; j < N_NEURONS; j++) out_buffer[j] <= neuron_outputs[j];
                        state <= SENDING;
                        out_count <= 0;
                        y <= neuron_outputs[0];
                        valid_out <= 1'b1;
                    end else begin
                        valid_out <= 1'b0;
                    end
                end
                
                SENDING: begin
                    if (ready_out) begin
                        if (out_count == N_NEURONS - 1) begin
                            state <= IDLE;
                            valid_out <= 1'b0;
                        end else begin
                            out_count <= out_count + 1;
                            y <= out_buffer[out_count + 1];
                            valid_out <= 1'b1;
                        end
                    end
                end
            endcase
        end
    end
    assign ready_in = 1'b1;
endmodule
