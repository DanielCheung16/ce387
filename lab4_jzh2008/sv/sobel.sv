//`define SOBEL_REAL 1
`define OPT 1
`ifdef OPT
module sobel #(
        parameter PIC_WIDTH = 720,
        parameter PIC_HEIGHT = 540,
        parameter DATA_WIDTH = 8
    ) (
        input   logic                   clock,
        input   logic                   reset,
        output logic                    in_rd_en,
        input  logic                    in_empty,
        input  logic [DATA_WIDTH-1:0]   in_dout,
        output logic                    out_wr_en,
        input  logic                    out_full,
        output logic [DATA_WIDTH-1:0]   out_din
    );
    localparam X_WIDTH = $clog2(PIC_WIDTH);
    localparam Y_WIDTH = $clog2(PIC_HEIGHT);
    //FSM
    //s0: load the first 720+1 (write 0)
    //s1: load another 720+1 but not write
    //s2: compute and load
    //s3: wirte the result
    //s4: change row, need load 2(write 0)
    //s5: not load but write the last 721 (write 0)

    typedef enum logic [2:0] { s0, s1, s2, s3, s4, s5 } state_types;
    state_types state, next_state;
    //-------------------internal signals------------------------
    //the counter for the pixels
    logic [X_WIDTH-1:0] x_index;
    logic [Y_WIDTH-1:0] y_index;
    logic [X_WIDTH-1:0] x_t;
    logic [Y_WIDTH-1:0] y_t;
    logic [X_WIDTH-1:0] x_updata;
    logic [Y_WIDTH-1:0] y_updata;

    // output declaration of shifters
    logic [DATA_WIDTH-1:0] dout0_t [0:2];
    logic [DATA_WIDTH-1:0] dout0 [0:2];
    logic [DATA_WIDTH-1:0] dout1 [0:2];
    logic [DATA_WIDTH-1:0] dout2 [0:2];

    logic [10:0] sb;
    logic [9:0] add_h0, add_h1;
    logic [9:0] add_v0, add_v1;
    logic [9:0] add_h0_r, add_h1_r; //regs
    logic [9:0] add_v0_r, add_v1_r; //regs
    logic [9:0] abs_h, abs_v;
    logic is_pic_edge;
    //-------------------   buffers      ------------------------
    buffer #(
               .N 	(3  ),
               .B 	(DATA_WIDTH ))
           shifts0(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(in_dout   ),
               .en      (in_rd_en),
               .dout 	(dout0_t  )
           );
    buffer #(
               .N 	(PIC_WIDTH  ),
               .B 	(DATA_WIDTH ))
           shifts1(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(dout0[2]   ),
               .en      (in_rd_en),
               .dout 	(dout1  )
           );

    buffer #(
               .N 	(PIC_WIDTH  ),
               .B 	(DATA_WIDTH ))
           shifts2(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(dout1[2]   ),
               .en      (in_rd_en),
               .dout 	(dout2  )
           );
    //-------------------synchronize the
    assign dout0[0] = in_dout;
    assign dout0[1] = dout0_t[0];
    assign dout0[2] = dout0_t[1];

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state <= s0;
            x_index <= '0;
            y_index <= '0;
            add_h0_r <= '0;
            add_h1_r <= '0;
            add_v0_r <= '0;
            add_v1_r <= '0;
        end
        else begin
            state <= next_state;
            x_index <= x_t;
            y_index <= y_t;
            add_h0_r <= add_h0;
            add_h1_r <= add_h1;
            add_v0_r <= add_v0;
            add_v1_r <= add_v1;
        end
    end

    always_comb begin
        in_rd_en  = 1'b0;
        out_wr_en = 1'b0;
        x_t = x_index;
        y_t = y_index;
        is_pic_edge = 1'b1;
        next_state = state;
        case (state)
            s0: begin
                if(!in_empty&&!out_full) begin
                    if (x_index==0&&y_index==1) begin //(0,1)
                        next_state = s1;
                    end
                    else begin
                        next_state = s0;
                    end
                    in_rd_en = 1'b1;                //load
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b1;             //write 0
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s1: begin
                if(!in_empty) begin
                    if (x_index==1&&y_index==2) begin //(1,2)
                        next_state = s2;
                    end
                    else begin
                        next_state = s1;
                    end
                    in_rd_en = 1'b1;                //load
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s2: begin
                if(!in_empty&&!out_full) begin
                    x_t = x_index;
                    y_t = y_index;
                    in_rd_en = 1'b1;
                    next_state = s3;
                end
            end
            s3: begin
                if (!out_full) begin
                    if (x_index == PIC_WIDTH-1) begin
                        if (y_index==PIC_HEIGHT-1) begin
                            next_state = s5;        //two add the last pad here
                        end
                        else begin
                            next_state = s4;        //for normally changing row
                        end
                    end
                    else begin
                        next_state = s2;
                    end
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b0;             //write sobel results
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s4: begin
                if(!in_empty&&!out_full) begin
                    if (x_index==1) begin
                        next_state = s2;
                    end
                    else begin
                        next_state = s4;
                    end
                    in_rd_en = 1'b1;                //load
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b1;             //write 0
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s5: begin
                if(!out_full) begin
                    if (y_index==PIC_HEIGHT+1) begin
                        next_state = s0;
                    end
                    else begin
                        next_state = s5;
                    end
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b1;             //write 0
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            default: begin
                in_rd_en  = 1'b0;
                out_wr_en = 1'b0;
                is_pic_edge = 1'b1;
                x_t = x_index;
                y_t = y_index;
                next_state = state;
            end
        endcase
    end
    //symplify the expression for updating x_index and y_index
    assign x_updata = (x_index < PIC_WIDTH-1) ? (x_index + 1) : '0;
    assign y_updata =   (x_index == PIC_WIDTH-1) ?
           ((y_index < PIC_HEIGHT+1) ? (y_index + 1) : 0) :
           y_index;

    //sobel algorithm
    assign add_h0 = (dout0[2]+ {dout0[1],1'b0} + dout0[0]);
    assign add_h1 = (dout2[2]+ {dout2[1],1'b0} + dout2[0]); //should be subtracted
    assign add_v0 = (dout2[0]+ {dout1[0],1'b0} + dout0[0]);
    assign add_v1 = (dout2[2]+ {dout1[2],1'b0} + dout0[2]); //should be subtracted

    assign abs_h = ($unsigned(add_h0_r) > $unsigned(add_h1_r))? ($unsigned(add_h0_r) - $unsigned(add_h1_r)) : ($unsigned(add_h1_r) - $unsigned(add_h0_r));
    assign abs_v = ($unsigned(add_v0_r) > $unsigned(add_v1_r))? ($unsigned(add_v0_r) - $unsigned(add_v1_r)) : ($unsigned(add_v1_r) - $unsigned(add_v0_r));
    assign sb = 11'(abs_h + abs_v) >> 1;
    //set the pixels of the picture's edge to zero
    assign out_din = is_pic_edge? 8'b0 : (sb>8'hff ? 8'hff: sb);
endmodule


`elsif SOBEL_REAL
module sobel #(
        parameter PIC_WIDTH = 720,
        parameter PIC_HEIGHT = 540,
        parameter DATA_WIDTH = 8
    ) (
        input   logic                   clock,
        input   logic                   reset,
        output logic                    in_rd_en,
        input  logic                    in_empty,
        input  logic [DATA_WIDTH-1:0]   in_dout,
        output logic                    out_wr_en,
        input  logic                    out_full,
        output logic [DATA_WIDTH-1:0]   out_din
    );
    localparam X_WIDTH = $clog2(PIC_WIDTH);
    localparam Y_WIDTH = $clog2(PIC_HEIGHT);
    //FSM
    //s0: load the first 720+1 (write 0)
    //s1: load another 720+1 but not write
    //s2: compute and load
    //s3: wirte the result
    //s4: change row, need load 2(write 0)
    //s5: not load but write the last 721 (write 0)

    typedef enum logic [2:0] { s0, s1, s2, s3, s4, s5 } state_types;
    state_types state, next_state;
    //-------------------internal signals------------------------
    //the counter for the pixels
    logic [X_WIDTH-1:0] x_index;
    logic [Y_WIDTH-1:0] y_index;
    logic [X_WIDTH-1:0] x_t;
    logic [Y_WIDTH-1:0] y_t;
    logic [X_WIDTH-1:0] x_updata;
    logic [Y_WIDTH-1:0] y_updata;

    // output declaration of shifters
    logic [DATA_WIDTH-1:0] dout0_t [0:2];
    logic [DATA_WIDTH-1:0] dout0 [0:2];
    logic [DATA_WIDTH-1:0] dout1 [0:2];
    logic [DATA_WIDTH-1:0] dout2 [0:2];

    logic [10:0] sb, sb_t;
    logic [9:0] add_h0, add_h1;
    logic [9:0] add_v0, add_v1;
    logic [9:0] abs_h, abs_v;
    logic is_pic_edge;
    //-------------------   buffers      ------------------------
    buffer #(
               .N 	(3  ),
               .B 	(DATA_WIDTH ))
           shifts0(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(in_dout   ),
               .en      (in_rd_en),
               .dout 	(dout0_t  )
           );
    buffer #(
               .N 	(PIC_WIDTH  ),
               .B 	(DATA_WIDTH ))
           shifts1(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(dout0[2]   ),
               .en      (in_rd_en),
               .dout 	(dout1  )
           );

    buffer #(
               .N 	(PIC_WIDTH  ),
               .B 	(DATA_WIDTH ))
           shifts2(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(dout1[2]   ),
               .en      (in_rd_en),
               .dout 	(dout2  )
           );
    //-------------------synchronize the
    assign dout0[0] = in_dout;
    assign dout0[1] = dout0_t[0];
    assign dout0[2] = dout0_t[1];

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state <= s0;
            x_index <= '0;
            y_index <= '0;
            sb <= '0;
        end
        else begin
            state <= next_state;
            x_index <= x_t;
            y_index <= y_t;
            sb <= sb_t;
        end
    end

    always_comb begin
        in_rd_en  = 1'b0;
        out_wr_en = 1'b0;
        x_t = x_index;
        y_t = y_index;
        is_pic_edge = 1'b1;
        next_state = state;
        sb_t = sb;
        case (state)
            s0: begin
                if(!in_empty&&!out_full) begin
                    if (x_index==0&&y_index==1) begin //(0,1)
                        next_state = s1;
                    end
                    else begin
                        next_state = s0;
                    end
                    in_rd_en = 1'b1;                //load
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b1;             //write 0
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s1: begin
                if(!in_empty) begin
                    if (x_index==1&&y_index==2) begin //(1,2)
                        next_state = s2;
                    end
                    else begin
                        next_state = s1;
                    end
                    in_rd_en = 1'b1;                //load
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s2: begin
                if(!in_empty&&!out_full) begin
                    sb_t = 11'(abs_h + abs_v) >> 1;
                    x_t = x_index;
                    y_t = y_index;
                    in_rd_en = 1'b1;
                    next_state = s3;
                end
            end
            s3: begin
                if (!out_full) begin
                    if (x_index == PIC_WIDTH-1) begin
                        if (y_index==PIC_HEIGHT-1) begin
                            next_state = s5;        //two add the last pad here
                        end
                        else begin
                            next_state = s4;        //for normally changing row
                        end
                    end
                    else begin
                        next_state = s2;
                    end
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b0;             //write sobel results
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s4: begin
                if(!in_empty&&!out_full) begin
                    if (x_index==1) begin
                        next_state = s2;
                    end
                    else begin
                        next_state = s4;
                    end
                    in_rd_en = 1'b1;                //load
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b1;             //write 0
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            s5: begin
                if(!out_full) begin
                    if (y_index==PIC_HEIGHT+1) begin
                        next_state = s0;
                    end
                    else begin
                        next_state = s5;
                    end
                    out_wr_en = 1'b1;               //write
                    is_pic_edge = 1'b1;             //write 0
                    x_t = x_updata;                 //x index and y index updata
                    y_t = y_updata;
                end
            end
            default: begin
                in_rd_en  = 1'b0;
                out_wr_en = 1'b0;
                is_pic_edge = 1'b1;
                x_t = x_index;
                y_t = y_index;
                next_state = state;
                sb_t = sb;
            end
        endcase
    end
    //symplify the expression for updating x_index and y_index
    assign x_updata = (x_index < PIC_WIDTH-1) ? (x_index + 1) : '0;
    assign y_updata =   (x_index == PIC_WIDTH-1) ?
           ((y_index < PIC_HEIGHT+1) ? (y_index + 1) : 0) :
           y_index;

    //sobel algorithm
    assign add_h0 = (dout0[2]+ {dout0[1],1'b0} + dout0[0]);
    assign add_h1 = (dout2[2]+ {dout2[1],1'b0} + dout2[0]); //should be subtracted
    assign add_v0 = (dout2[0]+ {dout1[0],1'b0} + dout0[0]);
    assign add_v1 = (dout2[2]+ {dout1[2],1'b0} + dout0[2]); //should be subtracted

    assign abs_h = ($unsigned(add_h0) > $unsigned(add_h1))? ($unsigned(add_h0) - $unsigned(add_h1)) : ($unsigned(add_h1) - $unsigned(add_h0));
    assign abs_v = ($unsigned(add_v0) > $unsigned(add_v1))? ($unsigned(add_v0) - $unsigned(add_v1)) : ($unsigned(add_v1) - $unsigned(add_v0));
    //set the pixels of the picture's edge to zero
    assign out_din = is_pic_edge? 8'b0 : (sb>8'hff ? 8'hff: sb);
endmodule




`else
module sobel #(
        parameter PIC_WIDTH = 720,
        parameter PIC_HEIGHT = 540,
        parameter DATA_WIDTH = 8
    ) (
        input   logic                   clock,
        input   logic                   reset,
        input   logic [DATA_WIDTH-1:0]  din,
        output  logic [DATA_WIDTH-1:0]  dout [0:2]
    );
    localparam X_WIDTH = $clog2(PIC_WIDTH);
    localparam Y_WIDTH = $clog2(PIC_HEIGHT);

    //the counter for the pixels
    logic [X_WIDTH-1:0] x_index;
    logic [Y_WIDTH-1:0] y_index;

    // output declaration of shifters
    logic [DATA_WIDTH-1:0] dout0 [0:2];
    logic [DATA_WIDTH-1:0] dout1 [0:2];
    logic [DATA_WIDTH-1:0] dout2 [0:2];

    buffer #(
               .N 	(3  ),
               .B 	(DATA_WIDTH ))
           shifts0(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(din   ),
               .dout 	(dout0  )
           );

    buffer #(
               .N 	(PIC_WIDTH  ),
               .B 	(DATA_WIDTH ))
           shifts1(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(dout0[2]   ),
               .dout 	(dout1  )
           );

    buffer #(
               .N 	(PIC_WIDTH  ),
               .B 	(DATA_WIDTH ))
           shifts2(
               .rst  	(reset   ),
               .clk  	(clock   ),
               .din  	(dout1[2]   ),
               .dout 	(dout2  )
           );

    assign dout[2] = dout0[2];
    assign dout[1] = dout0[1];
    assign dout[0] = dout0[0];

endmodule
`endif
