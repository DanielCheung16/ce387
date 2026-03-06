`define QUICK 1
`ifdef QUICK
module matmul #(
        parameter DATA_WIDTH = 32,
        parameter ADDR_WIDTH = 6,
        parameter MATRIX_WIDTH = 8,
        parameter ROUND=4
    ) (
        input  logic                  clock,
        input  logic                  reset,
        input  logic                  start,
        output logic                  done,
        input  logic [MATRIX_WIDTH/ROUND-1:0][DATA_WIDTH-1:0] x_dout,
        output logic [MATRIX_WIDTH/ROUND-1:0][ADDR_WIDTH-1:0] x_addr,//comb
        input  logic [MATRIX_WIDTH/ROUND-1:0][DATA_WIDTH-1:0] y_dout,
        output logic [MATRIX_WIDTH/ROUND-1:0][ADDR_WIDTH-1:0] y_addr,//comb
        output logic [DATA_WIDTH-1:0] z_din,
        output logic [ADDR_WIDTH-1:0] z_addr,
        output logic                  z_wr_en
    );
    localparam CNT_WIDTH = $clog2(MATRIX_WIDTH);
    localparam MUL_CNT_WIDTH = $clog2(ROUND)+1;

    typedef enum logic [1:0] {IDLE, PRE, MUL_ADD, FINI_ADD } state_t;
    state_t state, next_state;

    logic [DATA_WIDTH-1:0] mul_add_result,mul_add_result1;//wire
    logic [DATA_WIDTH-1:0] mul_add_result_0, mul_add_result_1, mul_add_result_2, mul_add_result_3;//reg
    logic [DATA_WIDTH-1:0] mul_add_result1_0, mul_add_result1_1, mul_add_result1_2, mul_add_result1_3;//reg
    logic [DATA_WIDTH-1:0] z_din_t, result0_t,result1_t;
    logic [DATA_WIDTH-1:0] z_addr_t;
    logic done_t, z_wr_en_t;
    logic [CNT_WIDTH-1:0] i_cnt, i_cnt_t, j_cnt, j_cnt_t;
    logic [MUL_CNT_WIDTH-1:0] mul_cnt, mul_cnt_t;

    logic [ADDR_WIDTH-1:0] i0,i1,j0,j1;
    logic is_done;


    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            done    <= 0;
            z_din   <= 0;
            z_addr  <= 0;
            z_wr_en <= 0;
            state <= IDLE;
            i_cnt <= 0;
            j_cnt <= 0;
            mul_cnt <= 0;
            mul_add_result_0 <= 0;
            mul_add_result_1 <= 0;
            mul_add_result_2 <= 0;
            mul_add_result_3 <= 0;
            mul_add_result1_0 <= 0;
            mul_add_result1_1 <= 0;
            mul_add_result1_2 <= 0;
            mul_add_result1_3 <= 0;
        end
        else begin
            done    <= done_t;
            z_din   <= z_din_t;
            z_addr  <= z_addr_t;
            z_wr_en <= z_wr_en_t;
            state <= next_state;
            i_cnt <= i_cnt_t;
            j_cnt <= j_cnt_t;
            mul_cnt <= mul_cnt_t;
            mul_add_result_3 <= mul_add_result_2;
            mul_add_result_2 <= mul_add_result_1;
            mul_add_result_1 <= mul_add_result_0;
            mul_add_result_0 <= mul_add_result;

            mul_add_result1_3 <= mul_add_result1_2;
            mul_add_result1_2 <= mul_add_result1_1;
            mul_add_result1_1 <= mul_add_result1_0;
            mul_add_result1_0 <= mul_add_result1;
        end
    end

    always_comb begin
        done_t = 0;
        z_din_t = z_din;
        z_addr_t = z_addr;
        // z_din_t = '0;
        // z_addr_t = '0;
        z_wr_en_t = 0;
        i_cnt_t = i_cnt;
        j_cnt_t = j_cnt;
        mul_cnt_t = mul_cnt;
        // i_cnt_t = '0;
        // j_cnt_t = '0;
        // mul_cnt_t = '0;
        x_addr = 0;
        y_addr = 0;
        // mul_add_result = 0;
        // mul_add_result1 = 0;
        next_state = IDLE;
        case (state)
            IDLE: begin
                if (start) begin
                    next_state = PRE;
                end
                else begin
                    next_state = IDLE;
                end
            end
            PRE: begin
                x_addr[0] = i0;
                x_addr[1] = i1;
                y_addr[0] = j0;
                y_addr[1] = j1;
                i_cnt_t = i_cnt;
                j_cnt_t = j_cnt;
                mul_cnt_t = mul_cnt+1;
                next_state = MUL_ADD;
            end
            MUL_ADD: begin
                if(mul_cnt<4) begin
                    mul_cnt_t = mul_cnt+1;
                    next_state = MUL_ADD;
                end
                else begin //mul_cnt == 3
                    mul_cnt_t = 0;
                    next_state = FINI_ADD;
                end
                x_addr[0] = i0;
                x_addr[1] = i1;
                y_addr[0] = j0;
                y_addr[1] = j1;
                i_cnt_t = i_cnt;
                j_cnt_t = j_cnt;
                // mul_add_result = (x_dout[0]*y_dout[0]);
                // mul_add_result1 = (x_dout[1]*y_dout[1]);
            end
            FINI_ADD: begin
                if (is_done) begin
                    done_t = 1;
                    next_state = IDLE;
                end
                else begin
                    if (j_cnt<7) begin
                        j_cnt_t = j_cnt+1;
                        i_cnt_t = i_cnt;
                    end
                    else begin
                        j_cnt_t = 0;
                        i_cnt_t = i_cnt+1;
                    end
                    next_state = PRE;
                end
                mul_cnt_t = 0;
                x_addr[0] = i0;
                x_addr[1] = i1;
                y_addr[0] = j0;
                y_addr[1] = j1;
                z_din_t = result0_t + result1_t;
                z_addr_t = {i_cnt,3'b000}+j_cnt;
                z_wr_en_t = 1;
            end
            default ;
        endcase
    end

    //prepare the data
    assign i0 = {i_cnt,3'b000} + {mul_cnt,1'b0};//mul_cnt*2
    assign i1 = i0 + 1;
    assign j0 = j_cnt + {mul_cnt,4'b0000}; //mul_cnt*16
    assign j1 = j0 + 8;
    //control
    assign is_done = (i_cnt==7)&&(j_cnt==7);
    //
    assign mul_add_result = (x_dout[0]*y_dout[0]);
    assign mul_add_result1 = (x_dout[1]*y_dout[1]);
    //for output z matrix
    assign result0_t = ((mul_add_result_3+mul_add_result_2)+(mul_add_result_1+mul_add_result_0));//should use 3 adder
    assign result1_t = ((mul_add_result1_3+mul_add_result1_2)+(mul_add_result1_1+mul_add_result1_0));//should use 3 adder
endmodule


// another design. make the mul and the first phase add in the same cycle (slower but reduce four 32-bits regs)
`else
module matmul #(
        parameter DATA_WIDTH = 32,
        parameter ADDR_WIDTH = 6,
        parameter MATRIX_WIDTH = 8,
        parameter ROUND=4
    ) (
        input  logic                  clock,
        input  logic                  reset,
        input  logic                  start,
        output logic                  done,
        input  logic [MATRIX_WIDTH/ROUND-1:0][DATA_WIDTH-1:0] x_dout,
        output logic [MATRIX_WIDTH/ROUND-1:0][ADDR_WIDTH-1:0] x_addr,//comb
        input  logic [MATRIX_WIDTH/ROUND-1:0][DATA_WIDTH-1:0] y_dout,
        output logic [MATRIX_WIDTH/ROUND-1:0][ADDR_WIDTH-1:0] y_addr,//comb
        output logic [DATA_WIDTH-1:0] z_din,
        output logic [ADDR_WIDTH-1:0] z_addr,
        output logic                  z_wr_en
    );
    localparam CNT_WIDTH = $clog2(MATRIX_WIDTH);
    localparam MUL_CNT_WIDTH = $clog2(ROUND)+1;

    typedef enum logic [1:0] {IDLE, PRE, MUL_ADD, FINI_ADD } state_t;
    state_t state, next_state;

    logic [DATA_WIDTH-1:0] mul_add_result;//wire
    logic [DATA_WIDTH-1:0] mul_add_result_0, mul_add_result_1, mul_add_result_2, mul_add_result_3;//reg
    logic [DATA_WIDTH-1:0] z_din_t;
    logic [DATA_WIDTH-1:0] z_addr_t;
    logic done_t, z_wr_en_t;
    logic [CNT_WIDTH-1:0] i_cnt, i_cnt_t, j_cnt, j_cnt_t;
    logic [MUL_CNT_WIDTH-1:0] mul_cnt, mul_cnt_t;

    logic [ADDR_WIDTH-1:0] i0,i1,j0,j1;
    logic is_done;


    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            done    <= 0;
            z_din   <= 0;
            z_addr  <= 0;
            z_wr_en <= 0;
            state <= IDLE;
            i_cnt <= 0;
            j_cnt <= 0;
            mul_cnt <= 0;
            mul_add_result_0 <= 0;
            mul_add_result_1 <= 0;
            mul_add_result_2 <= 0;
            mul_add_result_3 <= 0;
        end
        else begin
            done    <= done_t;
            z_din   <= z_din_t;
            z_addr  <= z_addr_t;
            z_wr_en <= z_wr_en_t;
            state <= next_state;
            i_cnt <= i_cnt_t;
            j_cnt <= j_cnt_t;
            mul_cnt <= mul_cnt_t;
            mul_add_result_3 <= mul_add_result_2;
            mul_add_result_2 <= mul_add_result_1;
            mul_add_result_1 <= mul_add_result_0;
            mul_add_result_0 <= mul_add_result;
        end
    end

    always_comb begin
        done_t = 0;
        z_din_t = 0;
        z_addr_t = 0;
        z_wr_en_t = 0;
        i_cnt_t = 0;
        j_cnt_t = 0;
        mul_cnt_t = 0;
        x_addr = 0;
        y_addr = 0;
        mul_add_result = 0;
        next_state = IDLE;
        case (state)
            IDLE: begin
                if (start) begin
                    next_state = PRE;
                end
                else begin
                    next_state = IDLE;
                end
            end
            PRE: begin
                x_addr[0] = i0;
                x_addr[1] = i1;
                y_addr[0] = j0;
                y_addr[1] = j1;
                i_cnt_t = i_cnt;
                j_cnt_t = j_cnt;
                mul_cnt_t = mul_cnt+1;
                next_state = MUL_ADD;
            end
            MUL_ADD: begin
                if(mul_cnt<4) begin
                    mul_cnt_t = mul_cnt+1;
                    next_state = MUL_ADD;
                end
                else begin //mul_cnt == 3
                    mul_cnt_t = 0;
                    next_state = FINI_ADD;
                end
                x_addr[0] = i0;
                x_addr[1] = i1;
                y_addr[0] = j0;
                y_addr[1] = j1;
                i_cnt_t = i_cnt;
                j_cnt_t = j_cnt;
                mul_add_result = (x_dout[0]*y_dout[0])+(x_dout[1]*y_dout[1]);
            end
            FINI_ADD: begin
                if (is_done) begin
                    done_t = 1;
                    next_state = IDLE;
                end
                else begin
                    if (j_cnt<7) begin
                        j_cnt_t = j_cnt+1;
                        i_cnt_t = i_cnt;
                    end
                    else begin
                        j_cnt_t = 0;
                        i_cnt_t = i_cnt+1;
                    end
                    next_state = PRE;
                end
                mul_cnt_t = 0;
                x_addr[0] = i0;
                x_addr[1] = i1;
                y_addr[0] = j0;
                y_addr[1] = j1;
                z_din_t = (mul_add_result_3+mul_add_result_2)+(mul_add_result_1+mul_add_result_0);//should use 3 adder
                z_addr_t = {i_cnt,3'b000}+j_cnt;
                z_wr_en_t = 1;
            end
            default ;
        endcase
    end

    //prepare the data
    assign i0 = {i_cnt,3'b000} + {mul_cnt,1'b0};//mul_cnt*2
    assign i1 = i0 + 1;
    assign j0 = j_cnt + {mul_cnt,4'b0000}; //mul_cnt*16
    assign j1 = j0 + 8;
    //control
    assign is_done = (i_cnt==7)&&(j_cnt==7);
endmodule
`endif
