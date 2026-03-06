module bit_reversal #(
    parameter DATA_WIDTH = 32,
    parameter N = 16
) (
    input  logic clk,
    input  logic reset,
    input  logic signed [DATA_WIDTH-1:0] in_re [0:N-1],
    input  logic signed [DATA_WIDTH-1:0] in_im [0:N-1],
    output logic signed [DATA_WIDTH-1:0] out_re [0:N-1],
    output logic signed [DATA_WIDTH-1:0] out_im [0:N-1]
);
    localparam log2N = $clog2(N);
    logic signed [DATA_WIDTH-1:0] next_out_re [0:N-1];
    logic signed [DATA_WIDTH-1:0] next_out_im [0:N-1];
    
    function [log2N-1:0] reverse_bits(input [log2N-1:0] in);
        integer k;
        for (k = 0; k< log2N; k = k +1 ) begin
            reverse_bits[k] = in[log2N-1-k];
        end
    endfunction

    generate
        for (genvar i = 0; i < N; i++) begin : rev_loop
            localparam [log2N-1:0] rev_idx = reverse_bits(i[log2N-1:0]);
            assign next_out_re[rev_idx] = in_re[i];
            assign next_out_im[rev_idx] = in_im[i];
        end
    endgenerate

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