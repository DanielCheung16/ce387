module subtract #(
        parameter THRESHOLD = 50
    )(
        input  logic        clock,
        input  logic        reset,
        output logic        img_in_rd_en,
        input  logic        img_in_empty,
        input  logic [7:0]  img_in_dout,
        output logic        base_in_rd_en,
        input  logic        base_in_empty,
        input  logic [7:0]  base_in_dout,
        output logic        out_wr_en,
        input  logic        out_full,
        output logic [7:0]  out_din
    );
    typedef enum logic [0:0] { s0, s1 } state_type;
    state_type state, next_state;

    logic [7:0] subs_result, subs_result_t0;
    logic is_img_bigger;

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state <= s0;
            subs_result <= '0;
        end
        else begin
            state <= next_state;
            subs_result <= subs_result_t0;
        end
    end

    always_comb begin
        img_in_rd_en = 1'b0;
        base_in_rd_en = 1'b0;
        out_wr_en = 1'b0;
        subs_result_t0 = subs_result;
        //subs_result_t0 = '0;
        next_state = state;
        case (state)
            s0: begin
                if(img_in_empty==1'b0 && base_in_empty==1'b0 && out_full==1'b0) begin
                    if(is_img_bigger) begin
                        subs_result_t0 = $unsigned(img_in_dout) - $unsigned(base_in_dout);
                    end
                    else begin
                        subs_result_t0 = $unsigned(base_in_dout) - $unsigned(img_in_dout);
                    end
                    img_in_rd_en = 1'b1;
                    base_in_rd_en = 1'b1;
                    next_state = s1;
                end
            end
            s1: begin
                if (out_full == 1'b0) begin
                    out_wr_en = 1'b1;
                    next_state = s0;
                end
            end
            default:
                ;
        endcase
    end

    assign is_img_bigger = ($unsigned(img_in_dout)>$unsigned(base_in_dout)) ? 1'b1 : 1'b0;
    //assing subs_result_t0 = is_img_bigger? ($unsigned(img_in_dout) - $unsigned(base_in_dout)): ($unsigned(base_in_dout) - $unsigned(img_in_dout));
    assign out_din = ($unsigned(subs_result) > THRESHOLD)? 8'hff : 8'h00 ;
    //assign out_din = subs_result;
endmodule
