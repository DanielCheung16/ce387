`define FAST_CORDIC
`ifdef FAST_CORDIC
module cordic #(
    parameter FIFO_BUFFER_SIZE = 16
) (
    input  logic                  clock,
    input  logic                  reset,

    output logic                   in_rd_en,
    input  logic                   in_empty,
    input  logic signed [32-1:0]   in_dout,

    // output FIFO（from fifo_ctrl write port）
    output logic                   out_wr_en,
    output logic [16-1:0]          sin_out,
    output logic [16-1:0]          cos_out,
    input  logic                   out_full
);
    localparam logic signed [15:0] CORDIC_1K = 16'h26dd;
    localparam logic signed [32-1:0] PI = 32'h0000c90f;
    localparam logic signed [32-1:0] TWO_PI = 32'h0001921f;
    localparam logic signed [32-1:0] HALF_PI = 32'h00006487;
    //for the arctan:
    localparam logic [15:0] C [0:15] = '{
        16'h3243, 16'h1DAC, 16'h0FAD, 16'h07F5,
        16'h03FE, 16'h01FF, 16'h00FF, 16'h007F,
        16'h003F, 16'h001F, 16'h000F, 16'h0007,
        16'h0003, 16'h0001, 16'h0000, 16'h0000
    };

    logic signed [15:0] x [0:17];
    logic signed [15:0] y [0:17];
    logic signed [15:0] z [0:15];
    logic signed [31:0] r [0:1];
    logic signed [15:0] x_c, y_c;
    logic signed [31:0] r_c;
    logic signed [31:0] in_dout_reg;
    logic signed [31:0] in_dout_reg_d1; // Pipeline register for in_dout_reg
    logic is_pos_pi, is_neg_pi;        // Comparison results (combinatorial)
    logic is_pos_pi_reg, is_neg_pi_reg;// Registered comparison results
    logic signed [15:0] x_pre, y_pre;  // Pipeline registers for x/y
    logic [19:0] emptyn_r;             // Increased width due to extra pipeline stage
    logic is_neg;

    assign x_c = CORDIC_1K;
    assign y_c = 16'd0; 
    
    // Stage 1: Comparisons and Data Registering
    assign is_pos_pi = ($signed(in_dout_reg) > $signed(PI));
    assign is_neg_pi = ($signed(in_dout_reg) < -$signed(PI));

    // Stage 2: Calculate r_c based on registered comparison results
    assign r_c =    (is_pos_pi_reg) ? in_dout_reg_d1 - TWO_PI:
                    (is_neg_pi_reg) ? in_dout_reg_d1 + TWO_PI:
                    in_dout_reg_d1;

    assign is_neg = r[1][31];

    always_ff @(posedge clock or posedge reset) begin
        if(reset) begin
            x[0] <= '0;
            x[1] <= '0;
            y[0] <= '0;
            y[1] <= '0;
            r[0] <= '0;
            r[1] <= '0;
            in_dout_reg <= '0;
            in_dout_reg_d1 <= '0;
            is_pos_pi_reg <= '0;
            is_neg_pi_reg <= '0;
            x_pre <= '0;
            y_pre <= '0;
        end else begin
            in_dout_reg <= in_dout;
            
            // Pipeline stage 1: Save data and delay x/y
            in_dout_reg_d1 <= in_dout_reg;
            is_pos_pi_reg <= is_pos_pi;
            is_neg_pi_reg <= is_neg_pi;
            x_pre <= x_c;
            y_pre <= y_c;

            // Pipeline stage 2: Use r_c computed from registered inputs
            x[0] <= x_pre;
            y[0] <= y_pre;
            
            r[0] <= r_c;
            if ($signed(r[0]) > $signed(HALF_PI)) begin
                x[1] <= -x[0];
                r[1] <= r[0] - PI;
            end else if ($signed(r[0]) < -$signed(HALF_PI)) begin
                x[1] <= -x[0];
                r[1] <= r[0] + PI;
            end else begin
                x[1] <= x[0];
                r[1] <= r[0];
            end
            y[1] <= y[0];
        end
    end

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            x[2] <= '0;
            y[2] <= '0;
            z[0] <= '0;
        end else begin
            if (is_neg) begin
                x[2] <= x[1] + y[1];
                y[2] <= y[1] - x[1];
                z[0] <= r[1][15:0] + $signed(C[0]);
            end else begin
                x[2] <= x[1] - y[1];
                y[2] <= y[1] + x[1];
                z[0] <= r[1][15:0] - $signed(C[0]);
            end
        end
    end

    genvar k;
    generate
        for (k = 1; k < 16; k++) begin : stage
            localparam k2 = k+2;
            always_ff @(posedge clock or posedge reset) begin
                if (reset) begin
                    x[k2] <= '0;
                    y[k2] <= '0;
                    z[k]  <= '0;
                end else begin  
                    if (z[k-1][15]) begin
                        x[k2] <= x[k2-1] + (y[k2-1] >>> k);
                        y[k2] <= y[k2-1] - (x[k2-1] >>> k);
                        z[k] <= z[k-1] + $signed(C[k]);
                    end else begin
                        x[k2] <= x[k2-1] - (y[k2-1] >>> k);
                        y[k2] <= y[k2-1] + (x[k2-1] >>> k);
                        z[k] <= z[k-1] - $signed(C[k]);
                    end
                end
            end
        end
    endgenerate

    assign cos_out = x[17];
    assign sin_out = y[17];

    //control signals
    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            emptyn_r <= '0;
        end else begin
            emptyn_r <= {emptyn_r[18:0], !in_empty};
        end
    end

    assign in_rd_en = !in_empty;

    assign out_wr_en = !out_full&emptyn_r[19];
