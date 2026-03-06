module s2p_buffer #(
    parameter DATA_WIDTH = 32,
    parameter N = 16
) (
    input  logic clk,
    input  logic reset,
    input  logic in_valid,
    input  logic signed [DATA_WIDTH-1:0] in_re,
    input  logic signed [DATA_WIDTH-1:0] in_im,
    output logic ready, 
    output logic signed [DATA_WIDTH-1:0] out_re [0:N-1],
    output logic signed [DATA_WIDTH-1:0] out_im [0:N-1],
    output logic data_valid // Pulse when a block is ready
);
    localparam log2N = $clog2(N);

    logic [log2N - 1:0] count;
    logic ping_pong; // 0 for ping, 1 for pong

    logic signed [DATA_WIDTH-1:0] ping_re [0:N-1];
    logic signed [DATA_WIDTH-1:0] ping_im [0:N-1];
    logic signed [DATA_WIDTH-1:0] pong_re [0:N-1];
    logic signed [DATA_WIDTH-1:0] pong_im [0:N-1];

    assign ready = 1'b1;// Always ready unless we use backpressure

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= '0;
            ping_pong <= '0;
            data_valid <= '0;
            for (int i = 0; i < N; i++) begin
                ping_re[i] <= '0; ping_im[i] <= '0;
                pong_re[i] <= '0; pong_im[i] <= '0;
                out_re[i] <= '0; out_im[i] <= '0;
            end
        end else begin
            data_valid <= 1'b0;
            if (in_valid) begin
                if (!ping_pong) begin
                    ping_re[count] <= in_re;
                    ping_im[count] <= in_im;
                end else begin
                    pong_re[count] <= in_re;
                    pong_im[count] <= in_im;
                end

                if (count == N-1) begin
                    count <= '0;
                    ping_pong <= ~ping_pong;
                    data_valid <= 1'b1;
                    if (!ping_pong) begin
                        // Need to catch the last sample being written right now
                        out_re <= ping_re; 
                        out_re[N-1] <= in_re; // Patch the last one
                        out_im <= ping_im;
                        out_im[N-1] <= in_im;
                    end else begin
                        out_re <= pong_re;
                        out_re[N-1] <= in_re;
                        out_im <= pong_im;
                        out_im[N-1] <= in_im;
                    end
                end else begin
                    count <= count + 1;
                end
            end
        end
    end

endmodule
