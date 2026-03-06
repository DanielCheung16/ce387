module edge_detect_top (
        input  logic        clock,
        input  logic        reset,
        input  logic        origin_wr_en,
        input  logic [23:0] origin_din,
        output logic        origin_full,
        input  logic        final_rd_en,
        output logic [23:0] final_dout,
        output logic        final_empty

    );
    // localparam FIFO_DEPTH = 32;
    // localparam FIFO_DATA_WIDTH = 8;

    //u_fifo_origin to u_grayscale_origin
    logic rd_en_origin, empty_origin;
    logic [23:0] dout_origin;
    //sobel
    logic wr_en_sobel, full_sobel;
    logic [7:0] din_sobel;
    logic rd_en_sobel, empty_sobel;
    logic [7:0] dout_sobel;
    //finial fifo
    logic wr_en_finial, full_finial;
    logic [23:0] din_finial;


    fifo #(
             .FIFO_DATA_WIDTH  	(24    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_origin(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(origin_wr_en),
             .din    	(origin_din),
             .full   	(origin_full),
             .rd_clk 	(clock),
             .rd_en  	(rd_en_origin),
             .dout   	(dout_origin),
             .empty  	(empty_origin)
         );

    grayscale u_grayscale_origin(
                  .clock     	(clock      ),
                  .reset     	(reset      ),
                  .in_rd_en  	(rd_en_origin),
                  .in_empty  	(empty_origin),
                  .in_dout   	(dout_origin),
                  .out_wr_en 	(wr_en_sobel),
                  .out_full  	(full_sobel),
                  .out_din   	(din_sobel)
              );

    fifo #(
             .FIFO_DATA_WIDTH  	(8    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_sobel(
             .reset  	(reset   ),
             .wr_clk 	(clock ),
             .wr_en  	(wr_en_sobel),
             .din    	(din_sobel),
             .full   	(full_sobel),
             .rd_clk 	(clock),
             .rd_en  	(rd_en_sobel),
             .dout   	(dout_sobel),
             .empty  	(empty_sobel)
         );

    sobel #(
              .PIC_WIDTH  (720),
              .PIC_HEIGHT (540),
              .DATA_WIDTH (8)
          )
          u_sobel (
              .clock       (clock),
              .reset       (reset),
              .in_rd_en    (rd_en_sobel),
              .in_empty    (empty_sobel),
              .in_dout     (dout_sobel),
              .out_wr_en   (wr_en_finial),
              .out_full    (full_finial),
              .out_din     (din_finial)
          );


    fifo #(
             .FIFO_DATA_WIDTH  	(8    ),
             .FIFO_BUFFER_SIZE 	(32  ))
         u_fifo_final(
             .reset  	(reset   ),
             .wr_clk 	(clock  ),
             .wr_en  	(wr_en_finial),
             .din    	(din_finial),
             .full   	(full_finial),
             .rd_clk 	(clock),
             .rd_en  	(final_rd_en),
             .dout   	(final_dout),
             .empty  	(final_empty)
         );
endmodule
