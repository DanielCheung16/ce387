module highlight (
        input  logic        clock,
        input  logic        reset,
        output logic        sub_in_rd_en,
        input  logic        sub_in_empty,
        input  logic [7:0]  sub_in_dout,
        output logic        origin_in_rd_en,
        input  logic        origin_in_empty,
        input  logic [23:0]  origin_in_dout,
        output logic        out_wr_en,
        input  logic        out_full,
        output logic [23:0]  out_din
    );
    typedef enum logic [0:0] { s0, s1 } state_type;
    state_type state, next_state;

    logic [23:0] result, result_t0;

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state <= s0;
            result <= '0;
        end
        else begin
            state <= next_state;
            result <= result_t0;
        end
    end

    always_comb begin
        sub_in_rd_en = 1'b0;
        origin_in_rd_en = 1'b0;
        out_wr_en = 1'b0;
        result_t0 = result;
        next_state = state;
        case (state)
            s0: begin
                if (!sub_in_empty && !origin_in_empty && !out_full) begin
                    sub_in_rd_en = 1'b1;
                    origin_in_rd_en = 1'b1;
                    result_t0 = (&sub_in_dout) ? 24'h0000ff : origin_in_dout;
                    next_state = s1;
                end
            end
            s1: begin
                if(!out_full) begin
                    out_wr_en = 1'b1;
                    next_state = s0;
                end
            end
            default:
                ;
        endcase
    end

    //assign result_t0 = (&sub_in_dout) ? 24'hff0000 : origin_in_dout;
    assign out_din = result;

endmodule
