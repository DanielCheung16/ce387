module fft_top #(
    parameter DATA_WIDTH = 32,
    parameter N = 16
) (
    input  logic clk,
    input  logic reset,
    // Input interface
    input  logic in_valid,
    input  logic signed [DATA_WIDTH-1:0] in_re,
    input  logic signed [DATA_WIDTH-1:0] in_im,
    output logic in_ready,
    // Output interface
    output logic out_valid,
    output logic signed [DATA_WIDTH-1:0] out_re,
    output logic signed [DATA_WIDTH-1:0] out_im,
    input  logic out_ready
);
    localparam log2N = $clog2(N);
    localparam EXTRA_DELAY_BUTTERFLY = 3;
    localparam VALID_DELAY = log2N + 1 + log2N*EXTRA_DELAY_BUTTERFLY;

    // --- Twiddle Factor ROM ---
    // Total twiddles for N=512 is 1+2+4+...+256 = 511
    logic signed [DATA_WIDTH-1:0] global_w_re [0:510];
    logic signed [DATA_WIDTH-1:0] global_w_im [0:510];

    initial begin
        // Path relative to the simulation execution directory (sim/)
        $readmemh("../sim/twiddle_re.mem", global_w_re);
        $readmemh("../sim/twiddle_im.mem", global_w_im);
    end

    // --- Internal Connections ---
    logic signed [DATA_WIDTH-1:0] s2p_re [0:N-1], s2p_im [0:N-1];
    logic s2p_valid;

    logic signed [DATA_WIDTH-1:0] bit_rev_re [0:N-1], bit_rev_im [0:N-1];
    
    // 2D Array for stage-to-stage connections
    logic signed [DATA_WIDTH-1:0] stage_re [0:log2N][0:N-1];
    logic signed [DATA_WIDTH-1:0] stage_im [0:log2N][0:N-1];

    // valid_pipe must delay s2p_valid by (1 bit_reversal + log2N fft_stage) = log2N+1 cycles
    logic valid_pipe [0:VALID_DELAY];

    // --- Modules ---

    s2p_buffer #(.DATA_WIDTH(DATA_WIDTH), .N(N)) s2p_inst (
        .clk(clk), .reset(reset),
        .in_valid(in_valid), .in_re(in_re), .in_im(in_im),
        .ready(in_ready),
        .out_re(s2p_re), .out_im(s2p_im),
        .data_valid(s2p_valid)
    );

    bit_reversal #(.DATA_WIDTH(DATA_WIDTH), .N(N)) brev_inst (
        .clk(clk), .reset(reset),
        .in_re(s2p_re), .in_im(s2p_im),
        .out_re(bit_rev_re), .out_im(bit_rev_im)
    );

    // Initial connection from Bit Reversal to Stage 0
    assign stage_re[0] = bit_rev_re;
    assign stage_im[0] = bit_rev_im;

    generate
        for (genvar s = 0; s < log2N; s = s + 1) begin : fft_stage_loop
            // Calculate twiddle offset for this stage: 2^s - 1
            localparam int offset = (1 << s) - 1;
            localparam int num_w = (1 << s);

            fft_stage #(
                .DATA_WIDTH(DATA_WIDTH),
                .N(N),
                .STAGE(s)
            ) stage_inst (
                .clk(clk),
                .reset(reset),
                .in_re(stage_re[s]),
                .in_im(stage_im[s]),
                .w_re(global_w_re[offset +: num_w]),
                .w_im(global_w_im[offset +: num_w]),
                .out_re(stage_re[s+1]),
                .out_im(stage_im[s+1])
            );
        end
    endgenerate

    p2s_buffer #(.DATA_WIDTH(DATA_WIDTH), .N(N)) p2s_inst (
        .clk(clk), .reset(reset),
        .data_valid(valid_pipe[VALID_DELAY]),
        .in_re(stage_re[log2N]), .in_im(stage_im[log2N]),
        .out_valid(out_valid), .out_re(out_re), .out_im(out_im),
        .out_ready(out_ready)
    );

    // --- Valid Signal Pipeline ---
    // Delay s2p_valid by (1 bit_reversal + log2N stages) cycles = log2N+1 total
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (int k = 0; k <= VALID_DELAY; k++) valid_pipe[k] <= 1'b0;
        end else begin
            valid_pipe[0] <= s2p_valid;
            for (int k = 1; k <= VALID_DELAY; k++) begin
                valid_pipe[k] <= valid_pipe[k-1];
            end
        end
    end

endmodule
