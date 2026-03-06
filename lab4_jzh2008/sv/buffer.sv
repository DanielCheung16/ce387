module buffer
    (
        rst  ,
        clk      ,

        din      ,
        en,
        dout
    );

    // Parameters.
    parameter N = 3;  // Latency.
    parameter B = 8;  // Data width.

    // Ports.
    input          rst;
    input          clk;
    input [B-1:0]  din;
    input          en;
    output   [B-1:0]  dout [0:2];

    // Shift register.
    reg [B-1:0] shift_r [0:N-1];

    generate
        genvar i;
        for (i=1; i<N; i=i+1) begin : GEN_reg

            /*************/
            /* Registers */
            /*************/
            always @(posedge clk or posedge rst) begin
                if (rst) begin
                    // Shift register.
                    shift_r  [i]   <= 0;
                end
                else if(en) begin
                    // Shift register.
                    shift_r  [i] <= shift_r[i-1];
                end
                else begin
                    shift_r  [i] <= shift_r[i];
                end
            end
        end
    endgenerate

    /*************/
    /* Registers */
    /*************/
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Shift register.
            shift_r  [0]   <= 0;
        end
        else if(en) begin
            // Shift register.
            shift_r  [0] <= din;
        end
        else begin
            shift_r  [0] <= shift_r  [0];
        end
    end

    // Output.
    assign dout[2] = shift_r[N-1];
    assign dout[1] = shift_r[N-2];
    assign dout[0] = shift_r[N-3];

endmodule