endmodule
`else
module cordic #(
    parameter FIFO_BUFFER_SIZE = 16
) (
    input  logic                  clock,
    input  logic                  reset,

    output logic                   in_rd_en,
    input  logic                   in_empty,
    input  logic signed [32-1:0]   in_dout,

    // output FIFO（from fifo_ctrl write port）
    output logic                   out_wr_en,
    output logic [16-1:0]          sin_out,
    output logic [16-1:0]          cos_out,
    input  logic                   out_full
);
    localparam logic signed [15:0] CORDIC_1K = 16'h26dd;
    localparam logic signed [32-1:0] PI = 32'h0000c90f;
    localparam logic signed [32-1:0] TWO_PI = 32'h0001921f;
    localparam logic signed [32-1:0] HALF_PI = 32'h00006487;
    //for the arctan:
    localparam logic [15:0] C [0:15] = '{
        16'h3243, 16'h1DAC, 16'h0FAD, 16'h07F5,
        16'h03FE, 16'h01FF, 16'h00FF, 16'h007F,
        16'h003F, 16'h001F, 16'h000F, 16'h0007,
        16'h0003, 16'h0001, 16'h0000, 16'h0000
    };

    logic signed [15:0] x [0:17];
    logic signed [15:0] y [0:17];
    logic signed [15:0] z [0:15];
    logic signed [31:0] r [0:1];
    logic signed [15:0] x_c, y_c;
    logic signed [31:0] r_c;
    logic [17:0] emptyn_r;
    logic is_neg;

    assign x_c = CORDIC_1K;
    assign y_c = 16'd0; 
    assign r_c =    ($signed(in_dout) > $signed(PI)) ? in_dout - TWO_PI:
                    ($signed(in_dout) < -$signed(PI))? in_dout + TWO_PI:
                    in_dout;
    assign is_neg = r[1][31];

    always_ff @(posedge clock or posedge reset) begin
        if(reset) begin
            x[0] <= '0;
            x[1] <= '0;
            y[0] <= '0;
            y[1] <= '0;
            r[0] <= '0;
            r[1] <= '0;
        end else begin
            x[0] <= x_c;
            y[0] <= y_c;
            r[0] <= r_c;
            if ($signed(r_c) > $signed(HALF_PI)) begin
                x[1] <= -x_c;
                r[1] <= r_c - PI;
            end else if ($signed(r_c) < -$signed(HALF_PI)) begin
                x[1] <= -x_c;
                r[1] <= r_c + PI;
            end else begin
                x[1] <= x_c;
                r[1] <= r_c;
            end
            y[1] <= y_c;
        end
    end

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            x[2] <= '0;
            y[2] <= '0;
            z[0] <= '0;
        end else begin
            if (is_neg) begin
                x[2] <= x[1] + y[1];
                y[2] <= y[1] - x[1];
                z[0] <= r[1][15:0] + $signed(C[0]);
            end else begin
                x[2] <= x[1] - y[1];
                y[2] <= y[1] + x[1];
                z[0] <= r[1][15:0] - $signed(C[0]);
            end
        end
    end

    genvar k;
    generate
        for (k = 1; k < 16; k++) begin : stage
            localparam k2 = k+2;
            always_ff @(posedge clock or posedge reset) begin
                if (reset) begin
                    x[k2] <= '0;
                    y[k2] <= '0;
                    z[k]  <= '0;
                end else begin  
                    if (z[k-1][15]) begin
                        x[k2] <= x[k2-1] + (y[k2-1] >>> k);
                        y[k2] <= y[k2-1] - (x[k2-1] >>> k);
                        z[k] <= z[k-1] + $signed(C[k]);
                    end else begin
                        x[k2] <= x[k2-1] - (y[k2-1] >>> k);
                        y[k2] <= y[k2-1] + (x[k2-1] >>> k);
                        z[k] <= z[k-1] - $signed(C[k]);
                    end
                end
            end
        end
    endgenerate

    assign cos_out = x[17];
    assign sin_out = y[17];

    //control signals
    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            emptyn_r <= '0;
        end else begin
            emptyn_r <= {emptyn_r[16:0], !in_empty};
        end
    end

    assign in_rd_en = !in_empty;

    assign out_wr_en = !out_full&emptyn_r[17];
endmodule

`endif
