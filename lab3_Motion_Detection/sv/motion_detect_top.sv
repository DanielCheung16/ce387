module motion_detect_top (
        input  logic        clock,
        input  logic        reset,
        input  logic        back_wr_en,
        input  logic [23:0] back_din,
        output logic        back_full,
        input  logic        origin_wr_en,
        input  logic [23:0] origin_din,
        output logic        origin_full,
        input  logic        final_rd_en,
        output logic [23:0] final_dout,
        output logic        final_empty

    );
    // localparam FIFO_DEPTH = 32;
    // localparam FIFO_DATA_WIDTH = 8;

    //u_fifo_back to u_grayscale_back
    logic rd_en_back, empty_back;
    logic [23:0] dout_back;
    //u_fifo_origin to u_grayscale_origin
    logic rd_en_origin, empty_origin;
    logic [23:0] dout_origin;
    //sub0
    logic wr_en_sub0, full_sub0;
    logic [7:0] din_sub0;
    logic rd_en_sub0, empty_sub0;
    logic [7:0] dout_sub0;
    //sub1
    logic wr_en_sub1, full_sub1;
    logic [7:0] din_sub1;
    logic rd_en_sub1, empty_sub1;
    logic [7:0] dout_sub1;
    //sub2
    logic wr_en_sub2, full_sub2;
    logic [7:0] din_sub2;
    logic rd_en_sub2, empty_sub2;
    logic [7:0] dout_sub2;
    //u_fifo_origin1 to highlith
    logic rd_en_origin1, empty_origin1;
    logic [23:0] dout_origin1;
    //finial fifo
    logic wr_en_finial, full_finial;
    logic [23:0] din_finial;
    //
    logic origin_full_gray;
    logic origin_full_hl;

    logic origin_wr_fork;
    assign origin_full   = origin_full_gray | origin_full_hl;
    assign origin_wr_fork = origin_wr_en & ~origin_full;

    fifo #(
             .FIFO_DATA_WIDTH  	(24    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_back(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(back_wr_en  ),
             .din    	(back_din     ),
             .full   	(back_full    ),
             .rd_clk 	(clock  ),
             .rd_en  	(rd_en_back),
             .dout   	(dout_back),
             .empty  	(empty_back)
         );

    fifo #(
             .FIFO_DATA_WIDTH  	(24    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_origin(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(origin_wr_fork   ),
             .din    	(origin_din),
             .full   	(origin_full_gray),
             .rd_clk 	(clock  ),
             .rd_en  	(rd_en_origin),
             .dout   	(dout_origin),
             .empty  	(empty_origin)
         );

    fifo #(
             .FIFO_DATA_WIDTH  	(24    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_origin1(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(origin_wr_fork   ),
             .din    	(origin_din),
             .full   	(origin_full_hl),
             .rd_clk 	(clock  ),
             .rd_en  	(rd_en_origin1  ),
             .dout   	(dout_origin1),
             .empty  	(empty_origin1)
         );

    grayscale u_grayscale_back(
                  .clock     	(clock      ),
                  .reset     	(reset      ),
                  .in_rd_en  	(rd_en_back),
                  .in_empty  	(empty_back),
                  .in_dout   	(dout_back),
                  .out_wr_en 	(wr_en_sub0),
                  .out_full  	(full_sub0),
                  .out_din   	(din_sub0)
              );

    grayscale u_grayscale_origin(
                  .clock     	(clock      ),
                  .reset     	(reset      ),
                  .in_rd_en  	(rd_en_origin),
                  .in_empty  	(empty_origin),
                  .in_dout   	(dout_origin),
                  .out_wr_en 	(wr_en_sub1),
                  .out_full  	(full_sub1),
                  .out_din   	(din_sub1)
              );

    //subtract
    fifo #(
             .FIFO_DATA_WIDTH  	(8    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_sub0(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(wr_en_sub0),
             .din    	(din_sub0),
             .full   	(full_sub0),
             .rd_clk 	(clock  ),
             .rd_en  	(rd_en_sub0),
             .dout   	(dout_sub0),
             .empty  	(empty_sub0)
         );
    fifo #(
             .FIFO_DATA_WIDTH  	(8    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_sub1(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(wr_en_sub1),
             .din    	(din_sub1),
             .full   	(full_sub1),
             .rd_clk 	(clock  ),
             .rd_en  	(rd_en_sub1),
             .dout   	(dout_sub1),
             .empty  	(empty_sub1)
         );

    subtract #(
                 .THRESHOLD 	(50  ))
             u_subtract(
                 .clock         	(clock          ),
                 .reset         	(reset          ),
                 .img_in_rd_en  	(rd_en_sub1),
                 .img_in_empty  	(empty_sub1),
                 .img_in_dout   	(dout_sub1),
                 .base_in_rd_en 	(rd_en_sub0  ),
                 .base_in_empty 	(empty_sub0  ),
                 .base_in_dout  	(dout_sub0   ),
                 .out_wr_en     	(wr_en_sub2),
                 .out_full      	(full_sub2),
                 .out_din       	(din_sub2)
             );

    fifo #(
             .FIFO_DATA_WIDTH  	(8    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_sub2(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(wr_en_sub2),
             .din    	(din_sub2),
             .full   	(full_sub2),
             .rd_clk 	(clock  ),
             .rd_en  	(rd_en_sub2),
             .dout   	(dout_sub2),
             .empty  	(empty_sub2)
         );
    //highlight
    highlight u_highlight(
                  .clock           	(clock            ),
                  .reset           	(reset            ),
                  .sub_in_rd_en    	(rd_en_sub2),
                  .sub_in_empty    	(empty_sub2),
                  .sub_in_dout     	(dout_sub2),
                  .origin_in_rd_en 	(rd_en_origin1),
                  .origin_in_empty 	(empty_origin1 ),
                  .origin_in_dout  	(dout_origin1),
                  .out_wr_en       	(wr_en_finial),
                  .out_full        	(full_finial),
                  .out_din         	(din_finial)
              );

    fifo #(
             .FIFO_DATA_WIDTH  	(24    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_final(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(wr_en_finial),
             .din    	(din_finial),
             .full   	(full_finial),
             .rd_clk 	(clock  ),
             .rd_en  	(final_rd_en),
             .dout   	(final_dout),
             .empty  	(final_empty)
         );


endmodule
