module fibonacci(
        input logic clk,
        input logic reset,
        input logic [15:0] din,
        input logic start,
        output logic [15:0] dout,
        output logic done );

    // TODO: Add local logic signals
    typedef enum logic [1:0] {IDLE,RUN,DONE} state_t;
    state_t state, next_state;
    logic [15:0] cnt, t_cnt, result, t_result2, t_result0, t_result1;
    logic t_done;

    logic is_01, is_run;

    always_ff @(posedge clk, posedge reset) begin
        if ( reset == 1'b1 ) begin
            // TODO: Implement reset signals
            dout <= 0;
            done <= 0;
            state <= IDLE;
            cnt <= 0;
        end
        else begin
            // TODO: Implement clocked signals
            state <= next_state;
            done <= t_done;
            dout <= result;
            t_result2 <= t_result1;
            t_result1 <= t_result0;
            cnt <= t_cnt;
        end
    end

    always_comb begin
        case (state)
            // TODO: Implement FSM
            IDLE: begin
                if (is_01) begin
                    next_state = DONE;
                    t_result0 = 16'b0;
                end
                else if ( is_run) begin
                    next_state = RUN;
                    t_result0 = 16'b1;
                end
                else begin
                    next_state = IDLE;
                    t_result0 = 16'b0;
                end
                t_done = 0;
                t_cnt = din;
                result = 16'b0;
            end
            RUN: begin
                if (cnt>2) begin
                    next_state = RUN;
                end
                else begin
                    next_state = DONE;
                end
                t_result0 = t_result2+t_result1;
                t_cnt = cnt - 1;
                t_done = 0;
                result = 16'b0;
            end
            DONE: begin
                if (din>1) begin
                    result = t_result1;
                end
                else begin
                    result = din;
                end
                t_done = 1;
                next_state = IDLE;
                t_result0 = 16'b0;
                t_cnt = 0;
            end
            default: begin
                t_done = 1;
                next_state = IDLE;
                t_result0 = 16'b0;
                t_cnt = 0;
                result = 16'b0;
            end
        endcase
    end

    assign is_01 = (start == 1'b1)&&(din==16'b0||din==16'b1);
    assign is_run = (start == 1'b1)&&(din>1);
endmodule
