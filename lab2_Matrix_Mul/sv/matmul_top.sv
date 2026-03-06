module matmul_top #(
        parameter DATA_WIDTH = 32,
        parameter ADDR_WIDTH = 6,
        parameter MATRIX_WIDTH = 8,
        parameter ROUND=4
    ) (
        input  logic                  clock,
        input  logic                  reset,
        input  logic                  start,
        output logic                  done,
        input  logic [DATA_WIDTH-1:0] x_din_a,
        input  logic                  x_wr_en_a,
        input  logic [DATA_WIDTH-1:0] x_din_b,
        input  logic                  x_wr_en_b,
        input  logic [DATA_WIDTH-1:0] y_din_a,
        input  logic                  y_wr_en_a,
        input  logic [DATA_WIDTH-1:0] y_din_b,
        input  logic                  y_wr_en_b,
        input  logic [ADDR_WIDTH-1:0] z_rd_addr,
        output logic [DATA_WIDTH-1:0] z_dout
    );
    logic [MATRIX_WIDTH/ROUND-1:0][DATA_WIDTH-1:0] x_dout;
    logic [MATRIX_WIDTH/ROUND-1:0][ADDR_WIDTH-1:0] x_addr;
    logic [MATRIX_WIDTH/ROUND-1:0][DATA_WIDTH-1:0] y_dout;
    logic [MATRIX_WIDTH/ROUND-1:0][ADDR_WIDTH-1:0] y_addr;
    logic [DATA_WIDTH-1:0] z_din;
    logic [ADDR_WIDTH-1:0] z_addr;
    logic                  z_wr_en;

    // output declaration of module matmul
    matmul #(
               .DATA_WIDTH   	(DATA_WIDTH  ),
               .ADDR_WIDTH   	(ADDR_WIDTH   ),
               .MATRIX_WIDTH 	(MATRIX_WIDTH   ),
               .ROUND        	(ROUND   ))
           u_matmul(
               .clock   	(clock    ),
               .reset   	(reset    ),
               .start   	(start    ),
               .done    	(done     ),
               .x_dout  	(x_dout   ),
               .x_addr  	(x_addr   ),
               .y_dout  	(y_dout   ),
               .y_addr  	(y_addr   ),
               .z_din   	(z_din    ),
               .z_addr  	(z_addr   ),
               .z_wr_en 	(z_wr_en  )
           );

    // output declaration of module bram_dual_port
    bram_dual_port #(
                       .BRAM_ADDR_WIDTH 	(ADDR_WIDTH  ),
                       .BRAM_DATA_WIDTH 	(DATA_WIDTH   ))
                   u_bram_dual_port_x(
                       .clock   	(clock    ),
                       .addr_a  	(x_addr[0]   ),
                       .din_a   	(x_din_a    ),
                       .wr_en_a 	(x_wr_en_a  ),
                       .dout_a  	(x_dout[0]   ),
                       .addr_b  	(x_addr[1]   ),
                       .din_b   	(x_din_b    ),
                       .wr_en_b 	(x_wr_en_b  ),
                       .dout_b  	(x_dout[1]   )
                   );
    // output declaration of module bram_dual_port
    bram_dual_port #(
                       .BRAM_ADDR_WIDTH 	(ADDR_WIDTH  ),
                       .BRAM_DATA_WIDTH 	(DATA_WIDTH   ))
                   u_bram_dual_port_y(
                       .clock   	(clock    ),
                       .addr_a  	(y_addr[0]   ),
                       .din_a   	(y_din_a    ),
                       .wr_en_a 	(y_wr_en_a  ),
                       .dout_a  	(y_dout[0]   ),
                       .addr_b  	(y_addr[1]   ),
                       .din_b   	(y_din_b   ),
                       .wr_en_b 	(y_wr_en_b ),
                       .dout_b  	(y_dout[1]   )
                   );
    // output declaration of module bram
    bram #(
             .BRAM_ADDR_WIDTH 	(ADDR_WIDTH  ),
             .BRAM_DATA_WIDTH 	(DATA_WIDTH   ))
         u_bram_z(
             .clock   	(clock    ),
             .rd_addr 	(z_rd_addr  ),
             .wr_addr 	(z_addr  ),
             .wr_en   	(z_wr_en    ),
             .din     	(z_din      ),
             .dout    	(z_dout     )
         );



endmodule
