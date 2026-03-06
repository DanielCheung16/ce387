
`timescale 1 ns / 1 ns

module matmul_tb ();

    localparam string X_NAME = "x.txt";
    localparam string Y_NAME = "y.txt";
    localparam string Z_NAME = "z.txt";
    localparam string OUT_Z  = "z_out.txt";
    localparam DATA_WIDTH = 32;
    localparam ADDR_WIDTH = 6;
    localparam MATRIX_WIDTH = 8;
    localparam ROUND = 4;
    localparam CLOCK_PERIOD = 10;
    localparam MATRIX_SIZE = MATRIX_WIDTH**2;

    logic clock = 1'b0;
    logic reset = 1'b0;
    logic start = 1'b0;
    logic done;

    logic   x_write_done = '0;
    logic   y_write_done = '0;
    logic   z_read_done  = '0;
    integer z_errors     = '0;

    // output declaration of module matmul_top
    logic [DATA_WIDTH-1:0] z_dout;
    logic [ADDR_WIDTH-1:0] z_rd_addr;

    matmul_top #(
                   .DATA_WIDTH   	(DATA_WIDTH  ),
                   .ADDR_WIDTH   	(ADDR_WIDTH   ),
                   .MATRIX_WIDTH 	(MATRIX_WIDTH   ),
                   .ROUND        	(ROUND   ))
               u_matmul_top(
                   .clock     	(clock      ),
                   .reset     	(reset      ),
                   .start     	(start      ),
                   .done      	(done       ),
                   .x_din_a   	('0    ),
                   .x_wr_en_a 	('0  ),
                   .x_din_b   	('0    ),
                   .x_wr_en_b 	('0  ),
                   .y_din_a   	('0    ),
                   .y_wr_en_a 	('0  ),
                   .y_din_b   	('0    ),
                   .y_wr_en_b 	('0  ),
                   .z_rd_addr 	(z_rd_addr  ),
                   .z_dout    	(z_dout     )
               );

    // clock process
    always begin
        #(CLOCK_PERIOD/2) clock = 1'b1;
        #(CLOCK_PERIOD/2) clock = 1'b0;
    end

    // reset process
    initial begin
        #(CLOCK_PERIOD) reset = 1'b1;
        #(CLOCK_PERIOD) reset = 1'b0;
    end

    initial begin
        time start_time, end_time;

        @(negedge reset);
        wait(x_write_done && y_write_done);
        @(posedge clock);
        start_time = $time;
        $display("@ %0t: Beginning simulation...", start_time);

        @(posedge clock);                       //delay one cycle after timing
        #(CLOCK_PERIOD) start = 1'b1;
        #(CLOCK_PERIOD) start = 1'b0;
        wait(done);

        end_time = $time;
        $display("@ %0t: Simulation completed.", end_time);
        wait(z_read_done);
        $display("Total simulation cycle count: %0d", (end_time-start_time)/CLOCK_PERIOD);
        $display("Total error count: %0d", z_errors);

        $stop;
    end

    initial begin : x_write
        @(negedge reset);
        $display("@ %0t: Loading file %s...", $time, X_NAME);
        $readmemh(X_NAME, u_matmul_top.u_bram_dual_port_x.mem);
        x_write_done = 1'b1;
    end

    initial begin : y_write
        @(negedge reset);
        $display("@ %0t: Loading file %s...", $time, Y_NAME);
        $readmemh(Y_NAME, u_matmul_top.u_bram_dual_port_y.mem);
        y_write_done = 1'b1;
    end

    initial begin : z_write
        integer fd, z, count;
        logic [DATA_WIDTH-1:0] z_data_cmp, z_data_read;
        z_rd_addr = '0;

        @(negedge reset);
        wait(done);
        @(negedge clock);           //this negedge is in the period of done

        $display("@ %0t: Comparing file %s...", $time, Z_NAME);

        fd = $fopen(Z_NAME, "r");

        for (z = 0; z < MATRIX_SIZE; z++) begin
            @(negedge clock);      //this negedge is the one after the period of done (make sure access to the mem after whole work is done)
            z_rd_addr = z;
            @(negedge clock);      //since the result will delay for one cycle
            count = $fscanf(fd, "%h", z_data_cmp);
            z_data_read = z_dout;
            if (z_data_read != z_data_cmp) begin
                z_errors++;
                $display("@ %0t: %s(%0d): ERROR: %h != %h at address 0x%h.", $time, Z_NAME, z+1, z_data_read, z_data_cmp, z);
            end
            @(posedge clock);
        end
        $fclose(fd);
        z_read_done = 1'b1;
    end

endmodule
