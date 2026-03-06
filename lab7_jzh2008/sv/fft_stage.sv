module fft_stage #(
    parameter DATA_WIDTH = 32,
    parameter N = 16,
    parameter STAGE = 0 // 0 to log2(N)-1
) (
    input  logic clk,
    input  logic reset,
    input  logic signed [DATA_WIDTH-1:0] in_re [0:N-1],
    input  logic signed [DATA_WIDTH-1:0] in_im [0:N-1],
    // Twiddle factors for this specific stage: there are 2^STAGE twiddles
    input  logic signed [DATA_WIDTH-1:0] w_re [0:(1 << STAGE)-1],
    input  logic signed [DATA_WIDTH-1:0] w_im [0:(1 << STAGE)-1],
    output logic signed [DATA_WIDTH-1:0] out_re [0:N-1],
    output logic signed [DATA_WIDTH-1:0] out_im [0:N-1]
);

    localparam D = 1 << STAGE; // Step / 2
    localparam STEP = 1 << (STAGE + 1);

    logic signed [DATA_WIDTH-1:0] next_out_re [0:N-1];
    logic signed [DATA_WIDTH-1:0] next_out_im [0:N-1];

    generate
        for (genvar i = 0; i < N; i += STEP) begin : block_loop
            for (genvar j = 0; j < D; j++) begin : butterfly_loop
                butterfly #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .BITS(14)
                ) bf_inst (
                    .clk(clk),
                    .reset(reset),
                    .in1_re(in_re[i + j]),
                    .in1_im(in_im[i + j]),
                    .in2_re(in_re[i + j + D]),
                    .in2_im(in_im[i + j + D]),
                    .w_re(w_re[j]),
                    .w_im(w_im[j]),
                    .out1_re(next_out_re[i + j]),
                    .out1_im(next_out_im[i + j]),
                    .out2_re(next_out_re[i + j + D]),
                    .out2_im(next_out_im[i + j + D])
                );
            end
        end
    endgenerate

    // Pipeline registers
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (int k = 0; k < N; k++) begin
                out_re[k] <= '0;
                out_im[k] <= '0;
            end
        end else begin
            out_re <= next_out_re;
            out_im <= next_out_im;
        end
    end

endmodule
