module butterfly #(
    parameter DATA_WIDTH = 32,
    parameter BITS = 14
) (
    input  logic clk,
    input  logic reset,
    input  logic signed [DATA_WIDTH-1:0] in1_re, in1_im,
    input  logic signed [DATA_WIDTH-1:0] in2_re, in2_im,
    input  logic signed [DATA_WIDTH-1:0] w_re,   w_im,
    output logic signed [DATA_WIDTH-1:0] out1_re, out1_im,
    output logic signed [DATA_WIDTH-1:0] out2_re, out2_im
);

    // Intermediate products (64-bit to prevent overflow during multiplication)
    logic signed [2*DATA_WIDTH-1:0] prod1, prod2, prod3, prod4;
    logic signed [2*DATA_WIDTH-1:0] prod1_q, prod2_q, prod3_q, prod4_q;
    logic signed [DATA_WIDTH-1:0] v_re, v_im;
    logic signed [DATA_WIDTH-1:0] in1_re_r [0:2];
    logic signed [DATA_WIDTH-1:0] in1_im_r [0:2];

    // quantization constant
    localparam signed [DATA_WIDTH:0] QUANT_VAL_HALF = (1 << (BITS - 1));

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            prod1 <= '0;
            prod2 <= '0;
            prod3 <= '0;
            prod4 <= '0;
            prod1_q <= '0;
            prod2_q <= '0;
            prod3_q <= '0;
            prod4_q <= '0;
            v_re <= '0;
            v_im <= '0;

        end else begin
        // w * in2
        prod1 <= w_re * in2_re;
        prod2 <= w_im * in2_im;
        prod3 <= w_re * in2_im;
        prod4 <= w_im * in2_re;

        // DEQUANTIZE_I: (val + QUANT_VAL/2) / QUANT_VAL
        // Arithmetic right shift approximates integer division for positive values.
        // For maximum compatibility with C, use >>> (arithmetic shift).
        prod1_q <= (prod1 + QUANT_VAL_HALF)>=0? (prod1 + QUANT_VAL_HALF) >>> BITS : -(-(prod1 + QUANT_VAL_HALF) >>> BITS);
        prod2_q <= (prod2 + QUANT_VAL_HALF)>=0? (prod2 + QUANT_VAL_HALF) >>> BITS : -(-(prod2 + QUANT_VAL_HALF) >>> BITS);
        prod3_q <= (prod3 + QUANT_VAL_HALF)>=0? (prod3 + QUANT_VAL_HALF) >>> BITS : -(-(prod3 + QUANT_VAL_HALF) >>> BITS);
        prod4_q <= (prod4 + QUANT_VAL_HALF)>=0? (prod4 + QUANT_VAL_HALF) >>> BITS : -(-(prod4 + QUANT_VAL_HALF) >>> BITS);

        v_re <= prod1_q - prod2_q;
        v_im <= prod3_q + prod4_q;
        end
    end

    always_ff @( posedge clk or posedge reset ) begin : blockName
        if (reset) begin
            for (int k = 0; k < 3; k++) begin
                in1_re_r[k] <= '0;
                in1_im_r[k] <= '0;
            end
        end else begin
            for (int k = 1; k < 3; k++) begin
                in1_re_r[k] <= in1_re_r[k-1];
                in1_im_r[k] <= in1_im_r[k-1];
            end
            in1_re_r[0] <= in1_re;
            in1_im_r[0] <= in1_im;
        end
    end

    assign out1_re = in1_re_r[2] + v_re[DATA_WIDTH-1:0];
    assign out1_im = in1_im_r[2] + v_im[DATA_WIDTH-1:0];
    assign out2_re = in1_re_r[2] - v_re[DATA_WIDTH-1:0];
    assign out2_im = in1_im_r[2] - v_im[DATA_WIDTH-1:0];
endmodule
