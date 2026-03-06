module p2s_buffer #(
    parameter DATA_WIDTH = 32,
    parameter N = 16
) (
    input  logic clk,
    input  logic reset,
    input  logic data_valid,
    input  logic signed [DATA_WIDTH-1:0] in_re [0:N-1],
    input  logic signed [DATA_WIDTH-1:0] in_im [0:N-1],
    output logic out_valid,
    output logic signed [DATA_WIDTH-1:0] out_re,
    output logic signed [DATA_WIDTH-1:0] out_im,
    input  logic out_ready
);

    localparam CNT_W = $clog2(N);

    logic [CNT_W-1:0]            count;
    logic                        active;
    logic signed [DATA_WIDTH-1:0] buf_re [0:N-1];
    logic signed [DATA_WIDTH-1:0] buf_im [0:N-1];

    // out_valid is combinational: high whenever we are actively serializing
    assign out_valid = active;
    assign out_re    = buf_re[count];
    assign out_im    = buf_im[count];

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            count  <= '0;
            active <= 1'b0;
            for (int i = 0; i < N; i++) begin
                buf_re[i] <= '0;
                buf_im[i] <= '0;
            end
        end else begin
            if (data_valid && !active) begin
                // Idle: start a new serialization block
                buf_re <= in_re;
                buf_im <= in_im;
                count  <= '0;
                active <= 1'b1;
            end else if (active && out_ready) begin
                if (count == CNT_W'(N-1)) begin
                    // Last sample being output now
                    if (data_valid) begin
                        // Next block ready: seamlessly latch it and stay active
                        buf_re <= in_re;
                        buf_im <= in_im;
                        count  <= '0;
                        // active stays 1'b1, no interruption
                    end else begin
                        // No new block: go idle
                        active <= 1'b0;
                        count  <= '0;
                    end
                end else begin
                    count <= count + 1'b1;
                end
            end
        end
    end

endmodule

